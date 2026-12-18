#!/bin/bash
#SBATCH --partition=chorus
#SBATCH --time=48:00:00
#SBATCH --gpus=1
#SBATCH --cpus-per-task=8
#SBATCH --ntasks=1
#SBATCH --mem=100G
#SBATCH --job-name=DWW_FLT3_TKD
#SBATCH --output=DWW_FLT3_TKD.out%j
#SBATCH --gpus=l40s:1
set -e  # Exit immediately if a command exits with a non-zero status

echo "Master script started!"
shopt -s extglob
echo "schopt extglob run!"
shopt -s nullglob
echo "shopt nullglob run!"
inputArgs=("$@")
echo "inputArgs established!"

# Change directory to working directory
cd /fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output

# Make directory to dorado demux outputs
mkdir -p 2_unmultiplexedBamFile_BasecallerOutput_DemuxInput
mkdir -p 3_demuxOutput_samtoolsInput_UnalignedBamFiles
mkdir -p 4_samtoolsOutput_minimap2Input_fastqFiles
mkdir -p 5_minimap2Output_clair3Input_AlignedBamFiles
mkdir -p 6_clair3Output

echo "Directories made!"

ml purge

# # Dorado basecaller
./dorado_test.sh

# Dorado demux
./dorado_demux_test.sh

# Samtools convert BAM to FASTQ
./SAMtools_test.sh

# Minimap2 align
./minimap2_test.sh

# Clair3 variant call
./clair3.sh

# Use AI tools or FHCC course to build wdl file for these scripts

# There are two options for loading up the softwares: the modules on rhino or docker containers. Use whichever is more convenient. Docker containers are found at the links Taylor provided.

# Follow the How to Use PROOF instructions once we have the /hpc/temp directory. 

