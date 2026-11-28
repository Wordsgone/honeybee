#!/usr/bin/env bash
# 变异检测 GVCF 命令生成器
# 从 config/sample_map.tsv 读取 样本<->亚种 对照，为每个样本生成
# GATK HaplotypeCaller GVCF 命令，汇总为可执行脚本 gvcf.sh
# 样本统一使用友好 ID（<亚种>_NN），输出到 03variant/00gvcf/<亚种>/
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MAP="${PROJECT_ROOT}/config/sample_map.tsv"
OUT_DIR="${PROJECT_ROOT}/03variant/00gvcf"
REF="${PROJECT_ROOT}/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna"
OUT="${SCRIPT_DIR}/gvcf.sh"
THREADS=4

# ---------- 前置检查 ----------
[[ -f "${MAP}" ]] || { echo "[ERROR] 对照表不存在: ${MAP}" >&2; exit 1; }
[[ -f "${REF}" ]] || { echo "[ERROR] 参考基因组不存在: ${REF}" >&2; exit 1; }
[[ -f "${REF%.fna}.dict" ]] || { echo "[ERROR] 参考字典不存在: ${REF%.fna}.dict，请先运行 CreateSequenceDictionary" >&2; exit 1; }

# ---------- 生成脚本头 ----------
{
    echo '#!/usr/bin/env bash'
    echo '# 自动生成，请勿手工编辑；如需调整请修改 togvcf.sh 后重新生成'
    echo '# GATK 4.7 需要 Java 17（conda tools 环境）'
    echo 'export PATH="/home/July/miniconda3/envs/tools/bin:/home/July/packages/gatk-4.7.0.0:$PATH"'
    echo 'set -euo pipefail'
    echo
    echo 'echo "开始: $(date)"'
    echo
} > "${OUT}"

# ---------- 生成命令（读取对照表，跳过注释行） ----------
count=0
while IFS=$'\t' read -r new_id srr sub gvcf_rel bam_rel; do
    [[ -z "${new_id}" || "${new_id}" == \#* ]] && continue
    sub_dir="${OUT_DIR}/${sub}"
    mkdir -p "${sub_dir}"
    gvcf="${sub_dir}/${new_id}.g.vcf.gz"
    bam="${PROJECT_ROOT}/${bam_rel}"

    {
        printf '\n# %s (%s)\n' "${new_id}" "${srr}"
        printf 'echo ">>> HaplotypeCaller: %s"\n' "${new_id}"
        printf 'gatk HaplotypeCaller \\\n'
        printf '    -R "%s" \\\n' "${REF}"
        printf '    -I "%s" \\\n' "${bam}"
        printf '    -O "%s" \\\n' "${gvcf}"
        printf '    -ERC GVCF \\\n'
        printf '    --native-pair-hmm-threads %s\n' "${THREADS}"
    } >> "${OUT}"

    count=$((count + 1))
done < "${MAP}"

# ---------- 收尾 ----------
{
    echo
    echo 'echo "完成: $(date)"'
} >> "${OUT}"

if (( count == 0 )); then
    echo "[ERROR] 未生成任何命令，请检查 ${MAP}" >&2
    exit 1
fi

chmod +x "${OUT}"
echo "generated: ${OUT}"
echo "commands: ${count}"
echo "运行: bash ${OUT}"
