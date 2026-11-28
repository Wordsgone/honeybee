#!/usr/bin/env bash
# 从 all.raw.vcf.gz 提取 GATK 过滤指标的分布，用于重新设定阈值
# 产出:
#   config/variant_metrics.tsv           逐位点明细 (785 万行)
#   config/variant_metrics_summary.tsv   分位数汇总 (定阈值参考)
# 用法:
#   bash extract_metrics.sh
#   nohup bash extract_metrics.sh > logs/extract_metrics.log 2>&1 &
set -euo pipefail

export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

ROOT="/home/July/honeybee/SNP_Calling"
VCF="${ROOT}/03variant/01genotype/all.raw.vcf.gz"
CFG="${ROOT}/config"
DETAIL="${CFG}/variant_metrics.tsv"
SUMMARY="${CFG}/variant_metrics_summary.tsv"

[[ -f "${VCF}" ]] || { echo "[ERROR] 输入 VCF 不存在: ${VCF}" >&2; exit 1; }
command -v bcftools >/dev/null 2>&1 || { echo "[ERROR] bcftools 不可用，请检查 tools 环境" >&2; exit 1; }
mkdir -p "${CFG}"

echo "[1/2] 导出逐位点明细 -> ${DETAIL}"
TMP_DETAIL="${DETAIL}.tmp"
{
    printf 'CHROM\tPOS\tQUAL\tQD\tSOR\tFS\tMQ\tMQRankSum\tReadPosRankSum\tDP\n'
    bcftools query \
        -f '%CHROM\t%POS\t%QUAL\t%INFO/QD\t%INFO/SOR\t%INFO/FS\t%INFO/MQ\t%INFO/MQRankSum\t%INFO/ReadPosRankSum\t%INFO/DP\n' \
        "${VCF}"
} > "${TMP_DETAIL}"
mv "${TMP_DETAIL}" "${DETAIL}"
echo "    完成，数据行数: $(( $(wc -l < "${DETAIL}") - 1 ))"

echo "[2/2] 计算分位数汇总 -> ${SUMMARY}"
TMP_SUMMARY="${SUMMARY}.tmp"
python3 - "${DETAIL}" "${TMP_SUMMARY}" <<'PY'
import sys
from array import array

detail, summary = sys.argv[1], sys.argv[2]
metrics = ["QUAL", "QD", "SOR", "FS", "MQ", "MQRankSum", "ReadPosRankSum", "DP"]
cols = {m: array("d") for m in metrics}
missing = {m: 0 for m in metrics}

with open(detail) as f:
    next(f)  # 跳过表头
    for line in f:
        v = line.rstrip("\n").split("\t")
        for m, i in zip(metrics, range(2, 10)):
            x = v[i]
            if x == "." or x == "":
                missing[m] += 1
            else:
                try:
                    cols[m].append(float(x))
                except ValueError:
                    missing[m] += 1


def percentile(sorted_vals, frac):
    """线性插值分位数，与 numpy.percentile 默认 method='linear' 一致。"""
    n = len(sorted_vals)
    if n == 0:
        return "NA"
    pos = frac * (n - 1)
    lo = int(pos)
    hi = min(lo + 1, n - 1)
    r = pos - lo
    return sorted_vals[lo] * (1 - r) + sorted_vals[hi] * r


qs = [("min", 0.0), ("Q1", 0.01), ("Q5", 0.05), ("Q10", 0.10),
      ("Q25", 0.25), ("Q50", 0.50), ("Q75", 0.75), ("Q90", 0.90),
      ("Q95", 0.95), ("Q99", 0.99), ("max", 1.0)]

with open(summary, "w") as f:
    f.write("metric\tN\tnonNumeric\t" + "\t".join(k for k, _ in qs) + "\tmean\n")
    for m in metrics:
        a = cols[m]
        if not a:
            f.write(f"{m}\t0\t{missing[m]}\t" + "\tNA" * len(qs) + "\tNA\n")
            continue
        sa = sorted(a)  # 每个指标只排序一次，11 个分位点在有序数组上插值
        vals = "\t".join(f"{percentile(sa, fr):.4g}" for _, fr in qs)
        f.write(f"{m}\t{len(a)}\t{missing[m]}\t{vals}\t{sum(a) / len(a):.4g}\n")
PY
mv "${TMP_SUMMARY}" "${SUMMARY}"
echo "    完成"
echo "=== 汇总表 ==="
cat "${SUMMARY}"
