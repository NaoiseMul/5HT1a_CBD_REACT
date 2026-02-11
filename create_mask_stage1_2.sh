#!/bin/bash

cd /data/project/MAGACAN/REACT/5HT1A_26/CBD_C/subject_masks

GM=/data/project/MAGACAN/REACT/resampled_MNI_GM_mask.nii.gz
GI=group_intersection_mask_CBD_C_P15.nii.gz
SUP=/data/project/MAGACAN/REACT/normalized_5HT1a_cerebellumless.nii.gz   # or P85/P90

# stage2: coverage in GM
fslmaths "$GM" -mul "$GI" -bin mask_stage2_CBD_C_P15

# stage1: stage2 restricted to receptor high-density support
fslmaths "$GM" -mul "$GI" -mul "$SUP" -bin mask_stage1_CBD_C_P15

# QC
echo "stage2:"
fslstats mask_stage2_CBD_C_P15 -R -V
echo "stage1:"
fslstats mask_stage1_CBD_C_P15 -R -V

