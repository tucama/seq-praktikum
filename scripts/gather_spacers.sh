#!/usr/bin/bash

dataset_number="${1}"

# fd . "results/$dataset_number/cctyper/" -t f --min-depth 4 | sed "s/\//\\t/g" | cut -f 2,4,5,7 | sed "s/_results//"

outfile="results/$dataset_number/merged/spacers_merged.tsv"

echo -e "genome\tcrispr\tspacers\tdataset\tdatabase" > $outfile

fd . "results/$dataset_number/cctyper/" -t f --min-depth 4 | while read -r file; do
    columns=$(echo $file | sed "s/\// /g")
    dataset=$(echo $columns | cut -f 2 -d ' ')
    database=$(echo $columns | cut -f 4  -d ' '| sed "s/_results//g")
    genome=$(echo $columns | cut -f 5 -d ' ')
    crispr=$(echo $columns | cut -f 7 -d ' ' | sed -E "s/\..+$//")
    spacers=$(cat $file | grep ">" | tr -d ">" | python3 -c "import sys; print([l.strip() for l in sys.stdin.readlines()])")

    echo -e "${genome}\t${crispr}\t${spacers}\t${dataset}\t${database}" >> "$outfile"
    # echo $crispr

done


