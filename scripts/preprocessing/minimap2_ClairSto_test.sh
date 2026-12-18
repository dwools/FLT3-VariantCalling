#!/bin/bash
set -e  # Exit immediately if a command exits with a non-zero status
echo "Starting Minimap2 script!"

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

# Load minimap2 module
echo "Loading minimap2!"
module load minimap2/2.26-GCCcore-12.3.0
# module load minimap2/2.24-GCCcore-11.2.0
echo "minimap2 module loaded!"

# Load SAMtools module
echo "Loading SAMtools module!"
module load SAMtools/1.17-GCC-12.2.0
# module load SAMtools/1.15.1-GCC-11.2.0
echo "SAMtools module loaded!"

# Make directory to Minimap2 outputs
mkdir -p 5_minimap2Output_clairs-toInput_AlignedBamFiles

# Load reference genome
echo "About to load reference genome!"
minimap2 -d ./ref_chr13.mmi /shared/biodata/reference/iGenomes/Homo_sapiens/UCSC/hg38/Sequence/Chromosomes/chr13.fa
echo "Reference genome loaded!"

# Set input and output directory variables
input_directory="./4_samtoolsOutput_minimap2Input_fastqFiles"
output_directory="./5_minimap2Output_clairs-toInput_AlignedBamFiles"

# Make output directory if it doesn't already exist
mkdir -p "${output_directory}" # Ensure output directory exists

# Run minimap2 FOR loop
echo "Starting minimap2 FOR loop!"
for fastq_file in "${input_directory}"/*.fastq; do
    # Extract the base filename without extension
    file_title="$(basename "$fastq_file" .fastq)"
    
    echo "Aligning ${file_title}..."
    
    # Run minimap2 and samtools sort to create a sorted BAM file
    minimap2 -t 8 -Y -a ./ref_chr13.mmi "$fastq_file" | \
    samtools sort -@ 8 -o "${output_directory}/${file_title}.bam"
    
    # Check if BAM file was successfully created. Then, run indexing step to create .bai file corresponding to .bam file
    if [[ -f "${output_directory}/${file_title}.bam" ]]; then
        echo "Indexing ${file_title}.bam..."
        samtools index -@ 8 "${output_directory}/${file_title}.bam"
    else
        echo "Error: BAM file for ${file_title} was not created successfully." >&2
        exit 1
    fi
done
echo "minimap2 FOR loop finished!"

echo "Purging modules (SAMtools, minimap2)!"
ml purge
echo "Modules purged (SAMtools, minimap2)!"