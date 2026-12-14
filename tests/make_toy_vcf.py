#!/usr/bin/env python3
"""Regenerate test_data/toy.vcf: 3 breeds, known breed-specific variants."""
import sys
out = sys.argv[1] if len(sys.argv) > 1 else "test_data/toy.vcf"
samples = ["BreedA", "BreedB", "BreedC"]
# (pos, ref, alt, genotypes A,B,C)
rows = [
    (100, "A", "G",  ["0/1", "0/0", "0/0"]),  # SNP unique to A
    (200, "C", "T",  ["1/1", "0/0", "0/0"]),  # SNP unique to A
    (300, "G", "A",  ["0/0", "0/1", "0/0"]),  # SNP unique to B
    (400, "T", "C",  ["0/1", "0/1", "0/0"]),  # SNP shared A,B
    (500, "A", "C",  ["1/1", "1/1", "1/1"]),  # SNP shared by all
    (600, "G", "T",  ["0/0", "0/0", "0/1"]),  # SNP unique to C
    (700, "A", "AT", ["0/0", "0/0", "1/1"]),  # INDEL unique to C
    (800, "CA", "C", ["0/1", "0/0", "0/0"]),  # INDEL unique to A
    (900, "G", "GC", ["0/1", "0/1", "0/0"]),  # INDEL shared A,B
    (1000, "T", "TA", ["0/0", "0/1", "0/0"]), # INDEL unique to B
]
with open(out, "w") as f:
    f.write("##fileformat=VCFv4.2\n##contig=<ID=chr1,length=2000>\n")
    f.write('##FORMAT=<ID=GT,Number=1,Type=String,Description="Genotype">\n')
    f.write("#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\tFORMAT\t" + "\t".join(samples) + "\n")
    for pos, ref, alt, gts in rows:
        f.write(f"chr1\t{pos}\t.\t{ref}\t{alt}\t50\tPASS\t.\tGT\t" + "\t".join(gts) + "\n")
