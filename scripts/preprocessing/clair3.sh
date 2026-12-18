#!/bin/bash
set -e  # Exit immediately if a command exits with a non-zero status
echo "Starting Clair3 script!"

shopt -s extglob
echo "schopt extglob run!"
shopt -s nullglob
echo "shopt nullglob run!"
inputArgs=("$@")
echo "inputArgs established!"

# Change directory to working directory
cd /fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output

# Purge existing modules
echo "Purging existing modules!"
ml purge
echo "Existing modules purged!"

# Don't need to load Apptainer module on the chorus partition.
# # Load Apptainer module
# echo "Loading Apptainer module!"
# module load Apptainer
# echo "Apptainer module loaded!"

# Load Miniconda module
echo "Loading Miniconda module!"
# module load Miniconda3/4.9.2
module load Miniconda3/23.10.0-1
echo "Miniconda module loaded!"

# Make a directory for Clair3 output
mkdir -p 6_clair3Output

# Make a directory for each barcode
directory_titles=()
echo "Making output directories!"
for file in ./5_minimap2Output_clair3Input_AlignedBamFiles/*.bam; do
    file_title=("$(basename "$file" .bam)")
    directory_titles+=("${file_title}")
    mkdir -p ./6_clair3Output/${file_title}
done
echo "Output directories made!"

# Set clair3 parameters
echo "Setting Clair3 parameters!"
INPUT_DIR="/fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output/5_minimap2Output_clair3Input_AlignedBamFiles"
REF_DIR="/fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output"
THREADS="8"
MODEL_NAME="r1041_e82_400bps_sup_v500"
echo "Clair3 parameters set!"

# Count files
count=0
directoryFileCount=${#directory_titles[@]}
echo "There are ${directoryFileCount} files to variant call!"

# Clair3 FOR loop
echo "Starting Clair3 FOR loop!"
for title in "${directory_titles[@]}"; do
    echo "Variant calling ${title}!"
    OUTPUT_DIR="/fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output/6_clair3Output/${title}/"
    
    # Create output directory if it doesn't exist
    mkdir -p "${OUTPUT_DIR}"
    
    echo "The input directory is ${INPUT_DIR}!"
    echo "The output directory is ${OUTPUT_DIR}!"
    
    # Debug: Print the model path
    MODEL_PATH="$HOME/rerio/clair3_models/${MODEL_NAME}"
    echo "Model path: ${MODEL_PATH}"
    
    # Check if the model path exists
    if [ ! -d "${MODEL_PATH}" ]; then
        echo "[ERROR] Model path not found: ${MODEL_PATH}"
        exit 1
    fi
    
    # Run Clair3 variant calling
    # apptainer -v exec -B "${INPUT_DIR},${OUTPUT_DIR},${REF_DIR},${TMPDIR}" clair3_latest.sif /opt/bin/run_clair3.sh \
    # unset TMPDIR
    apptainer -v exec -B "${INPUT_DIR},${OUTPUT_DIR},${REF_DIR},${TMPDIR}" clair3_latest.sif /opt/bin/run_clair3.sh \
        --bam_fn="${INPUT_DIR}/${title}.bam" \
        --ref_fn="${REF_DIR}/ref_chr13.fa" \
        --threads="${THREADS}" \
        --platform="ont" \
        --model_path="${MODEL_PATH}" \
        --output="${OUTPUT_DIR}"
    
    count=$((count + 1))
    echo "Finished variant calling ${count}/${directoryFileCount} files!"
done
echo "Clair3 FOR loop finished!"

echo "Purging modules (clair3)!"
ml purge
echo "Modules purged (clair3)!"

# The -B is a bind function that mounts the input and output directories to the container. You can mount additional directories by separating them with commas. If the model you need is in a different directory, you can mount that directory as well.

# Problem 1: Making the models available.
#   The error that would get thrown is "Error: [ERROR]: Model path not found"

# Problem 1 Solution:
#   The model we needed was not itself in the container's opt/models/${MODEL_NAME} directory. Instead, it was among the files needed in the Rerio remote repository (link to it in Clair3's GitHub documentation). We needed to clone rerio repository - which has dorado and clair3 models - to the working directory. The remote repository is https://github.com/nanoporetech/rerio.git. After cloning the rerio repository, we needed run the python script therein to download the models. The script is located at rerio/clair3_models/download_models.py.


# Problem 2: Mounting $TMPDIR. 
#   The error that would get thrown is: "Error in tempfile() using template /loc/scratch/2409270/parXXXXX.par: Parent directory (/loc/scratch/2409270/) does not exist at /opt/conda/envs/clair3/bin/parallel line 5150." Or something similar, followed by warnings such as 
#"[WARNING] No vcf file found with prefix:/fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output/6_clair3Output/SQK-NBD114-24_barcode03/tmp/pileup_output/pileup, output empty vcf file
#[WARNING] Copying pileup.vcf.gz to /fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output/6_clair3Output/SQK-NBD114-24_barcode03/merge_output.vcf.gz"

# Problem 2 Solution:
#   There are two solutions: Add the TMPDIR to the -B argument or unset TMPDIR. We chose the former because it is more perforant.
#   Details:
#   Running GrabNode creates a temporary directory, labeled with the variable "$TMPDIR" for the job. On the cluster node, this temporary directory is /loc/scratch/2409270, again labeled with the variable $TMPDIR. This process is a SLURM operation (SLURM is the cluster's workload manager) that creates a temporary space for your job to use to store temporary files created by your tasks' workflows. 
# This TMPDIR directory needs to be mapped/bound to the container to store temporary files created by the job. Mounting it makes it available for Apptainer to use to store the temporary files that get created while running Clair3. Clair3's GitHub documentation code doesn't mount $TMPDIR and we don't know why. Without it, we enounter an error: "Error in tempfile() using template /loc/scratch/2409270/parXXXXX.par: Parent directory (/loc/scratch/2409270/) does not exist at /opt/conda/envs/clair3/bin/parallel line 5150." Or something similar, followed by warnings such as "[WARNING] No vcf file found with prefix:/fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output/6_clair3Output/SQK-NBD114-24_barcode03/tmp/pileup_output/pileup, output empty vcf file
#[WARNING] Copying pileup.vcf.gz to /fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output/6_clair3Output/SQK-NBD114-24_barcode03/merge_output.vcf.gz" 
#   More on $TMPDIR's functional purpose: The $TMPDIR variable is set by the GrabNode process and is used by the job to store temporary files. The temporary files are stored in the TMPDIR directory. The temporary files are created by the job's tasks and are deleted when the job is finished. The temporary files are not stored in the container. 


# Problem 3: Mounting the path to the reference file.
#   I'm not sure if this is a problem, but I'm including it here for completeness.

# Problem 3 Solution:
#   Define "REF_DIR" as the path to the reference file's directory. Then, mount it in the -B argument.



##### SCRAP #####

# echo "Pulling docker pre-build image!"
# apptainer pull docker://hkubal/clair3:latest
# echo "Docker image pulled!"

# Throws error if the .sif file already exists.
    # apptainer -v exec \
    #     -B ${INPUT_DIR},${OUTPUT_DIR} \
    #     clair3_latest.sif \
    #     /opt/bin/run_clair3.sh \
    #     --bam_fn=${INPUT_DIR}/${title}.bam \    ## change your bam file name here
    #     --ref_fn=/fh/fast/radich_j/nanopore/Analysis/dw_training_output/flt3_rhino_output/ref_chr13.mmi \       ## change your reference file name here
    #     --threads=${THREADS} \               ## maximum threads to be used
    #     --platform="ont" \                   ## options: {ont,hifi,ilmn}
    #     --model_path="/opt/models/${MODEL_NAME}" \ 
    #     --output=${OUTPUT_DIR}               ## absolute output path prefix

# Need a sequence file (reference .fa file, different from the .mmi file used in minimap) and an annnotation file. 
# I ran this independently in the terminal: cp /shared/biodata/reference/iGenomes/Homo_sapiens/UCSC/hg38/Sequence/Chromosomes/chr13.fa ./ref_chr13.fa
# samtools faidx ref_chr13.fa






