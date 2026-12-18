#!/bin/bash
#SBATCH --partition=short
#SBATCH --cpus-per-task=1
#SBATCH --gpus=1
#SBATCH --ntasks=1
#SBATCH --job-name=SlurmInfo_short
#SBATCH --output=SlurmInfo_shortOut_%j.txt

hostname
cat /etc/os-release
lscpu | grep -E 'Model name|CPU\(s\)|Architecture'
free -h
srun --version
apptainer --version
nvidia-smi
