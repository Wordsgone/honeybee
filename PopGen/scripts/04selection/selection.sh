#!/usr/bin/env bash
# 选择信号：汇总三条证据线
#   1) Fst outlier（从 03selection/fst 的窗口 Fst 取极端尾部）
#   2) π 比值（群体间核苷酸多样性比，低多样性侧受选择）
#   3) XP-EHH（selscan，跨群体扩展单倍型纯合度）—— 可选
# 输入: 03selection/fst 窗口 Fst + 02diversity 窗口 π + renamed SNP VCF
# 输出: PopGen/04selection/
# 依赖: python3, awk (基础); selscan 仅 XP-EHH 步骤需要 — 见 README
# 运行: cd PopGen/scripts/04selection && nohup bash selection.sh &
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
POPMAP="${PG}/config/popmap.tsv"
DIFF="${PG}/03selection/fst"
DIV="${PG}/02diversity"
OUT="${PG}/04selection"
WORK="${OUT}/work"
LOG_DIR="${PG}/logs"
mkdir -p "${OUT}" "${WORK}" "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/selection_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "${LOG_FILE}") 2>&1
echo "日志文件: ${LOG_FILE}"
echo "开始: $(date)"

# ---------- 1) Fst outlier ----------
echo ">>> [1/3] Fst outlier: 取每组窗口 Fst 的 top 1%"
python3 - "${DIFF}" "${OUT}" <<'PY'
import sys, glob, os, statistics
diff, out = sys.argv[1], sys.argv[2]
rows = []
for f in sorted(glob.glob(diff + "/fst_*.windowed.weir.fst")):
    pair = os.path.basename(f).replace("fst_", "").replace(".windowed.weir.fst", "")
    data = []
    for line in open(f):
        if line.startswith("CHROM"):
            continue
        v = line.split()
        if len(v) >= 6:
            try:
                data.append((v[0], int(v[1]), float(v[5])))
            except ValueError:
                pass
    if not data:
        continue
    vals = [d[2] for d in data]
    mean = statistics.mean(vals)
    sd = statistics.pstdev(vals)
    thr = mean + 3 * sd
    n_out = 0
    with open(f"{out}/outlier_{pair}.tsv", "w") as fo:
        fo.write("CHROM\tPOS\tFST\tZSCORE\n")
        for chrom, pos, fst in data:
            if fst > thr:
                fo.write(f"{chrom}\t{pos}\t{fst:.5f}\t{(fst - mean) / sd:.3f}\n")
                n_out += 1
    rows.append((pair, len(data), mean, sd, thr, n_out))
with open(f"{out}/fst_outlier_summary.tsv", "w") as f:
    f.write("pair\tn_windows\tmean\tsd\tthreshold_mean_plus_3sd\tn_outliers\n")
    for r in rows:
        f.write(f"{r[0]}\t{r[1]}\t{r[2]:.5f}\t{r[3]:.5f}\t{r[4]:.5f}\t{r[5]}\n")
print("Fst outlier 汇总:")
print(open(f"{out}/fst_outlier_summary.tsv").read())
PY

# ---------- 2) π 比值 ----------
echo ">>> [2/3] π 比值: 各亚种窗口 π 的两两比"
python3 - "${DIV}" "${OUT}" <<'PY'
import sys, glob, os
div, out = sys.argv[1], sys.argv[2]
pis = {}
for f in sorted(glob.glob(div + "/*.window.pi")):
    name = os.path.basename(f).replace(".window.pi", "")
    if name == "all":
        continue
    d = {}
    for line in open(f):
        if line.startswith("CHROM"):
            continue
        v = line.split()
        if len(v) >= 3:
            try:
                d[(v[0], int(v[1]))] = float(v[2])
            except ValueError:
                pass
    if d:
        pis[name] = d
names = sorted(pis)
with open(f"{out}/pi_ratio.tsv", "w") as f:
    f.write("population_A\tpopulation_B\twindow\tpi_A\tpi_B\tlog2_ratio\n")
    for i, a in enumerate(names):
        for b in names[i + 1:]:
            common = set(pis[a]) & set(pis[b])
            for chrom, pos in sorted(common):
                pa, pb = pis[a][(chrom, pos)], pis[b][(chrom, pos)]
                if pa > 0 and pb > 0:
                    import math
                    f.write(f"{a}\t{b}\t{chrom}:{pos}\t{pa:.6g}\t{pb:.6g}\t{math.log2(pa / pb):.4f}\n")
print("π 比值写出:", f"{out}/pi_ratio.tsv", "群体:", names)
PY

# ---------- 3) XP-EHH (可选，需 selscan + 分型 VCF + 遗传图谱) ----------
echo ">>> [3/3] XP-EHH (可选)"
if command -v selscan >/dev/null 2>&1; then
    echo "selscan 可用，但 XP-EHH 需要分型 VCF 与遗传图谱，请在 README 指引下手动运行。"
    echo "本脚本不自动生成，避免参数不当导致错误结果。"
else
    echo "[SKIP] selscan 未安装。如需 XP-EHH: conda install -c bioconda -n tools selscan"
fi

echo "完成: $(date)"
