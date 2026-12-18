#!/bin/bash
set -euo pipefail

# Generating VNTR annotation

# Alignments to highly repetitive regions are often ambigous and leads false positives. Severus clusters SVs inside a single VNTR region to uniform the SV representation for each read.

# In the example above, alignment led two deletion inside a vntr. Severus combines two deletions and transform them into a single longer deletion.

# VNTR annotation file for the most commonly used genomes are generated using findTandemRepeats and provided in the vntrs folder .

# To generate VNTR annotation file for a new genome using findTandemRepeats:

# findTandemRepeats --merge <REF>.fa <REF>.trf.bed


base_dir="/mnt/pikachu/dwools/flt3/nanopore_FLT3_20240621_Flt3_amplicon_B/"
input_bam="/mnt/pikachu/dwools/flt3/nanopore_FLT3_20240621_Flt3_amplicon_B/barcode_bam_files/101060b6-feca-40e4-807d-eb79553bafe8_SQK-NBD114-24_barcode01.bam"
input_bam_bai="${input_bam}.bai"
matched_control_phased_VCF="/mnt/pikachu/dwools/flt3/nanopore_FLT3_20240621_Flt3_amplicon_B/matchedControl_gm24385_2023.12/matchedControl_gm24385_flt3/phasing_PEPPER-Margin-DeepVariant_output/PEPPER_MARGIN_DEEPVARIANT_FINAL_OUTPUT.phased.vcf.gz"
matched_control_phased_VCF_index="${matched_control_phased_VCF}.tbi"
reference_genome="${base_dir}/genome/GRCh38_primary_assembly_genome.fa"
reference_genome_index="${base_dir}/genome/GRCh38_primary_assembly_genome.fa.fai"
haplotagging_output="${base_dir}/variants/flt3-itd_results/Severus/prelim_phasing_haplotagging/test_HaplotagTumorBamWithControlPhasedVCF_output"
sample_name="Barcode01"
phased_haplotagged_input_bam="${haplotagging_output}/${sample_name}_haplotagged.bam"
phased_haplotagged_input_index="${phased_haplotagged_input_bam}.bai"
phased_haplotagged_matched_control_bam="${base_dir}/matchedControl_gm24385_2023.12/matchedControl_gm24385_flt3/haplotagging_WhatsHap_output/matchedControl_gm24385_flt3_haplotagged.bam"
phased_haplotagged_matched_control_index="${phased_haplotagged_matched_control_bam}.bai"
Severus_output_dir="${base_dir}/variants/flt3-itd_results/Severus/With_TumorBAMHaplotaggedWithControlPhasedVCF"
vntrs_bed="${base_dir}/genome/human_GRCh38_no_alt_analysis_set.trf.bed"


# Haplotag tumor BAM with the control sample's phased VCF using WhatsHap (experiment)


test_HaplotagTumorBAMWithControlPhasedVCF(){
    # local input_phasedVCF="${base_dir}/phasing_PEPPER-Margin-DeepVariant_output/PEPPER_MARGIN_DEEPVARIANT_FINAL_OUTPUT.phased.vcf.gz"
    # local input_phasedVCF_index="${input_phasedVCF}.tbi"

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
    --mount type=bind,source="${matched_control_phased_VCF}",target=/input.vcf.gz,readonly \
    --mount type=bind,source="${matched_control_phased_VCF_index}",target=/input.vcf.gz.tbi,readonly \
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

test_severus() {
	# Run Severus for variant calling on phased and haplotagged alignments.
	
	docker run --rm \
	--platform linux/amd64 \
	--cpus 8 \
	--memory 32g \
	--env HOME=/tmp \
	--workdir /out \
	--mount type=bind,source="${phased_haplotagged_input_bam}",target=/input.bam,readonly \
	--mount type=bind,source="${phased_haplotagged_input_index}",target=/input.bam.bai,readonly \
	--mount type=bind,source="${phased_haplotagged_matched_control_bam}",target=/matched_control.bam,readonly \
	--mount type=bind,source="${phased_haplotagged_matched_control_index}",target=/matched_control.bam.bai,readonly \
	--mount type=bind,source="${matched_control_phased_VCF}",target=/matched_control_phased.vcf.gz,readonly \
	--mount type=bind,source="${matched_control_phased_VCF_index}",target=/matched_control_phased.vcf.gz.tbi,readonly \
	--mount type=bind,source="${vntrs_bed}",target=/human_GRCh38_no_alt_analysis_set.trf.bed,readonly \
	--mount type=bind,source="${Severus_output_dir}",target=/output \
	sv-callers:severus-1.7 \
	--target-bam /input.bam \
	--control-bam /matched_control.bam \
	--out-dir /output \
    -t 8 \
	--phasing-vcf /matched_control_phased.vcf.gz \
	--vntr-bed /human_GRCh38_no_alt_analysis_set.trf.bed \
	--min-aligned-length 500 \
	--min-sv-size 20

}


mkdir -p "${haplotagging_output}"
# test_HaplotagTumorBAMWithControlPhasedVCF

test_severus