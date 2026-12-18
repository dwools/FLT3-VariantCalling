#!/bin/bash
set -e
set -o pipefail

echo "Starting minimap2 test for matched control gm24385"

# Set input BAM file and output directory for the matched control gm24385 FLT3 gene analysis.
input_bam="/mnt/pikachu/dwools/flt3/nanopore_FLT3_20240621_Flt3_amplicon_B/matchedControl_gm24385_2023.12/all_pass.vhg002v1.bam"

output_directory="/mnt/pikachu/dwools/flt3/nanopore_FLT3_20240621_Flt3_amplicon_B/matchedControl_gm24385_2023.12/matchedControl_gm24385"

mkdir -p "${output_directory}"

# Extract the FASTQ files from the matched control gm24385 reads using SAMtools
samtools view -b "${input_bam}" | samtools fastq - > gm24385.fastq

# Align the extracted chromosome 13 reads to the reference genome GRCh38 using minimap2.
minimap2 -ax map-ont ref_chr13.mmi gm24385.fastq | samtools sort -o "${output_directory}/matchedControl_gm24385.bam"  

# Index the sorted BAM file for the matched control gm24385 reads.
samtools index "${output_directory}/matchedControl_gm24385.bam"

echo "Minimap2 alignment for matched control gm24385 completed."