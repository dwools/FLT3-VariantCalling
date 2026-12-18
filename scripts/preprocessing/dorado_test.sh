#!/bin/bash
set -e  # Exit immediately if a command exits with a non-zero status
echo "Starting Dorado Basecaller script!"

shopt -s extglob
echo "schopt extglob run!"
shopt -s nullglob
echo "shopt nullglob run!"
inputArgs=("$@")
echo "inputArgs established!"

# Change directory to working directory
cd /fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output

# Purge existing modules
echo "Purging modules!"
ml purge
echo "Modules purged!"

# Load dorado module
echo "Loading dorado module!"
module load dorado/0.7.3-foss-2023a-CUDA-12.1.1
echo "Dorado module loaded!"

# Make directory to dorado demux outputs
mkdir -p 2_unmultiplexedBamFile_BasecallerOutput_DemuxInput

# Run Dorado demux
echo "Starting dorado basecaller"
dorado basecaller sup ./1_pod5_files_BasecallerInput/ > ./2_unmultiplexedBamFile_BasecallerOutput_DemuxInput/calls.bam
echo "Dorado basecaller finished!"

# purge modules
ml purge
echo "Modules purged!"