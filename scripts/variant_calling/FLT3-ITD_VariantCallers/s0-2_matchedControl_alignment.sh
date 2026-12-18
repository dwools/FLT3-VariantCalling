#!/bin/bash
#SBATCH --partition=campus-new
#SBATCH --time=24:00:00
#SBATCH --cpus-per-task=36
#SBATCH --ntasks=1
#SBATCH --mem=100G
#SBATCH --job-name=DWW_matchedControl_gm24385_flt3_alignment
#SBATCH --output=DWW_matchedControl_gm24385_flt3_alignment.out%j
#SBATCH --mail-type=ALL
#SBATCH --mail-user=dwoolsto@fredhutch.org

set -eo pipefail
echo "Starting alignment for matched control gm24385"

working_dir="/fh/fast/radich_j/nanopore/Data/Bryce_Analysis_Output/nanopore_FLT3_20240621_Flt3_amplicon_B/variants/variant_calling_scripts/FHCC_matchedControlAlignment"
input_bam="${working_dir}/all_pass.vhg002v1.bam"
ref_genome="/fh/fast/radich_j/nanopore/Data/Bryce_Analysis_Output/nanopore_FLT3_20240621_Flt3_amplicon_B/genome/GRCh38_primary_assembly_genome.fa"
output_directory="${working_dir}/matchedControl_gm24385_flt3"
flt3_coord="chr13:28003274-28100592"
target_sq="${working_dir}/tumor_target_sq.txt"

mkdir -p "${output_directory}"

# Purge existing modules
echo "Purging modules!"
ml purge
echo "Modules purged!"

# Load minimap2 module
echo "Loading minimap2!"
module load minimap2

echo "minimap2 module loaded!"

# Load SAMtools module
echo "Loading SAMtools module!"
module load SAMtools
echo "SAMtools module loaded!"

samtools view -H /fh/fast/radich_j/nanopore/Data/Bryce_Analysis_Output/nanopore_FLT3_20240621_Flt3_amplicon_B/barcode_bam_files/101060b6-feca-40e4-807d-eb79553bafe8_SQK-NBD114-24_barcode01.bam \
    | grep '^@SQ' > "${target_sq}"


matchedControl_gm24385_flt3_alignment() {
    local total_cpus="${SLURM_CPUS_PER_TASK:-36}"
    local minimap_threads=$(( total_cpus - 12 )) # Leave 12 for fastq + sort + awk + I/O
    local fastq_threads=2        # -@ 2 → 3 total
    local sort_threads=6         # -@ 6 → 7 total; 7 × 4G = 28G sort memory
    local io_threads=8           # for the standalone index/view steps (sequential, safe)

    echo "Converting matched control BAM to FASTQ"
    samtools fastq -@ "${fastq_threads}" "${input_bam}" |
        minimap2 -t "${minimap_threads}" -ax map-ont \
            "${ref_genome}" - |
            awk -v sqfile="${target_sq}" '
                /^@SQ/ {
                    if (!sq_done) {
                        while ((getline line < sqfile) > 0) print line
                        sq_done = 1
                    }
                    next
                }
                { print }
            ' |
            samtools sort -@ "${sort_threads}" -m 4G \
                -o "${output_directory}/matchedControl_gm24385.bam"

    samtools index -@ "${io_threads}" \
        "${output_directory}/matchedControl_gm24385.bam"

    echo "Extracting FLT3 alignments"
    samtools view -@ "${io_threads}" -b -F 4 \
        -o "${output_directory}/matchedControl_gm24385_flt3.bam" \
        "${output_directory}/matchedControl_gm24385.bam" "${flt3_coord}"

    samtools index -@ "${io_threads}" \
        "${output_directory}/matchedControl_gm24385_flt3.bam"

    echo "Verifying header concordance"
    samtools view -H "${output_directory}/matchedControl_gm24385_flt3.bam" \
        | grep '^@SQ' | diff - "${target_sq}" \
        || { echo "ERROR: Header @SQ order does not match tumor BAM." >&2; exit 1; }
    echo "Header @SQ order matches tumor BAM."
    
    echo "Finished aligning and filtering matched control gm24385 reads for FLT3."
}

matchedControl_gm24385_flt3_alignment

echo "Minimap2 alignment for matched control gm24385 FLT3 completed."

