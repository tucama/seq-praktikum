#!/usr/bin/bash

sample_n=5

fd "dirty" "results/${sample_n}/archeal-operons" -t f -e fasta | while read -r file; do
    result_dir=$(dirname $file)
    genome=$(echo $file | grep -oP "\d+\.\d+")
    # echo $file
    seqkit grep -r -v -s -p '\*' "${file}" > "${result_dir}/${genome}_aa.fasta" 
done

