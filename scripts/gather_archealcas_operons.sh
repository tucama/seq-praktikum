#!/usr/bin/bash

sample_n=5
WORKING_DIR="~/Documents/unileipzig/01-seq/praktikum"
# cctype_results_file="results/${sample_n}/cctyper/CRISPR_Cas_merged.tsv"
cctype_results="results/${sample_n}/cctyper"
data_dir="data/${sample_n}"

rm "results/${sample_n}/archeal-operons/" -r

fd "operons\." "${cctype_results}" -t f | while read -r file; do
	db_type=$(echo $file | grep -oP "[A-Z]+")
	result_dir="results/${sample_n}/archeal-operons/${db_type}_results"
    genome_dir=$(dirname $file)
    genes_file="${genome_dir}/genes.tab"
    genome=$(basename $genome_dir)

	if [[ ! -d "$result_dir" ]]; then
		mkdir "$result_dir" -p
	fi

    cut -f 1,11 $file | tail -n +2 | while read -r operon; do 
        contig=$(echo $operon | cut -f 1 -d ' ')
        pos=$(echo $operon | sd ", " "," | tr -d "[" | tr -d "]" | cut -f 2 -d " " | sd "," " ")
        for curr_pos in $pos; do 
            start_end=$(rg "${contig}.*\t${curr_pos}$" "${genes_file}" | cut -f 2,3)
            start=$(echo $start_end | cut -f1 -d ' ')
            end=$(echo $start_end | cut -f2 -d ' ')
            genome_file=$(fd "${genome}" "$data_dir" -t f)

            echo "Appending ${contig}_${curr_pos} range ${start}:${end} to ${result_dir}/${genome}.fasta"
            seqkit grep -p "${contig}" "${genome_file}" | seqkit subseq -r "${start}:${end}" | seqkit replace -p "${contig}" -r "${contig}_${curr_pos}" >> "${result_dir}/${genome}_nucl.fasta"
            transeq -trim -frame 6 -sequence "${result_dir}/${genome}_nucl.fasta" -outseq "${result_dir}/${genome}_aa_dirty.fasta" 
        done
    done
done

