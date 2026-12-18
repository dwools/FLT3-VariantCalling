#!/bin/bash

set -e
set -o pipefail

input_dir="/mnt/pikachu/dwools/flt3/nanopore_FLT3_20240621_Flt3_amplicon_B/barcode_bam_files"
filtered_dir="${input_dir}/flt3_filtered"
mkdir -p "${filtered_dir}"

# for bam_file in "${input_dir}"/*.bam; do
#     filtered_bam="${filtered_dir}/flt3_$(basename "${bam_file}")"
#     samtools view -b "${bam_file}" chr13:28003274-28100592 > "${filtered_bam}"
#     samtools index "${filtered_bam}"
# done

for bam_file in "${input_dir}"/*.bam; do
    filtered_bam="${filtered_dir}/flt3_$(basename "${bam_file}")"
    samtools view -b "${bam_file}" chr13:28033867-28034427 > "${filtered_bam}"
    samtools index "${filtered_bam}"
done