#!/usr/bin/env bash
# 群体结构 1/3：PCA (plink2)
# 输入: all.renamed.snp.filtered.norm.vcf.gz (25 样本, 友好名)
# 输出: PopGen/01structure/pca.eigenvec / pca.eigenval
# 依赖: plink2
# 运行: cd PopGen/scripts/01structure && bash pca.sh  （由 structure.sh 调用；也可单独运行）
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
OUT="${PG}/01structure"
WORK="${OUT}/pca"
LOG_DIR="${PG}/logs"
mkdir -p "${OUT}" "${WORK}" "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/pca_$(date +%Y%m%d_%H%M%S).log"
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
require plink2

# 25 个样本 < plink2 的 50 样本门槛，需 --bad-freqs 强制用样本自身估频率。
# 若有更大参考群体，可改为 --freq 生成频率文件后加 --read-freq。
echo ">>> PCA: plink2 --pca 10"
plink2 --vcf "${VCF}" --double-id --allow-extra-chr \
    --pca 10 --bad-freqs --out "${WORK}/pca"

echo "完成: $(date)"
