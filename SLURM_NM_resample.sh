#!/bin/bash
#SBATCH --job-name=react
#SBATCH --output=/data/project/MAGACAN/REACT/5HT1A_26/CBD_C/slurm_logs/%j.out
#SBATCH --export=none
#SBATCH --partition=bigmem
#SBATCH --mem=48G # The script needed 57GB of RAM for the test run
#SBATCH --cpus-per-task=4
#SBATCH --array=1-15%1

# ================= SHELL Configuration ===================
source /software/system/modules/latest/init/bash
module use /software/system/modules/NaN/generic
module purge
module load nan 

# Load script dependent modules here
module load fsl
set -euo pipefail

# set the working variables
DATA=/data/project/MAGACAN/REACT/5HT1A_26/CBD_C
cd $DATA
INDEX=$DATA/job_index_CBD_C
#echo $INDEX
FILE="`awk FNR==$SLURM_ARRAY_TASK_ID $INDEX`"
#FILE=$( awk '{FNR==$SLURM_ARRAY_TASK_ID}' $INDEX )
#echo $FILE 

echo "Starting the resampling process.."
echo "Running on $HOSTNAME"
echo "Array ID: $SLURM_ARRAY_JOB_ID"
echo "Task ID: $SLURM_ARRAY_TASK_ID"
echo "Processing $FILE"

# Set up some prerequisites
subj_f=$( basename $FILE )
new_subj_f="resampled_$subj_f"
#echo $new_subj_f

############################################################################# !!!CHANGE THIS DEPENDING ON RECEPTOR OF INTEREST!!! ##################################################################################
# --- desired final grid (PET atlas/grid image) ---
PET_REF=/data/project/MAGACAN/REACT/5HT1A_26/normalized_5HT1a_cerebellumless.nii.gz  # <-- CHANGE THIS

# Make output dir for final products
mkdir -p resampled_fMRI


# Step 1: your existing resample (goes to scratch, not project disk)
flirt -in $subj_f -ref $PET_REF -out resampled_fMRI/$new_subj_f -applyxfm -usesqform



####################################################################################################################################################################################################################

echo "Resampling completed!"


