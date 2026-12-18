#!/bin/bash

sbatch() {
  sbr="$(/usr/bin/sbatch "$@")"

  if [[ "$sbr" =~ Submitted\ batch\ job\ ([0-9]+) ]]; then
      echo "${BASH_REMATCH[1]}"
      exit 0
  else
      echo "sbatch failed"
      exit 1
  fi
}

jobid=$(sbatch --job-name='dorado basecall' --wrap="sleep 300")
jobid=$(sbatch --job-name='dorado demux' --dependency=afterok:$jobid --wrap="sleep 400")
jobid=$(sbatch --job-name='bam2fastq' --dependency=afterok:$jobid --wrap="sleep 400")
jobid=$(sbatch --job-name='minmap2 align' --dependency=afterok:$jobid --wrap="sleep 400")
jobid=$(sbatch --job-name='clair variant call' --dependency=afterok:$jobid --wrap="sleep 400")
