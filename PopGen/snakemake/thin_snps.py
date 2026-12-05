#!/usr/bin/env python3
"""按物理距离抽稀 SNP：每 WINDOW bp 保留 1 个位点（系统树专用）。

用法: python3 thin_snps.py input.vcf.gz output.vcf window
"""
import gzip
import sys


def main():
    vcf, out, win = sys.argv[1], sys.argv[2], int(sys.argv[3])
    last = {}
    n_in = n_out = 0
    with gzip.open(vcf, "rt") as fh, open(out, "w") as fo:
        for line in fh:
            if line.startswith("#"):
                fo.write(line)
                continue
            n_in += 1
            cols = line.split("\t", 3)
            chrom, pos = cols[0], int(cols[1])
            if pos - last.get(chrom, 0) < win:
                continue
            last[chrom] = pos
            fo.write(line)
            n_out += 1
    print(f"VCF 位点: {n_in} -> 抽稀保留: {n_out} (窗口 {win} bp)")


if __name__ == "__main__":
    main()
