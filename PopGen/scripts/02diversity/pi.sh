#!/usr/bin/env bash
# 遗传多样性 1/2：核苷酸多样性 π (Pi)，窗口 5000 bp
# 输入: all.renamed.snp.filtered.norm.vcf.gz + config/pop_sample/*.txt
# 输出: PopGen/02diversity/all.windowed.pi          全体
#       PopGen/02diversity/<pop>/<pop>.windowed.pi  各分群
# 依赖: vcftools
# 运行: cd PopGen/scripts/02diversity && nohup bash pi.sh &
#       WINDOW=10000 bash pi.sh   # 调整窗口（默认 5000 bp）
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
SAMPLE_DIR="${PG}/config/pop_sample"
OUT="${PG}/02diversity"
WINDOW="${WINDOW:-5000}"
LOG_DIR="${PG}/logs"
mkdir -p "${OUT}" "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/pi_$(date +%Y%m%d_%H%M%S).log"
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

# 从 config/pop_sample/*.txt 自动发现分群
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
echo "分群 ({${#POPS[@]}}): ${POPS[*]}  |  窗口: ${WINDOW} bp"

# ---------- 全体 ----------
echo ">>> [全体] Pi, window=${WINDOW}, step=${WINDOW}"
vcftools --gzvcf "${VCF}" \
    --window-pi "${WINDOW}" --window-pi-step "${WINDOW}" \
    --out "${OUT}/all"

# ---------- 各分群 ----------
for p in "${POPS[@]}"; do
    mkdir -p "${OUT}/${p}"
    n=$(grep -cve '^[[:space:]]*$' "${SAMPLE_DIR}/${p}.txt")
    echo ">>> [${p}] Pi, ${n} 个样本"
    vcftools --gzvcf "${VCF}" --keep "${SAMPLE_DIR}/${p}.txt" \
        --window-pi "${WINDOW}" --window-pi-step "${WINDOW}" \
        --out "${OUT}/${p}/${p}"
done

echo "完成: $(date)"
echo "输出:"
echo "  ${OUT}/all.windowed.pi"
for p in "${POPS[@]}"; do echo "  ${OUT}/${p}/${p}.windowed.pi"; done
