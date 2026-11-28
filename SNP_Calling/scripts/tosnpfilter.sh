#!/usr/bin/env bash
# SNP 硬过滤命令生成器
# 从 config/variant_filter.txt 读取过滤阈值，生成 snpfilter.sh
# 输入: 03variant/01genotype/all.raw.vcf.gz                 (联合分型 VCF)
# 输出: 03variant/02filter/all.snp.filter.vcf.gz            (带 FILTER 标签)
#       03variant/02filter/all.snp.filtered.vcf.gz          (仅 PASS)
#       03variant/02filter/all.snp.filtered.norm.vcf.gz     (多等位拆分 + 仅 SNP)
# 日志: 运行 `nohup bash snpfilter.sh &` 后自动写入 logs/snpfilter_<时间戳>.log
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
FILTER_CFG="${PROJECT_ROOT}/config/variant_filter.txt"
RAW="${PROJECT_ROOT}/03variant/01genotype/all.raw.vcf.gz"
REF="${PROJECT_ROOT}/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna"
OUT_DIR="${PROJECT_ROOT}/03variant/02filter"
LOG_DIR="${PROJECT_ROOT}/logs"
OUT="${SCRIPT_DIR}/snpfilter.sh"

[[ -f "${FILTER_CFG}" ]] || { echo "[ERROR] 过滤配置不存在: ${FILTER_CFG}" >&2; exit 1; }
[[ -f "${RAW}" ]] || { echo "[WARN] 输入 VCF 不存在: ${RAW}" >&2; }
[[ -f "${REF}" ]] || { echo "[WARN] 参考基因组不存在: ${REF}" >&2; }

mkdir -p "${OUT_DIR}" "${LOG_DIR}"

# 统计过滤规则数
n=0
while IFS=$'\t' read -r name expr; do
    [[ -z "${name}" || "${name}" == \#* ]] && continue
    n=$((n + 1))
done < "${FILTER_CFG}"
(( n > 0 )) || { echo "[ERROR] 未从配置读到过滤规则" >&2; exit 1; }

{
    echo '#!/usr/bin/env bash'
    echo '# 自动生成，请勿手工编辑；如需调整阈值请改 config/variant_filter.txt 后重新生成'
    echo '# GATK 4.7 需要 Java 17（conda tools 环境）'
    echo 'export PATH="/home/July/miniconda3/envs/tools/bin:/home/July/packages/gatk-4.7.0.0:$PATH"'
    echo 'set -euo pipefail'
    echo
    echo '# 日志：脚本内部重定向，配合 `nohup bash snpfilter.sh &` 使用，全部输出写入 logs/'
    printf 'LOG_DIR="%s"\n' "${LOG_DIR}"
    echo 'mkdir -p "${LOG_DIR}"'
    echo 'LOG_FILE="${LOG_DIR}/snpfilter_$(date +%Y%m%d_%H%M%S).log"'
    echo 'exec > >(tee -a "${LOG_FILE}") 2>&1'
    echo 'echo "日志文件: ${LOG_FILE}"'
    echo
    echo 'echo "开始: $(date)"'
    echo
    echo '# 1) VariantFiltration: 按阈值给每个位点打 FILTER 标签'
    printf 'gatk VariantFiltration \\\n'
    printf '    -V "%s" \\\n' "${RAW}"
    # --filter-expression 与 --filter-name 成对（GATK 惯例：表达式在前）
    while IFS=$'\t' read -r name expr; do
        [[ -z "${name}" || "${name}" == \#* ]] && continue
        printf '    --filter-expression "%s" \\\n' "${expr}"
        printf '    --filter-name "%s" \\\n' "${name}"
    done < "${FILTER_CFG}"
    printf '    -O "%s/all.snp.filter.vcf.gz"\n' "${OUT_DIR}"
    echo
    echo '# 2) SelectVariants: 提取 PASS 位点（排除所有被标记的）'
    printf 'gatk SelectVariants \\\n'
    printf '    -V "%s/all.snp.filter.vcf.gz" \\\n' "${OUT_DIR}"
    printf '    --exclude-filtered \\\n'
    printf '    -O "%s/all.snp.filtered.vcf.gz"\n' "${OUT_DIR}"
    echo
    echo '# 3) bcftools: 拆分多等位为双等位，最终只保留 SNP，并建 .tbi 索引'
    printf 'echo "拆分多等位并提取 SNP: $(date)"\n'
    printf 'bcftools norm -f "%s" -m -any -O u "%s/all.snp.filtered.vcf.gz" \\\n' "${REF}" "${OUT_DIR}"
    printf '    | bcftools view -v snps -O z > "%s/all.snp.filtered.norm.vcf.gz"\n' "${OUT_DIR}"
    printf 'bcftools index -t "%s/all.snp.filtered.norm.vcf.gz"\n' "${OUT_DIR}"
    echo
    echo 'echo "完成: $(date)"'
} > "${OUT}"

chmod +x "${OUT}"
echo "generated: ${OUT}"
echo "filter rules: ${n}"
echo "运行: nohup bash ${OUT} &   (日志见 ${LOG_DIR}/snpfilter_*.log)"
