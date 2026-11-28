#!/usr/bin/env bash
# 群体结构补充：ADMIXTURE K=6、7（复用 K=2..5 已生成的 LD pruning 结果）
# 输入: 01structure/admixture/pruned.bed / pruned.bim / pruned.fam
# 输出: 同目录 admixture_K6/7.Q / .P / .log，并重建 cv.txt（供 R 绘图读取）
# 依赖: admixture 1.4.0（独立二进制；不用 bioconda 1.3.0）
# 运行: cd PopGen/scripts/01structure && bash admixture_k67.sh
# 断点: RESUME=1 bash admixture_k67.sh （已有 Q 且日志含 CV error 则跳过）
# 说明: pruned.bim 的染色体号已在 admixture.sh 中重编码为整数，这里直接复用，不再重做 QC/LD。
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
ADMIXTURE="/home/July/packages/admixture_linux-1.4.0/admixture"
WORK="${PG}/01structure/admixture"
LOG_DIR="${PG}/logs"
mkdir -p "${LOG_DIR}"
RESUME="${RESUME:-0}"
LOG_FILE="${LOG_DIR}/admixture_k67_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "${LOG_FILE}") 2>&1

echo "日志文件: ${LOG_FILE}"
echo "开始: $(date)"

[[ -x "${ADMIXTURE}" ]] || {
    echo "[ERROR] 找不到可执行的 ADMIXTURE 1.4.0: ${ADMIXTURE}" >&2
    exit 1
}
for f in pruned.bed pruned.bim pruned.fam; do
    [[ -s "${WORK}/${f}" ]] || {
        echo "[ERROR] 缺少中间文件: ${WORK}/${f}" >&2
        echo "  请先运行 admixture.sh 完成 QC/LD pruning" >&2
        exit 1
    }
done
echo "ADMIXTURE: $("${ADMIXTURE}" --version | head -1)"
echo "复用: ${WORK}/pruned.bed （${WORK}/pruned.bim 已重编码为整数染色体号）"

cd "${WORK}"

for K in 6 7; do
    Q="${WORK}/admixture_K${K}.Q"
    LOG="${WORK}/admixture_K${K}.log"
    if [[ "${RESUME}" == "1" && -s "${Q}" && -s "${LOG}" ]] && grep -q "CV error" "${LOG}"; then
        echo "--- K=${K} 已完成 (${Q})，跳过 ---"
        continue
    fi
    echo "--- K=${K} ---"
    "${ADMIXTURE}" pruned.bed "${K}" --cv -j6 -B10 > "${LOG}"
    mv "${WORK}/pruned.${K}.Q" "${Q}"
    mv "${WORK}/pruned.${K}.P" "${WORK}/admixture_K${K}.P" 2>/dev/null || true
    grep "CV error" "${LOG}" || true
done

# 重建 cv.txt：扫描全部 admixture_K*.log，保留文件名前缀，按 K 数值排序
grep "CV error" admixture_K*.log > "${WORK}/cv.txt.tmp"
sort -V "${WORK}/cv.txt.tmp" > "${WORK}/cv.txt"
rm -f "${WORK}/cv.txt.tmp"
echo ">>> cv.txt 已更新："
cat "${WORK}/cv.txt"
echo "完成: $(date)"
