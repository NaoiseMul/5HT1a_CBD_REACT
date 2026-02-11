#!/bin/bash
#SBATCH --job-name=react
#SBATCH --output=/data/project/MAGACAN/REACT/5HT1A_26/CBD_C/slurm_logs/%j.out
#SBATCH --export=none
#SBATCH --partition=smallmem
#SBATCH --mem=16G 
#SBATCH --cpus-per-task=1
#SBATCH --array=1-15

set -euo pipefail

source /software/system/modules/latest/init/bash
module use /software/system/modules/NaN/generic
module purge
module load nan
module load fsl

DATA=/data/project/MAGACAN/REACT/5HT1A_26/CBD_C/resampled_fMRI
cd $DATA
INDEX=$DATA/job_index_resampled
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
subj_f=$( basename "$FILE" .nii.gz)
new_subj_f="resampled_$subj_f"
PET_REF=/data/project/MAGACAN/REACT/binary_resampled_MNI_GM_mask.nii.gz
#echo $new_subj_f

fslmaths "$FILE" -Tstd stdEPI_P15_$subj_f

thr=$(fslstats stdEPI_P15_$subj_f.nii.gz -P 15)          # try 10–30; 20 is a decent start
fslmaths stdEPI_P15_$subj_f.nii.gz -thr $thr -bin subj_mask_P15_$subj_f

echo "$subj_f thr_P0=$thr" >> mask_thresholds.tsv

fslmaths subj_mask_P15_$subj_f.nii.gz -fillh -dilM -ero subj_mask_clean_P15_$subj_f


fslstats subj_mask_clean_P15_$subj_f -R

fslmaths subj_mask_clean_P15_$subj_f.nii.gz -mas $PET_REF subj_mask_bin_P15_$subj_f



echo "done"


