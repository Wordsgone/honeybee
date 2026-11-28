#!/usr/bin/env bash
# 群体结构预处理：VCF SNP 抽稀（系统树专用，可单独运行 / 断点重跑）
# 从全量 SNP VCF 按物理距离每 WINDOW bp 保留 1 个位点，把建树内存降到可控范围。
# 输入: all.renamed.snp.filtered.norm.vcf.gz (25 样本, 531 万 SNP)
# 输出: PopGen/01structure/tree/aln_snps.vcf
# 依赖: python3
# 运行: cd PopGen/scripts/01structure && bash thin_snps.sh
#       WINDOW=5000 bash thin_snps.sh   # 窗口越小位点越多
#       FORCE=1 bash thin_snps.sh       # 强制重跑（忽略已有输出）
# 由 tree.sh 调用：输出已存在时自动跳过，方便分步重跑。
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
OUT="${PG}/01structure"
WORK="${OUT}/tree"
LOG_DIR="${PG}/logs"
WINDOW="${WINDOW:-10000}"
FORCE="${FORCE:-0}"
DST="${WORK}/aln_snps.vcf"
mkdir -p "${WORK}" "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/thin_snps_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "${LOG_FILE}") 2>&1
echo "日志文件: ${LOG_FILE}"
echo "开始: $(date)"

command -v python3 >/dev/null 2>&1 || {
    echo "[ERROR] 缺少 python3" >&2
    exit 1
}
[[ -s "${VCF}" ]] || {
    echo "[ERROR] 输入 VCF 不存在或为空: ${VCF}" >&2
    exit 1
}

if [[ "${FORCE}" != "1" && -s "${DST}" ]]; then
    echo ">>> 跳过抽稀: ${DST} 已存在（FORCE=1 可强制重跑）"
    exit 0
fi

echo ">>> 抽稀 SNP: 每 ${WINDOW} bp 保留 1 个 -> ${DST}"
TMP="${DST}.tmp.$$"
python3 - "${VCF}" "${TMP}" "${WINDOW}" <<'PY'
import gzip, sys
vcf, out, win = sys.argv[1], sys.argv[2], int(sys.argv[3])
last = {}
n_in = n_out = 0
with gzip.open(vcf, "rt") as fh, open(out, "w") as fo:
    for line in fh:
        if line.startswith("#"):
            fo.write(line)
            continue
        n_in += 1
        c = line.split("\t", 3)
        chrom, pos = c[0], int(c[1])
        if pos - last.get(chrom, 0) < win:
            continue
        last[chrom] = pos
        fo.write(line)
        n_out += 1
print(f"VCF 位点数: {n_in}  ->  抽稀保留: {n_out}  (窗口 {win} bp)")
PY
mv "${TMP}" "${DST}"
echo "完成: $(date)"
