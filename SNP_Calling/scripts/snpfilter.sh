#!/usr/bin/env bash
# 自动生成，请勿手工编辑；如需调整阈值请改 config/variant_filter.txt 后重新生成
# GATK 4.7 需要 Java 17（conda tools 环境）
export PATH="/home/July/miniconda3/envs/tools/bin:/home/July/packages/gatk-4.7.0.0:$PATH"
set -euo pipefail

# 日志：脚本内部重定向，配合 `nohup bash snpfilter.sh &` 使用，全部输出写入 logs/
LOG_DIR="/home/July/honeybee/SNP_Calling/logs"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/snpfilter_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "${LOG_FILE}") 2>&1
echo "日志文件: ${LOG_FILE}"

echo "开始: $(date)"

# 1) VariantFiltration: 按阈值给每个位点打 FILTER 标签
gatk VariantFiltration \
    -V "/home/July/honeybee/SNP_Calling/03variant/01genotype/all.raw.vcf.gz" \
    --filter-expression "QUAL < 30.0" \
    --filter-name "QUAL_low" \
    --filter-expression "QD < 2.0" \
    --filter-name "QD_low" \
    --filter-expression "SOR > 3.0" \
    --filter-name "SOR_high" \
    --filter-expression "FS > 60.0" \
    --filter-name "FS_high" \
    --filter-expression "MQ < 40.0" \
    --filter-name "MQ_low" \
    --filter-expression "MQRankSum < -12.5" \
    --filter-name "MQRankSum_low" \
    --filter-expression "ReadPosRankSum < -8.0" \
    --filter-name "ReadPosRankSum_low" \
    --filter-expression "DP < 20" \
    --filter-name "DP_low" \
    --filter-expression "DP > 850" \
    --filter-name "DP_high" \
    -O "/home/July/honeybee/SNP_Calling/03variant/02filter/all.snp.filter.vcf.gz"

# 2) SelectVariants: 提取 PASS 位点（排除所有被标记的）
gatk SelectVariants \
    -V "/home/July/honeybee/SNP_Calling/03variant/02filter/all.snp.filter.vcf.gz" \
    --exclude-filtered \
    -O "/home/July/honeybee/SNP_Calling/03variant/02filter/all.snp.filtered.vcf.gz"

# 3) bcftools: 拆分多等位为双等位，最终只保留 SNP，并建 .tbi 索引
echo "拆分多等位并提取 SNP: $(date)"
bcftools norm -f "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" -m -any -O u "/home/July/honeybee/SNP_Calling/03variant/02filter/all.snp.filtered.vcf.gz" \
    | bcftools view -v snps -O z > "/home/July/honeybee/SNP_Calling/03variant/02filter/all.snp.filtered.norm.vcf.gz"
bcftools index -t "/home/July/honeybee/SNP_Calling/03variant/02filter/all.snp.filtered.norm.vcf.gz"

echo "完成: $(date)"
