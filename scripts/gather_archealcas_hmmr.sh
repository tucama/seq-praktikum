#!/usr/bin/bash

sample_n=5
hmmr_dir="./results/$sample_n/archeal-hmmr"
cas_dir="./results/$sample_n/archeal-casprots"
archeal_aa_file="./results/5/archealcasaa.fasta"

fd "archeal" $hmmr_dir -t f -e fa -x rm
fd "archeal" $cas_dir -t f -e fa -x rm

fd . "$hmmr_dir" -t f -e tbl | while read -r cas_hmmr; do
    cas_prot=$(basename $cas_hmmr .tbl)
    rg "^[^#]" "$cas_hmmr" | cut -f1 -d ' ' | sort -u | while read -r aminoacid; do 
        echo "$cas_prot in this $aminoacid"
        seqkit grep -p "${aminoacid}" "${archeal_aa_file}" >> "${cas_dir}/${cas_prot}.fa"
    done

done

