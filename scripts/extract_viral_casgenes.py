from Bio import SeqIO
from Bio.Seq import Seq
import re

viral_orphans_cas_file = "results/5/viralcas_id_rg.tsv"
viralgenomes_file = "results/5/viralgenomes_match.fna"

with open(viral_orphans_cas_file, "r") as file:
    cas_sequences = {line.split()[0]: line.split()[1:] for line in file.readlines()}

viral_genomes = list(SeqIO.parse(viralgenomes_file, "fasta"))

with open("test.fasta", "w") as out:
    for cas_seq, seq_range in cas_sequences.items():
        for genome in viral_genomes:
            id = genome.id
            seq = genome.seq
            if cas_seq in id:
                start_range=int(seq_range[0].split(":")[0])-1
                end_range=int(seq_range[0].split(":")[1])-1
                if len(seq_range) > 1:
                    # reverse
                    region = seq[end_range:start_range].reverse_complement()
                else:
                    region = seq[start_range:end_range]
                out.write(f">{id}_{seq_range[0]}\n")
                out.write(f"{str(region)}\n")


