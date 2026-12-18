#!/bin/bash
set -e  # Exit immediately if a command exits with a non-zero status
echo "Starting SAMtools script!"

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

# Load SAMtools module
echo "Loading SAMtools module!"
module load SAMtools/1.17-GCC-12.2.0
# module load SAMtools/1.15.1-GCC-11.2.0
echo "SAMtools module loaded!"

# Make directory to SAMtools outputs
mkdir -p 4_samtoolsOutput_minimap2Input_fastqFiles

# Define the directory containing the BAM files
input_directory="./3_demuxOutput_samtoolsInput_UnalignedBamFiles"

# Run SAMtools FOR loop
echo "about to start Samtools FOR loop!"

for bam_file in "${input_directory}"/*.bam; do
    echo "Extracting the base name from the current .bam file!"
    file_title=("$(basename "$bam_file" .bam)")
    echo "The current .bam file name has been extracted!"
    echo "Starting SAMtools! on the current .bam file!"
    samtools fastq --threads 8 -T MM,ML ./3_demuxOutput_samtoolsInput_UnalignedBamFiles/${file_title}.bam >> ./4_samtoolsOutput_minimap2Input_fastqFiles/${file_title}.fastq
    echo "SAMtools on the current .bam file has finished!"
done
echo "Samtools FOR loop finished!"

echo "Purging modules (SAMtools)!"
ml purge
echo "Modules purged (SAMtools)!"