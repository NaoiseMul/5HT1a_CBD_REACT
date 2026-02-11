#!/bin/bash

module load fsl

ATLAS=/data/project/MAGACAN/REACT/5HT1a_cumi101_hc8_beliveau_mean.nii.gz
CER=/data/project/MAGACAN/REACT/Cerebellum-MNIsegment.nii.gz   # or wherever your GMmask is
# (GM is identical to binary_resampled_MNI_5HT1a in your case, but keep it explicit)

# binarise cer-MNI segment
fslmaths "$CER" -bin "$CER"_bin 

# exp it
fslmaths "$CER"_bin.nii.gz -exp "$CER"_exp

# reciprocal
fslmaths "$CER"_exp.nii.gz -recip "$CER"_recip 

# threshold

fslmaths "$CER"_recip.nii.gz -thr 1 "$CER"_thr

# resample to PET data

flirt -in "$CER"_thr.nii.gz -ref $ATLAS -out resampled_cerebellum_5HT1a.nii.gz -aaplyxfm -usesqform -interp nearestneighbour

# intersect with PET map

fslmaths $ATLAS -mul resampled_cerebellum_5HT1a.nii.gz 5hT1a_cerebellumless


# QC
fslstats 5hT1a_cerebellumless.nii.gz -R -V

