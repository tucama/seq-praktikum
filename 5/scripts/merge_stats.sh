#!/usr/bin/bash

# run through cctyper result dir
# check entry with most files
# for each of these files create a merged version from others

WORKING_DIR="results/stats/"
DATA_DIR="data/"

fd -t f . $WORKING_DIR -e tsv | while read -r stat_file; do 

    stat_file_name=$(basename "$stat_file" .tsv)
    merged_file="$WORKING_DIR/stats_merged.tsv"
    header="$(head -1 "${stat_file}" | tr '[:upper:]' '[:lower:]')"

    if [[ ! -f "${merged_file}" ]]; then
        echo $header > "${merged_file}"
    fi
    bat "$stat_file" --line-range 2: -p >> $merged_file

    # echo $(tail -n +2 "$stat_file") >> $merged_file

    sed "s/, /,/g" $merged_file -i
    sed "s/ /\\t/g" $merged_file -i

done

