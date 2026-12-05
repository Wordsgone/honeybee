#!/usr/bin/env python3
"""汇总两两窗口 Fst：读取 fst_*.windowed.weir.fst，输出均值表。

用法: python3 fst_summary.py fst_dir fst_summary.tsv
"""
import glob
import os
import sys


def main():
    work, out = sys.argv[1], sys.argv[2]
    rows = []
    for f in sorted(glob.glob(os.path.join(work, "fst_*.windowed.weir.fst"))):
        vals = []
        with open(f) as fh:
            header = fh.readline().split()
            # 动态定位 FST 列：优先 MEAN_FST，其次 WEIGHTED_FST
            if "MEAN_FST" in header:
                fst_col = header.index("MEAN_FST")
            elif "WEIGHTED_FST" in header:
                fst_col = header.index("WEIGHTED_FST")
            else:
                sys.exit(f"[ERROR] {f} 找不到 FST 列，表头: {header}")
            for line in fh:
                cols = line.split()
                if len(cols) > fst_col:
                    try:
                        vals.append(float(cols[fst_col]))
                    except ValueError:
                        pass
        if vals:
            name = os.path.basename(f).replace("fst_", "").replace(".windowed.weir.fst", "")
            rows.append((name, len(vals), sum(vals) / len(vals)))
    with open(out, "w") as fh:
        fh.write("pair\tn_sites\tmean_fst\n")
        for pair, n, mean in rows:
            fh.write(f"{pair}\t{n}\t{mean:.5f}\n")
    print(f"汇总 {len(rows)} 组 -> {out}")


if __name__ == "__main__":
    main()
