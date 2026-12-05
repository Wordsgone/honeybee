#!/usr/bin/env python3
"""把 plink .bim 第一列的 NC_ contig 名重编码为整数 1..N。

ADMIXTURE 只接受整数染色体号；.bed 不含染色体标签，改 .bim 即可。
映射是幂等的：输入若已是 1..N，输出保持 1..N，重复运行安全。
用法: python3 recode_bim.py pruned.bim
"""
import sys


def main():
    path = sys.argv[1]
    with open(path) as fh:
        lines = fh.readlines()
    mapping = {}
    out_lines = []
    for line in lines:
        cols = line.rstrip("\n").split("\t")
        chrom = cols[0]
        if chrom not in mapping:
            mapping[chrom] = len(mapping) + 1
        cols[0] = str(mapping[chrom])
        out_lines.append("\t".join(cols) + "\n")
    with open(path, "w") as fh:
        fh.writelines(out_lines)
    print(f"染色体重编码: {len(mapping)} 个 contig -> 1..{len(mapping)}")


if __name__ == "__main__":
    main()
