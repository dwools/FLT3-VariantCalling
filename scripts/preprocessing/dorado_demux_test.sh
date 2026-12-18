#!/bin/bash
set -e  # Exit immediately if a command exits with a non-zero status
echo "Starting Dorado Demultiplex script!"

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
mkdir -p 3_demuxOutput_samtoolsInput_UnalignedBamFiles

# Run Dorado demux
echo "about to start dorado demux!"
dorado demux --output-dir 3_demuxOutput_samtoolsInput_UnalignedBamFiles/ --kit-name SQK-NBD114-24 --no-trim ./2_unmultiplexedBamFile_BasecallerOutput_DemuxInput/calls.bam
echo "dorado demux finished!"

# Purge models
echo "Purging models (dorado)!"
ml purge
echo "Models purged (dorado)!"