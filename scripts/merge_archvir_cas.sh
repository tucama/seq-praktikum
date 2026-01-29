#!/usr/bin/bash
sample_n=5
vircas_dir="results/${sample_n}/viral-casprots"
archcas_dir="results/${sample_n}/archeal-casprots"
merged_dir="results/${sample_n}/merged-casprots"

fd . "${vircas_dir}" -t f | while read -r vir_cas; do
    # echo $vir_cas
    casprot=$(basename $vir_cas .fa |cut -f2- -d "-")

    [[ ! -d $merged_dir ]] && mkdir $merged_dir
    
    if [[ -s "${archcas_dir}/archeal-${casprot}.fa" ]]; then
        cat "${archcas_dir}/archeal-${casprot}.fa" > "${merged_dir}/${casprot}.fa"
        cat "${vircas_dir}/viral-${casprot}.fa" >> "${merged_dir}/${casprot}.fa"
    fi
done
