#!/bin/bash

set -euo pipefail
# PEPPER-Margin-DeepVariant docker image: kishwars/pepper_deepvariant:r0.8-gpu
# WhatsHap docker image: sv-callers:whatshap-2.8

base_dir="/mnt/pikachu/dwools/flt3/nanopore_FLT3_20240621_Flt3_amplicon_B/matchedControl_gm24385_2023.12"
input_bam="${base_dir}/matchedControl_gm24385_flt3/matchedControl_gm24385_flt3.bam"
input_bam_bai="${input_bam}.bai"
sample_name="matchedControl_gm24385_flt3"
reference_genome="/mnt/pikachu/dwools/flt3/nanopore_FLT3_20240621_Flt3_amplicon_B/genome/GRCh38_primary_assembly_genome.fa"
reference_genome_index="${reference_genome}.fai"
phasing_output="${base_dir}/matchedControl_gm24385_flt3/phasing_PEPPER-Margin-DeepVariant_output"
haplotagging_output="${base_dir}/matchedControl_gm24385_flt3/haplotagging_WhatsHap_output"
flt3_region="chr13:28003274-28100592"


matched_control_phasing_PEPPER_Margin_DeepVariant() {
	
    docker run --rm \
	--gpus 1 \
	--platform linux/amd64 \
	--cpus 8 \
	--memory 32g \
	--env HOME=/tmp \
	--workdir /output \
	--mount type=bind,source="${input_bam}",target=/input.bam,readonly \
	--mount type=bind,source="${input_bam_bai}",target=/input.bam.bai,readonly \
	--mount type=bind,source="${reference_genome}",target=/reference.fa,readonly \
	--mount type=bind,source="${reference_genome_index}",target=/reference.fa.fai,readonly \
	--mount type=bind,source="${phasing_output}",target=/output \
	kishwars/pepper_deepvariant:r0.8-gpu \
    run_pepper_margin_deepvariant call_variant \
    -b /input.bam \
    -f /reference.fa \
    -o /output \
    -t 8 \
    -s "${sample_name}" \
    -r "${flt3_region}" \
    --phased_output \
    --ont_r10_q20
}

matched_control_haplotagging_whatshap() {
    # Implement the haplotagging step for the matched control using WhatsHap.
	# Note: while PMDV already produced a haplotagged BAM (PEPPER_MARGIN_DEEPVARIANT_FINAL_OUTPUT.haplotagged.bam), run this step haplotyping step anyway: Seversus' documentation recommends whatshap, and it provides the `--tag-supplementary` option (borderline essential for SV calling quality since supplementary alignments carry most SV signal and Severus expectes HP tags on them).

    local input_phasedVCF="${phasing_output}/PEPPER_MARGIN_DEEPVARIANT_FINAL_OUTPUT.phased.vcf.gz"
	local input_phasedVCF_index="${input_phasedVCF}.tbi"

    docker run --rm \
    --platform linux/amd64 \
    --gpus 1 \
    --cpus 8 \
    --memory 32g \
    --env HOME=/tmp \
    --workdir /output \
    --mount type=bind,source="${input_bam}",target=/input.bam,readonly \
    --mount type=bind,source="${input_bam_bai}",target=/input.bam.bai,readonly \
	--mount type=bind,source="${reference_genome}",target=/reference.fa,readonly \
	--mount type=bind,source="${reference_genome_index}",target=/reference.fa.fai,readonly \
	--mount type=bind,source="${input_phasedVCF}",target=/input.vcf.gz,readonly \
	--mount type=bind,source="${input_phasedVCF_index}",target=/input.vcf.gz.tbi,readonly \
    --mount type=bind,source="${haplotagging_output}",target=/output \
    sv-callers:whatshap-2.8 haplotag \
	--reference /reference.fa \
	/input.vcf.gz \
	/input.bam \
	-o "/output/${sample_name}_haplotagged.bam" \
	--ignore-read-groups \
	--tag-supplementary \
	--skip-missing-contigs \
	--output-threads=4

	samtools index "${haplotagging_output}/${sample_name}_haplotagged.bam"
}


# Create log directories up front: tee opens its log file as soon as each
# pipeline starts, before the function's own mkdir -p has necessarily run.
mkdir -p \
	"${phasing_output}" \
	"${haplotagging_output}"

matched_control_phasing_PEPPER_Margin_DeepVariant 2>&1 | tee "${phasing_output}/phasing_TerminalOutput.log"
matched_control_haplotagging_whatshap 2>&1 | tee "${haplotagging_output}/haplotagging_TerminalOutput.log"




