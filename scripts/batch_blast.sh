#!/usr/bin/bash

dataset_number=$1

fd . "results/$dataset_number/cctyper/" -t f --min-depth 4 | while read -r file; do
    filename=$(basename $file .fa)
    database_result_dir=$(echo $file | grep -oP "[A-Z]+_results")
    genome_result_dir="$(echo $file | grep -oP "\d+\.\d+" )"
    out_dir="./results/${dataset_number}/blast/${database_result_dir}/${genome_result_dir}"

    if [[ ! -d "${database_result_dir}" ]]; then
        mkdir -p "${out_dir}"
    fi 

    blastn -num_threads 8 -query "${file}" -db "./data/virus_db" -outfmt "6" 

    # if [[ ! -s "${out_dir}/${filename}_blast.txt" ]]; then
    #     rm "${out_dir}" -r
    # fi

done
