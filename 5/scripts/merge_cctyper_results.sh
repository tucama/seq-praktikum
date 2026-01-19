#!/usr/bin/bash

# run through cctyper result dir
# check entry with most files
# for each of these files create a merged version from others

WORKING_DIR="results/cctyper/"
DATA_DIR="data/"

genome_dir=$(fd . $WORKING_DIR -t f --max-depth 3 -x echo {//} | sort | uniq -c | sort -g | sed 's/\ */ /' | cut -d ' ' -f 3 | tail -1)
genome=$(basename $genome_dir)

fd -t f . $genome_dir -e tab | while read -r out_file_model; do 

    out_file_model_name=$(basename $out_file_model .tab)
    merged_file="results/merged/${out_file_model_name}_merged.tsv"
    header="$(head -1 $out_file_model) origin"

    if [[ ! -f "${merged_file}" ]]; then
        echo $header > $merged_file

        fd $out_file_model_name $WORKING_DIR | while read -r out_file; do
            genome_number=$(basename $(dirname $out_file))
            echo $(tail -n +2 $out_file | sed "s/$/\\t$genome_number/") >> $merged_file
        done
    fi

    sed "s/, /,/g" $merged_file -i
    sed "s/ /\\t/g" $merged_file -i
done

