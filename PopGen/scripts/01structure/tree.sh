#!/usr/bin/env bash
# 群体结构 3/3：系统树 (IQ-TREE)
# 输入: all.renamed.snp.filtered.norm.vcf.gz (25 样本, 531 万 SNP)
# 输出: PopGen/01structure/tree/  （所有产物均在此目录）
#         aln_snps.vcf                    抽稀后的 SNP（thin_snps.sh 产物）
#         aln.min4.phy / aln.min4.fasta   抽稀后的比对
#         tree.treefile / tree.iqtree / tree.ckp.gz ...  IQ-TREE 结果
# 依赖: python3, thin_snps.sh + vcf2phylip.py(同目录), iqtree2 (conda 包名 iqtree)
# 运行: cd PopGen/scripts/01structure && bash tree.sh  （由 structure.sh 调用；也可单独运行）
# 注意: 531 万 SNP 直接建树需 >43 GB 内存（本机仅 7 GB），必须先抽稀。
#       抽稀已独立为 thin_snps.sh（输出已存在时自动跳过），可单独重跑；
#       WINDOW 控制窗口（默认 10000），-st DNA 避免 IUPAC 简并码被误判为蛋白。
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
OUT="${PG}/01structure"
WORK="${OUT}/tree"
LOG_DIR="${PG}/logs"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WINDOW="${WINDOW:-1000}"
THREADS="${THREADS:-4}"
mkdir -p "${WORK}" "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/tree_$(date +%Y%m%d_%H%M%S).log"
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
require python3
require iqtree2
[[ -s "${SCRIPT_DIR}/vcf2phylip.py" ]] || {
    echo "[ERROR] 缺少 ${SCRIPT_DIR}/vcf2phylip.py" >&2
    exit 1
}

# ---------- 1) 抽稀 SNP（独立脚本，已存在则跳过） ----------
echo ">>> [1/3] 抽稀 SNP (thin_snps.sh, WINDOW=${WINDOW})"
bash "${SCRIPT_DIR}/thin_snps.sh"
[[ -s "${WORK}/aln_snps.vcf" ]] || {
    echo "[ERROR] 抽稀失败，未生成 ${WORK}/aln_snps.vcf" >&2
    exit 1
}

# ---------- 2) VCF -> PHYLIP ----------
echo ">>> [2/3] VCF -> PHYLIP (vcf2phylip.py)"
python3 "${SCRIPT_DIR}/vcf2phylip.py" -i "${WORK}/aln_snps.vcf" -f \
    --output-prefix aln --output-folder "${WORK}"
PHY="${WORK}/aln.min4.phy"
[[ -s "${PHY}" ]] || {
    echo "[ERROR] 未生成 ${PHY}" >&2
    exit 1
}

# ---------- 3) IQ-TREE ----------
# -st DNA: IUPAC 简并码按 DNA 处理（否则被误判为蛋白）
# -nt 4  : 线程不宜过多，partial likelihood 按线程数放大内存
echo ">>> [3/3] IQ-TREE: 模型自动选择 + 1000 bootstrap (${THREADS} 线程)"
iqtree2 -s "${PHY}" -st DNA -m MFP -B 1000 \
    --prefix "${WORK}/tree" -nt "${THREADS}"

echo "完成: $(date)"
