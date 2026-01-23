#!/usr/bin/bash

find ./data -type f | while read -r file; do
	db_type=$(basename $(dirname $file) | grep -oP '^[^_]+')
	result_dir="results/${db_type}_results"
	genome_file=$(basename $file)

	if [[ ! -d "$result_dir" ]]; then
		mkdir "$result_dir"
	fi

	cctyper --prodigal meta "${file}" "${result_dir}/${genome_file%.*}"
done
