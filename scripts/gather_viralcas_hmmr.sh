#!/usr/bin/bash

sample_n=5
hmmr_dir="./results/$sample_n/viral-hmmr"
cas_dir="./results/$sample_n/viral-casprots"
viral_aa_file="./results/5/viralaminoacids.fa"

fd "viral" $hmmr_dir -t f -e fa -x rm
fd "viral" $cas_dir -t f -e fa -x rm

fd . "$hmmr_dir" -t f -e tbl | while read -r cas_hmmr; do
    cas_prot=$(basename $cas_hmmr .tbl)
    rg "^[^#]" "$cas_hmmr" | cut -f1 -d ' ' | sort -u | while read -r aminoacid; do 
        echo "$cas_prot in this $aminoacid"
        seqkit grep -p "${aminoacid}" "${viral_aa_file}" >> "${cas_dir}/${cas_prot}.fa"
    done

done

