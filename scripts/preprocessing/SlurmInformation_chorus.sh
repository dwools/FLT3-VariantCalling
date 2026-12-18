#!/bin/bash
#SBATCH --partition=chorus
#SBATCH --gpus=1
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --job-name=DWW_chorus_information
#SBATCH --output=DWW_chorus_informationOut_%j.txt

hostname
cat /etc/os-release
lscpu | grep -E 'Model name|CPU\(s\)|Architecture'
free -h
srun --version
apptainer --version
nvidia-smi