#!/usr/bin/env bash
# 遗传多样性 2/2：Tajima's D，窗口 5000 bp
# 输入: all.renamed.snp.filtered.norm.vcf.gz + config/pop_sample/*.txt
# 输出: PopGen/02diversity/all.Tajima.D          全体
#       PopGen/02diversity/<pop>/<pop>.Tajima.D  各分群
# 依赖: vcftools
# 运行: cd PopGen/scripts/02diversity && nohup bash tajima_d.sh &
#       WINDOW=10000 bash tajima_d.sh   # 调整窗口（默认 5000 bp）
# 注意: vcftools 的 --TajimaD 固定不重叠窗口，无 step 参数；
#       与 pi.sh 的 --window-pi-step=WINDOW 对齐，两者窗口一一对应。
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
SAMPLE_DIR="${PG}/config/pop_sample"
OUT="${PG}/02diversity"
WINDOW="${WINDOW:-5000}"
LOG_DIR="${PG}/logs"
mkdir -p "${OUT}" "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/tajima_d_$(date +%Y%m%d_%H%M%S).log"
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
[[ -s "${VCF}" ]] || { echo "[ERROR] 输入 VCF 不存在: ${VCF}" >&2; exit 1; }

POPS=()
for f in "${SAMPLE_DIR}"/*.txt; do
    [[ -f "$f" ]] || continue
    POPS+=("$(basename "$f" .txt)")
done
[[ ${#POPS[@]} -gt 0 ]] || {
    echo "[ERROR] ${SAMPLE_DIR} 下没有分群样本文件 (*.txt)" >&2
    exit 1
}
for p in "${POPS[@]}"; do
    [[ -s "${SAMPLE_DIR}/${p}.txt" ]] || {
        echo "[ERROR] 分群样本文件为空: ${SAMPLE_DIR}/${p}.txt" >&2
        exit 1
    }
done
echo "分群 (${#POPS[@]}): ${POPS[*]}  |  窗口: ${WINDOW} bp"

# ---------- 全体 ----------
echo ">>> [全体] Tajima's D, window=${WINDOW}"
vcftools --gzvcf "${VCF}" --TajimaD "${WINDOW}" --out "${OUT}/all"

# ---------- 各分群 ----------
for p in "${POPS[@]}"; do
    mkdir -p "${OUT}/${p}"
    n=$(grep -cve '^[[:space:]]*$' "${SAMPLE_DIR}/${p}.txt")
    echo ">>> [${p}] Tajima's D, ${n} 个样本"
    vcftools --gzvcf "${VCF}" --keep "${SAMPLE_DIR}/${p}.txt" \
        --TajimaD "${WINDOW}" --out "${OUT}/${p}/${p}"
done

echo "完成: $(date)"
echo "输出:"
echo "  ${OUT}/all.Tajima.D"
for p in "${POPS[@]}"; do echo "  ${OUT}/${p}/${p}.Tajima.D"; done
