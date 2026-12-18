#!/bin/bash
set -euo pipefail

# Filter the matched-control BAM down to the FLT3 locus.
# Both input BAMs share the same full GRCh38 header, so either function
# yields identical alignment records; the chr13 BAM is preferred as input
# because it is ~30x smaller.

base_dir="/mnt/pikachu/dwools/flt3/nanopore_FLT3_20240621_Flt3_amplicon_B"
reference_genome="${base_dir}/genome/GRCh38_primary_assembly_genome.fa"
reference_genome_index="${reference_genome}.fai"

input_bam="${base_dir}/matchedControl_gm24385_2023.12/matchedControl_gm24385_chr13/matchedControl_gm24385_chr13.bam"
input_bam_index="${input_bam}.bai"

output_dir="${base_dir}/matchedControl_gm24385_2023.12/matchedControl_gm24385_flt3"
output_bam="${output_dir}/matchedControl_gm24385_flt3.bam"

io_threads=8
flt3_coord="chr13:28003274-28100592"

mkdir -p "${output_dir}"

samtools_flt3filter_chr13() {
    samtools view -@ "${io_threads}" -b -F 4 \
    -o "${output_bam}" \
    "${input_bam}" \
    "${flt3_coord}"

    samtools index -@ "${io_threads}" "${output_bam}"
}


samtools_flt3filter_chr13
