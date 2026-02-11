#!/bin/bash
#SBATCH --job-name=REACT_5HT1A_CBD
#SBATCH --output=/data/project/MAGACAN/REACT/5HT1A_26/CBD_C/resampled_fMRI/slurm_logs/REACT/%A_%a.out
#SBATCH --error=/data/project/MAGACAN/REACT/5HT1A_26/CBD_C/resampled_fMRI/slurm_logs/REACT/%A_%a.err
#SBATCH --export=none
#SBATCH --partition=smallmem
#SBATCH --mem=32G
#SBATCH --cpus-per-task=2
#SBATCH --array=1-1%1
set -euo pipefail

# ============== ENV ==============
source /software/system/modules/latest/init/bash
module use /software/system/modules/NaN/generic
module purge
module load nan
module load fsl

# ============== PATHS ==============
BASE=/data/project/MAGACAN/REACT/5HT1A_26
DATA=$BASE/CBD_C/resampled_fMRI
INDEX=$DATA/job_index_resampled

LOGDIR=$DATA/slurm_logs/REACT
OUTDIR=$BASE/CBD_C/resampled_fMRI/REACT
MASKDIR=$BASE/CBD_C/subject_masks   # where you built masks/intersection

PET_ATLAS=$BASE/normalized_5HT1a_cerebellumless.nii.gz   # continuous atlas (regressor)
MASK1=$BASE/CBD_C/subject_masks/mask_stage1_CBD_C_P15.nii.gz              # stage1 mask (binary)
MASK2=$BASE/CBD_C/subject_masks/mask_stage2_CBD_C_P15.nii.gz              # stage2 mask (binary)

mkdir -p "$LOGDIR" "$OUTDIR"

# ============== INPUT (this task) ==============
FILE="$(awk -v id="$SLURM_ARRAY_TASK_ID" 'FNR==id{print $0}' "$INDEX" | tr -d '[:space:]')"

echo "=============================="
echo "REACT 5HT1A | CBD_C"
echo "Started: $(date)"
echo "Host   : $(hostname)"
echo "Job/Task: ${SLURM_ARRAY_JOB_ID:-NA}/${SLURM_ARRAY_TASK_ID:-NA}"
echo "Input  : $FILE"
echo "Outdir : $OUTDIR"
echo "Atlas  : $PET_ATLAS"
echo "Mask1  : $MASK1"
echo "Mask2  : $MASK2"
echo "=============================="

[[ -f "$FILE" ]] || { echo "❌ Missing fMRI file: $FILE"; exit 1; }
[[ -f "$PET_ATLAS" ]] || { echo "❌ Missing PET atlas: $PET_ATLAS"; exit 1; }
[[ -f "$MASK1" ]] || { echo "❌ Missing stage1 mask: $MASK1"; exit 1; }
[[ -f "$MASK2" ]] || { echo "❌ Missing stage2 mask: $MASK2"; exit 1; }

# subject ID from: resampled_MAGACAN001C.nii.gz  -> MAGACAN001C
subj_id="$(basename "$FILE" .nii.gz | sed 's/^resampled_//')"
echo "Subject: $subj_id"

# ============== QUICK SAFETY CHECKS ==============
NVOL=$(fslnvols "$FILE" 2>/dev/null || echo "0")
echo "Volumes (dim4): $NVOL"
if [[ "$NVOL" -le 1 ]]; then
  echo "❌ ERROR: fMRI is not 4D (dim4 <= 1)"
  exit 1
fi

# (optional) confirm grid matches atlas/masks (light check)
FMRI_GRID=$(fslinfo "$FILE" | egrep 'dim1|dim2|dim3|pixdim1|pixdim2|pixdim3' | tr -s ' ')
ATL_GRID=$(fslinfo "$PET_ATLAS" | egrep 'dim1|dim2|dim3|pixdim1|pixdim2|pixdim3' | tr -s ' ')
if [[ "$FMRI_GRID" != "$ATL_GRID" ]]; then
  echo "❌ ERROR: fMRI grid != atlas grid"
  echo "FMRI: $FMRI_GRID"
  echo "ATLA: $ATL_GRID"
  exit 1
fi

# ============== STAGE 1 ==============
# Output is a text file (one column) used as design for stage 2
STAGE1_TXT="$OUTDIR/${subj_id}_stage1.txt"

echo "Running Stage 1 fsl_glm..."
fsl_glm \
  -i "$FILE" \
  -d "$PET_ATLAS" \
  -o "$STAGE1_TXT" \
  -m "$MASK1" \
  --demean

[[ -s "$STAGE1_TXT" ]] || { echo "❌ ERROR: stage1 output missing/empty: $STAGE1_TXT"; exit 1; }

echo "Stage 1 output (first 5 lines):"
head -n 5 "$STAGE1_TXT" || true

# ============== STAGE 2 ==============
# Output is an image (3D) - your subject REACT map
STAGE2_IMG="$OUTDIR/${subj_id}_stage2"

echo "Running Stage 2 fsl_glm..."
fsl_glm \
  -i "$FILE" \
  -d "$STAGE1_TXT" \
  -o "$STAGE2_IMG" \
  -m "$MASK2" \
  --demean \
  --des_norm

[[ -f "${STAGE2_IMG}.nii.gz" ]] || { echo "❌ ERROR: stage2 image not created: ${STAGE2_IMG}.nii.gz"; exit 1; }

echo "Stage 2 stats (range, mean, std):"
fslstats "${STAGE2_IMG}.nii.gz" -R -M -S

echo "✅ Done: $(date)"

