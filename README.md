# Directory for student Arthur Araújo de Laceda
# Sequenzanalyse Praktikum

# Task 1
Genomes were downloaded from UNILEIPZIGs servers

task one was made using jupyter notebook and python pandas and seaborne for some EDA of the dataset and samples used

***PRINT plots here TODO***

Stats files on the datasets quality were divided per dataset and were merged using the bash script `./scripts/merge_stats.sh`

Information on CRISPR-Cas regions on Archea genome were extracted using the programm CCTyper, it was run in batch using the bash script `./scripts/batch_cctyper.sh`

CCTyper outputed files for all genomes were merged using the bash script `./scripts/merge_cctyper_results.sh`

The same notebook was also used for some EDA on outputed data from CCTyper


check `task1.ipynb`
# Task 2
***GOAL***: identify viruses that can be targeted by the CRISPR-Cas system of a given archaea

All Spacer sequences are stored with the Directory structure

`./results/${sample}/cctyper/${dataset}/${genome}/spacers/${crispr_array}.fa`

E.g.:`./results/5/cctyper/EURY_results/1915817.3/spacers/DANO01000015_1.fa`

## steps:
1 - Gather all curated spacers (outputed in `./results/${sample}/cctyper/CRISPR_Cas_merged.tsv`) to one fasta file

```bash
# Rusts sd-sed alternative to sed
$cut results/5/cctyper/CRISPR_Cas_merged.tsv -f 5 | tr -d "[" | tr -d "'" | tr -d "]" | sd "," "\n" | tail -n +2 | xargs -I {} fd {}.fa results/5/cctyper/ | xargs -I {} cat {}
```

2 - Blast Spacers (Archea DNA) against a Virus database to check and what virus dna the spacers correspond to

```bash
# Download Virus Database from UNI server
$cp /path/in/server/virus_db.zip ./praktikum/data/
$unzip ./praktikum/data/virus_db.zip

# Create local Blast virus_db
$makeblastdb -dbtype nucl -in ./data/imgvr_virus_genomes.fna -out ./data/virus_db

# Run Blast
$blastn -num_threads 8 -query ./results/5/blast/spacers_merged_curated.fa -db data/virus_db -outfmt "6 qseqid sseqid pident length qstart qend qcovs evalue" > ./results/5/blast/spacers_merged_curated_blast.tsv
```

`./results/5/blast/spacers_merged_curated_blast.tsv` stores blast output. Second column shows Virus genomes that match Archeal spacers

I found this cool tool to parse `.fasta` writen in go called "seqkit"

```bash
# Install seqkit
$conda install -c bioconda seqkit

# Extract matched virus genomes from virus database
# grep the header ids  with seqkit and it will return the sequences
$cut -f 2 ./results/5/blast/spacers_merged_curated_blast.tsv | sort -u > viralgenomes_ids.tmp.txt
# OBS: Somehow is piping not working this time so we can use a tmp file
$seqkit grep -f viralgenomes_ids.tmp.txt ./data/imgvr_virus_genomes.fna -o ./results/blast/viralgenomes_match.fna

$rm viralgenomes_ids.tmp.txt
```

***TIP*** `$uniq` and `$sort -u` are different, we want sort most of the times
# Task 3
***GOAL:*** identify potential orphan genes within viral genomes, focusing on Cas proteins from CRISPR loci. You will use the HMM profiles of Cas proteins that are applied by CRISPRCasTyper to search for incomplete or fragmented Cas protein sequences in viral genomes.

## Steps:
1 - Translate Virus genomes into proteins

```bash
#getorf
$getorf -sequence ./results/5/blast/viralgenomes_match.fna -outseq ./results/5/blast/viralaminoacids_match.fa -find 1
```

2 - Survey Viral proteins against acheal Cas proteins using hmm profiles
```bash
# Download profiles from server
$cp /path/in/server/HMM_profiles ./praktikum/data/hmm_profiles/

# Run hmmsearch
# rusts fd-find alternative to find
$fd . ./data/hmm_profiles/profiles -t f -x hmmsearch -E 1e-05 {} ./results/5/blast/viralaminoacids_match.fa > ./results/5/hmm_cas_hits.tbl
```

All hmm_profiles were surveid against `viralaminoacids_match.fa` and all stored in one single file `./results/5/hmm_cas_hits.tbl`, the no hits outputs were removed from the file using a nvim macro
```bash
$nvim ./results/5/hmm_cas_hits.tbl
```
```nvim
# start recording macro and store macro on d
qd

# search string "no hits"
/no hits

# search backwards string "hmmsearch"
?hmmsearch ::

# start selection mode
shift+V

# search string "[ok]"
/[ok]

# delete selection
d

#finish macro
q

# run macro 1000 times
1000@d
```

3 - Extract the region of viral genome that codes these proteins

Extract from `./results/5/hmm_cas_hits.tbl` the id and range
```bash
# rusts ripgrep alternative to grep
# rusts sd-sed alternative to sed
# multiple matches that are exactli the same
$rg ">>" hmm_cas_hits.tbl | sd ">> " "" | tr -d "[" | tr -d "]" | sd " - " ":" | tr -d "(" | sd " SENSE\)" "" | sd " +" "\t" | sd "_\d+\t" "\t" | sort -u > viralcas_id_rg.tsv
```

Now extract the viral renome regions, for that ill have to use a biopython script `./scripts/extract_viral_casgenes.py`


