#!/bin/bash

# create 4D merge files

module load fsl
set -euo pipefail

DATA=/data/project/MAGACAN/REACT/5HT1A_26/4D

cd $DATA

DATA_CBD=/data/project/MAGACAN/REACT/5HT1A_26/CBD_C/resampled_fMRI/REACT
DATA_PLA=/data/project/MAGACAN/REACT/5HT1A_26/PLA_C/resampled_fMRI/REACT

fslmerge -t /data/project/MAGACAN/REACT/5HT1A_26/4D/CBD_C_4D.nii.gz "$DATA_CBD/"*_stage2.nii.gz

fslmerge -t /data/project/MAGACAN/REACT/5HT1A_26/4D/PLA_C_4D.nii.gz "$DATA_PLA/"*_stage2.nii.gz

# SUB 

fslmaths /data/project/MAGACAN/REACT/5HT1A_26/4D/CBD_C_4D.nii.gz -sub /data/project/MAGACAN/REACT/5HT1A_26/4D/PLA_C_4D.nii.gz CBDminPLA_C_4D

# stats

randomise -i CBDminPLA_C_4D.nii.gz -o CBDminPLA_C_T -1 -T
