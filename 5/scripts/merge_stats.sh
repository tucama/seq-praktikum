#!/usr/bin/bash

# run through cctyper result dir
# check entry with most files
# for each of these files create a merged version from others

WORKING_DIR="results/stats"
DATA_DIR="data/"

merged_file="results/merged/stats_merged.tsv"
rm "$merged_file"

fd -t f . $WORKING_DIR -e tsv | while read -r stat_file; do 

    origin_db=$(basename "$stat_file" .tsv | grep -oP "^[^_]+")

    header="$(head -1 "${stat_file}" | tr '[:upper:]' '[:lower:]') origin"

    if [[ ! -f "${merged_file}" ]]; then
        echo $header > "${merged_file}"
    fi

    tail -n +2 "$stat_file" | sed "s/$/\\t${origin_db}/" >> "$merged_file"

    # sed "s/, /,/g" $merged_file -i
    sed "s/ /\\t/g" $merged_file -i

done

