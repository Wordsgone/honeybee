#!/usr/bin/env bash
# 连锁不平衡：r² 随物理距离衰减曲线（全群体 + 按亚种）
# 输入: all.renamed.snp.filtered.norm.vcf.gz + config/popmap.tsv
# 输出: PopGen/05ld/
#   ld_all.ld / 各亚种 ld_<pop>.ld   含 r² 与距离
# 依赖: vcftools — 见 PopGen/README.md
# 运行: cd PopGen/scripts/05ld && nohup bash ld.sh &
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
POPMAP="${PG}/config/popmap.tsv"
OUT="${PG}/05ld"
WORK="${OUT}/work"
LOG_DIR="${PG}/logs"
mkdir -p "${OUT}" "${WORK}" "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/ld_$(date +%Y%m%d_%H%M%S).log"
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
PY

# --hap-r2: 单倍型 r²; --dist 按物理距离分箱; --max-dist 100kb
echo ">>> 全群体 LD 衰减 (0-100kb)"
vcftools --gzvcf "${VCF}" --hap-r2 \
    --dist 1 --max-dist 100000 \
    --out "${OUT}/ld_all"

for P in car cau lig scu sin; do
    echo ">>> ${P} LD 衰减"
    vcftools --gzvcf "${VCF}" --keep "${WORK}/${P}.txt" --hap-r2 \
        --dist 1 --max-dist 100000 \
        --out "${OUT}/ld_${P}"
done

echo ">>> 汇总各群体 r² 衰减"
python3 - "${OUT}" <<'PY'
import sys, glob, os, statistics
out = sys.argv[1]
with open(f"{out}/ld_decay_summary.tsv", "w") as fo:
    fo.write("population\tdistance_bin\tn_pairs\tmean_r2\n")
    for f in sorted(glob.glob(out + "/ld_*.ld")):
        pop = os.path.basename(f).replace("ld_", "").replace(".ld", "")
        bins = {}
        for line in open(f):
            if line.startswith("DIST"):
                continue
            v = line.split()
            if len(v) >= 3:
                try:
                    d, r2 = float(v[0]), float(v[2])
                    bins.setdefault(int(d), []).append(r2)
                except ValueError:
                    pass
        for d in sorted(bins)[:20]:
            vals = bins[d]
            fo.write(f"{pop}\t{d}\t{len(vals)}\t{statistics.mean(vals):.5f}\n")
print("LD 汇总写出:", f"{out}/ld_decay_summary.tsv")
PY

echo "完成: $(date)"
