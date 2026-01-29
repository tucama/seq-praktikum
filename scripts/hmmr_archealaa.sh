#!/usr/bin/bash

sample_n=5
hmmr_dir="./results/$sample_n/archeal-hmmr"
archeal_operons_file="./results/${sample_n}/archealcasaa.fasta"
hmmr_prof_dir="./data/hmm_profiles"

fd . "$hmmr_prof_dir" -t f | while read -r hmmr_prof_file; do
    cas_prot=$(basename $hmmr_prof_file .hmm)

    hmmsearch -E 1e-05 --tblout "${hmmr_dir}/archeal-${cas_prot}.tbl" "$hmmr_prof_file" "$archeal_operons_file"
done

mkdir "${hmmr_dir}/notempty" -p

rg "^[^#]" -l ${hmmr_dir} | xargs -I {} mv {} "${hmmr_dir}/notempty"
