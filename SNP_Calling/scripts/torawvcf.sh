#!/usr/bin/env bash
# 原始 VCF（联合分型）命令生成器
# 从 config/sample_map.tsv 收集全部 gVCF，生成两步命令到 rawvcf.sh：
#   1) CombineGVCFs   合并 25 个 gVCF -> combined.g.vcf.gz（GATK4.7 的 GenotypeGVCFs
#      的 -V 只接受单个 VCF，必须先用 CombineGVCFs/GenomicsDBImport 合并）
#   2) GenotypeGVCFs  联合分型 -> all.raw.vcf.gz
# 输入: 03variant/00gvcf/<亚种>/<new_id>.g.vcf.gz   (25 个样本)
# 输出: 03variant/01genotype/all.raw.vcf.gz         (未过滤原始 VCF)
# 注: GATK 输出的样本名来自 gVCF 内部（仍为 SRR），友好 ID 对照见
#     config/rename_map.txt；如需在 VCF 中显示友好名见 README 的可选步骤。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MAP="${PROJECT_ROOT}/config/sample_map.tsv"
REF="${PROJECT_ROOT}/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna"
OUT_DIR="${PROJECT_ROOT}/03variant/01genotype"
OUT="${SCRIPT_DIR}/rawvcf.sh"

[[ -f "${MAP}" ]] || { echo "[ERROR] 对照表不存在: ${MAP}" >&2; exit 1; }
[[ -f "${REF}" ]] || { echo "[ERROR] 参考基因组不存在: ${REF}" >&2; exit 1; }

mkdir -p "${OUT_DIR}"

# 统计样本数，并确认每个 gVCF 存在
n=0
while IFS=$'\t' read -r new_id srr sub gvcf_rel bam_rel; do
    [[ -z "${new_id}" || "${new_id}" == \#* ]] && continue
    gvcf="${PROJECT_ROOT}/${gvcf_rel}"
    [[ -f "${gvcf}" ]] || { echo "[ERROR] gVCF 不存在: ${gvcf}" >&2; exit 1; }
    [[ -f "${gvcf}.tbi" ]] || { echo "[WARN] 缺少索引: ${gvcf}.tbi" >&2; }
    n=$((n + 1))
done < "${MAP}"
(( n > 0 )) || { echo "[ERROR] 未从对照表读到样本" >&2; exit 1; }

{
    echo '#!/usr/bin/env bash'
    echo '# 自动生成，请勿手工编辑；如需调整请修改 torawvcf.sh 后重新生成'
    echo '# GATK 4.7 需要 Java 17（conda tools 环境）'
    echo 'export PATH="/home/July/miniconda3/envs/tools/bin:/home/July/packages/gatk-4.7.0.0:$PATH"'
    echo 'set -euo pipefail'
    echo
    echo 'echo "===== 步骤1/2 CombineGVCFs 开始: $(date) ====="'
    echo
    printf 'gatk CombineGVCFs \\\n'
    printf '    -R "%s" \\\n' "${REF}"
    while IFS=$'\t' read -r new_id srr sub gvcf_rel bam_rel; do
        [[ -z "${new_id}" || "${new_id}" == \#* ]] && continue
        printf '    -V "%s" \\\n' "${PROJECT_ROOT}/${gvcf_rel}"
    done < "${MAP}"
    printf '    -O "%s/combined.g.vcf.gz"\n' "${OUT_DIR}"
    echo
    echo 'echo "===== 步骤2/2 GenotypeGVCFs 开始: $(date) ====="'
    echo
    printf 'gatk GenotypeGVCFs \\\n'
    printf '    -R "%s" \\\n' "${REF}"
    printf '    -V "%s/combined.g.vcf.gz" \\\n' "${OUT_DIR}"
    printf '    -O "%s/all.raw.vcf.gz"\n' "${OUT_DIR}"
    echo
    echo 'echo "全部完成: $(date)"'
} > "${OUT}"

chmod +x "${OUT}"
echo "generated: ${OUT}"
echo "samples: ${n}"
echo "输出: ${OUT_DIR}/combined.g.vcf.gz (中间) 与 all.raw.vcf.gz (结果)"
echo "运行: bash ${OUT}"
