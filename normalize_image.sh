#!/bin/bash

source /software/system/modules/latest/init/bash
module use /software/system/modules/NaN/generic
module purge
module load nan 

# Load script dependent modules here
module load fsl
# Check if exactly one argument (image file) is provided
if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <image-file>"
  exit 1
fi

# Assign the image file to a variable
IMAGE_FILE=$1

# Get the directory of the input image file
IMAGE_DIR=$(dirname "$IMAGE_FILE")

# Define the output filename
NORMALIZED_IMG="${IMAGE_DIR}/normalized_$(basename "$IMAGE_FILE")"

# Normalize the image
echo "Normalizing the image..."
MIN=$(fslstats "$IMAGE_FILE" -R | awk '{print $1}')
MAX=$(fslstats "$IMAGE_FILE" -R | awk '{print $2}')
fslmaths "$IMAGE_FILE" -sub "$MIN" -div $(echo "$MAX - $MIN" | bc -l) "$NORMALIZED_IMG"

echo "Normalization complete."
echo "Normalized image saved to: $NORMALIZED_IMG"


