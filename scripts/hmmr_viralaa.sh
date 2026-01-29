#!/usr/bin/bash

sample_n=5
hmmr_dir="./results/$sample_n/viral-hmmr"
viralaa_file="./results/${sample_n}/viralaminoacids.fa"
hmmr_prof_dir="./data/hmm_profiles"

fd . "$hmmr_prof_dir" -t f | while read -r hmmr_prof_file; do
    cas_prot=$(basename $hmmr_prof_file .hmm)
    # echo "$hmmr_prof_file" "$viralaa_file" --tblout "${hmmr_dir}/${cas_prot}.tbl"

    hmmsearch -E 1e-05 --tblout "${hmmr_dir}/viral-${cas_prot}.tbl" "$hmmr_prof_file" "$viralaa_file"
done

mkdir "${hmmr_dir}/notempty"

rg "^[^#]" -l ${hmmr_dir} | xargs -I {} mv {} "${hmmr_dir}/notempty"

rm "${hmmr_dir}/*"

mv "${hmmr_dir}/notempty/*" ${hmmr_dir}

rmdir "${hmmr_dir}/notempty"


