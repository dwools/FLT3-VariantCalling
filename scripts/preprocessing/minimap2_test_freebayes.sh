#!/bin/bash
set -euo pipefail
echo "Starting minimap2 test script"

shopt -s extglob nullglob # 
inputArgs=("$@")

# Change directory to working directory
cd /home/dwools/nanopore-workflows/flt3_rhino_output


# Set input and output directory variables and reference genome variable
inputDir="./4_samtoolsOutput_minimap2Input_fastqFiles"
outputDir="./5_minimap2Output_freebayesInput_Aligned-ReadGroups-Sorted-MarkedDuplicates_BAMFiles"
refGenome="./ref_chr13.mmi"

# Make directory for Minimap2 outputs
mkdir -p "${outputDir}"

# Loop through all FASTQ files in the input directory and run minimap2

# For early testing, limit the number of files processed
count=0
maxFiles=2

for fastqFile in "${inputDir}"/*.fastq; do
    echo "test print"
    ((count+=1)) # This is the current file number being processed, starting from 1. The incrementation operator is "++", as used in many programming languages. The ((...)) syntax allows arithmetic operations within the double parentheses.
    echo "Processing file number ${count}"
    # if [[ ${count} > ${maxFiles} ]]; then
    #     echo "Reached maximum number of files to process (${maxFiles}). Exiting loop."
    #     break
    # fi
    baseName=$(basename "${fastqFile}" .fastq) # Extract the base filename without the .fastq extension
    outputBam="${outputDir}/${baseName}-readgroup-sorted-markedup.bam" # Define the output BAM file path
    echo "Processing ${fastqFile} -> ${outputBam}"
    
    minimap2 -a -x map-ont -R "@RG\tID:${baseName}\tSM:${baseName}\tPL:ONT" \
    "${refGenome}" "${fastqFile}" |
    samtools sort -O BAM - |
    samtools markdup - "${outputBam}"

    samtools index "${outputBam}"
done
echo "Minimap2 test script completed"


