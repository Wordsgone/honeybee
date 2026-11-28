#!/usr/bin/env bash
# 群体分化：10 组两两 Fst + 窗口化 Fst（找 outlier）
# 输入: all.renamed.snp.filtered.norm.vcf.gz + config/popmap.tsv
# 输出: PopGen/03selection/fst/
#   fst_<p1>_<p2>.weir.fst             全基因组 Fst
#   fst_<p1>_<p2>.windowed.weir.fst    100kb 窗口 Fst
# 依赖: vcftools — 见 PopGen/README.md
# 运行: cd PopGen/scripts/03selection && nohup bash fst.sh &
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
POPMAP="${PG}/config/popmap.tsv"
OUT="${PG}/03selection/fst"
WORK="${OUT}/work"
LOG_DIR="${PG}/logs"
mkdir -p "${OUT}" "${WORK}" "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/fst_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "${LOG_FILE}") 2>&1
echo "日志文件: ${LOG_FILE}"
echo "开始: $(date)"

require() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "[ERROR] 缺少工具: $1" >&2
        echo "  安装: conda install -c bioconda -n tools $1" >&2
        exit 1
    }
}
require vcftools

# 拆 popmap
python3 - "${POPMAP}" "${WORK}" <<'PY'
import sys, os
popmap, work = sys.argv[1], sys.argv[2]
groups = {}
for line in open(popmap):
    if line.startswith("#") or not line.strip():
        continue
    s, p = line.rstrip("\n").split("\t")
    groups.setdefault(p, []).append(s)
for p, ss in groups.items():
    with open(os.path.join(work, f"{p}.txt"), "w") as f:
        f.write("\n".join(ss) + "\n")
print("分组:", {p: len(v) for p, v in sorted(groups.items())})
PY

# 5 个亚种两两组合 = 10 组
PAIRS="car-cau car-lig car-scu car-sin cau-lig cau-scu cau-sin lig-scu lig-sin scu-sin"
for PAIR in ${PAIRS}; do
    P1="${PAIR%-*}"
    P2="${PAIR#*-}"
    echo ">>> Fst: ${P1} vs ${P2}"
    vcftools --gzvcf "${VCF}" \
        --weir-fst-pop "${WORK}/${P1}.txt" \
        --weir-fst-pop "${WORK}/${P2}.txt" \
        --fst-window-size 100000 --fst-window-step 50000 \
        --out "${OUT}/fst_${P1}_${P2}"
done

echo ">>> 汇总全基因组 Fst"
python3 - "${OUT}" <<'PY'
import sys, glob, os
out = sys.argv[1]
rows = []
for f in sorted(glob.glob(out + "/fst_*.weir.fst")):
    vals = [float(l.split()[2]) for l in open(f) if not l.startswith("CHROM") and len(l.split()) >= 3]
    if vals:
        rows.append((os.path.basename(f).replace("fst_", "").replace(".weir.fst", ""),
                     len(vals), sum(vals) / len(vals)))
with open(out + "/fst_summary.tsv", "w") as f:
    f.write("pair\tn_sites\tmean_fst\n")
    for pair, n, mean in rows:
        f.write(f"{pair}\t{n}\t{mean:.5f}\n")
print(open(out + "/fst_summary.tsv").read())
PY

echo "完成: $(date)"
