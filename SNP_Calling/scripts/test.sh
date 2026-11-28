#!/usr/bin/env bash
#
# generate_markdup.sh
# 扫描 ${SRC_DIR} 下各样本子目录，为每个 *.sorted.bam 生成
# GATK MarkDuplicates 命令，汇总为可执行脚本 ${OUT_SCRIPT}
#
set -euo pipefail
shopt -s nullglob                      # 通配无匹配时展开为空，而非字面量

# ---------- 配置 ----------
readonly SRC_DIR="/home/July/honeybee/SNP_Calling/02alignment"
readonly OUT_SCRIPT="${PWD}/markdup.sh"
readonly BAM_SUFFIX=".sorted.bam"

# ---------- 工具 ----------
log() { printf '[%s] %s\n' "$(date '+%F %T')" "$*" >&2; }

# ---------- 前置检查 ----------
command -v gatk >/dev/null 2>&1 \
    || { log "ERROR: gatk 不在 PATH 中"; exit 1; }
[[ -d "${SRC_DIR}" ]] \
    || { log "ERROR: 源目录不存在: ${SRC_DIR}"; exit 1; }

# ---------- 生成脚本头 ----------
{
    echo '#!/usr/bin/env bash'
    echo "# 自动生成于 $(date '+%F %T')"
    echo "# 源目录: ${SRC_DIR}"
    echo 'set -euo pipefail'
    echo
    echo 'echo "开始: $(date)"'
    echo
} > "${OUT_SCRIPT}"

# ---------- 生成命令 ----------
count=0
for sub_dir in "${SRC_DIR}"/*/; do
    sub_dir="${sub_dir%/}"                        # 去掉尾部 /
    sub_name="$(basename "${sub_dir}")"

    bams=("${sub_dir}"/*"${BAM_SUFFIX}")
    if (( ${#bams[@]} == 0 )); then
        log "WARN: ${sub_name} 下没有 *${BAM_SUFFIX}，跳过"
        continue
    fi

    for bam in "${bams[@]}"; do
        [[ -f "${bam}" ]] || continue             # 防御：只处理普通文件
        if [[ "${bam}" == *.markdup.bam ]]; then  # 幂等：跳过已处理结果
            continue
        fi

        sample="$(basename "${bam}" "${BAM_SUFFIX}")"
        out_bam="${sub_dir}/${sample}.sorted.markdup.bam"
        metrics="${sub_dir}/${sample}.sorted.markdup.metrics.txt"

        {
            printf '\n# %s / %s\n' "${sub_name}" "${sample}"
            printf 'echo ">>> MarkDuplicates: %s"\n' "${sample}"
            printf 'gatk MarkDuplicates \\\n'
            printf '    -I "%s" \\\n' "${bam}"
            printf '    -O "%s" \\\n' "${out_bam}"
            printf '    -M "%s" \\\n' "${metrics}"
            printf '    --CREATE_INDEX true\n'
        } >> "${OUT_SCRIPT}"

        count=$((count + 1))
    done
done

# ---------- 收尾 ----------
{
    echo
    echo 'echo "完成: $(date)"'
} >> "${OUT_SCRIPT}"

if (( count == 0 )); then
    log "WARN: 未生成任何命令，请检查 ${SRC_DIR}"
    exit 0
fi

chmod +x "${OUT_SCRIPT}"
log "OK: 生成 ${count} 条命令 -> ${OUT_SCRIPT}"
log "运行: bash ${OUT_SCRIPT}"
