#!/usr/bin/env python3
"""从 VCF header 提取 NC_ contig，生成 bcftools -R 区域文件。

bcftools 1.3.1 的 -i 表达式不支持 CHROM，故用 -R 区域文件过滤。
用法: python3 make_nc_regions.py input.vcf.gz output.tsv
"""
import gzip
import re
import sys


def main():
    vcf, out = sys.argv[1], sys.argv[2]
    n = 0
    with gzip.open(vcf, "rt") as fh, open(out, "w") as fo:
        for line in fh:
            if line.startswith("##contig"):
                m = re.search(r"[<,]ID=([^,>]+).*length=(\d+)", line)
                if m and m.group(1).startswith("NC_"):
                    fo.write(f"{m.group(1)}\t1\t{m.group(2)}\n")
                    n += 1
            elif line.startswith("#CHROM"):
                break
    print(f"NC contig: {n} 个 -> {out}")


if __name__ == "__main__":
    main()
