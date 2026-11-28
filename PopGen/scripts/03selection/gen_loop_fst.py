#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
读取群名列表文件，把两两 FST 的 vcftools 命令写入 loop_fst.sh
（源自笔记《双循环fst》，改为 honeybee 项目路径并完善健壮性）

输入：群名文本文件，每行一个群体名（car / cau / ...；写 car.txt 也可以）
输出：loop_fst.sh（默认当前目录），内含 C(n,2) 条 vcftools --weir-fst-pop 命令

用法：
    python3 gen_loop_fst.py groups.txt
    python3 gen_loop_fst.py groups.txt --window-size 50000 --window-step 25000
    python3 gen_loop_fst.py groups.txt --script /path/to/loop_fst.sh --dry-run

从 popmap.tsv 生成 groups.txt：
    cut -f2 /home/July/honeybee/PopGen/config/popmap.tsv | grep -v '^#' | sort -u > groups.txt
"""

import argparse
import os
import sys
from itertools import combinations
from pathlib import Path

# honeybee 项目默认路径
DEFAULT_VCF = "/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
DEFAULT_LISTS_DIR = "/home/July/honeybee/PopGen/config/pop_sample"
DEFAULT_OUT_DIR = "/home/July/honeybee/PopGen/03selection/fst"
DEFAULT_SCRIPT = "loop_fst.sh"


def read_groups(path):
    """读群名：去空白/CRLF、跳过空行和 # 注释、去重且保持顺序"""
    groups, seen = [], set()
    with open(path, encoding="utf-8") as f:
        for lineno, raw in enumerate(f, 1):
            g = raw.strip()
            if not g or g.startswith("#"):
                continue
            if g in seen:
                print(f"[WARN] 第 {lineno} 行重复群体 {g}，跳过", file=sys.stderr)
                continue
            seen.add(g)
            groups.append(g)
    if len(groups) < 2:
        raise ValueError(f"{path} 中有效群体少于 2 个，无法生成两两 FST")
    return groups


def list_path(lists_dir, g):
    """群体对应的样本列表文件；群名未带扩展名时补 .txt"""
    p = Path(lists_dir) / g
    return p if p.suffix else Path(str(p) + ".txt")


def out_name(g):
    """输出前缀用群体名，去掉可能的 .txt/.list 后缀"""
    for ext in (".txt", ".list"):
        if g.lower().endswith(ext):
            return g[:-len(ext)]
    return g


def main():
    ap = argparse.ArgumentParser(description="生成两两 FST 的 vcftools 命令脚本")
    ap.add_argument("groups", help="群名列表文件，每行一个群体")
    ap.add_argument("--vcf", default=DEFAULT_VCF, help="输入 gzVCF")
    ap.add_argument("--lists-dir", default=DEFAULT_LISTS_DIR, help="各群体样本列表所在目录")
    ap.add_argument("--out-dir", default=DEFAULT_OUT_DIR, help="FST 结果输出目录")
    ap.add_argument("--script", default=DEFAULT_SCRIPT, help="生成的 shell 脚本路径")
    ap.add_argument("--window-size", type=int, default=100000, help="窗口大小 bp")
    ap.add_argument("--window-step", type=int, default=50000, help="窗口步长 bp")
    ap.add_argument("--dry-run", action="store_true", help="只打印脚本内容，不写文件")
    args = ap.parse_args()

    groups = read_groups(args.groups)
    pairs = list(combinations(groups, 2))

    # 生成前先检查所有样本列表文件，避免写出一半才发现缺文件
    missing = [str(list_path(args.lists_dir, g)) for g in groups
               if not list_path(args.lists_dir, g).is_file()]
    if missing:
        sys.exit("[ERROR] 缺少群体样本列表文件:\n  " + "\n  ".join(missing)
                 + "\n请先用 fst.sh 从 popmap.tsv 拆分，或检查 --lists-dir")

    lines = [
        "#!/usr/bin/env bash",
        "# 由 gen_loop_fst.py 自动生成：群体两两 FST（vcftools --weir-fst-pop）",
        f"# 群体 ({len(groups)}): {' '.join(groups)}",
        f"# 组合数: {len(pairs)}",
        "set -euo pipefail",
        'export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"',
        "",
    ]
    for g1, g2 in pairs:
        n1, n2 = out_name(g1), out_name(g2)
        lines += [
            f'echo ">>> Fst: {n1} vs {n2}"',
            f"vcftools --gzvcf {args.vcf} \\",
            f"  --weir-fst-pop {list_path(args.lists_dir, g1)} \\",
            f"  --weir-fst-pop {list_path(args.lists_dir, g2)} \\",
            f"  --fst-window-size {args.window_size} --fst-window-step {args.window_step} \\",
            f"  --out {os.path.join(args.out_dir, f'fst_{n1}_{n2}')}",
            "",
        ]
    lines.append('echo "完成: $(date)"')
    script = "\n".join(lines) + "\n"

    if args.dry_run:
        sys.stdout.write(script)
        return

    with open(args.script, "w", encoding="utf-8", newline="\n") as f:
        f.write(script)
    os.chmod(args.script, 0o755)
    print(f"已生成 {args.script}：{len(groups)} 个群体，{len(pairs)} 条 FST 命令")
    print(f"VCF: {args.vcf}")
    print(f"样本列表目录: {args.lists_dir}")
    print(f"结果输出目录: {args.out_dir}")


if __name__ == "__main__":
    main()
