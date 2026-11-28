#!/usr/bin/env bash
# 自动生成，请勿手工编辑；如需调整请修改 torawvcf.sh 后重新生成
# GATK 4.7 需要 Java 17（conda tools 环境）
export PATH="/home/July/miniconda3/envs/tools/bin:/home/July/packages/gatk-4.7.0.0:$PATH"
set -euo pipefail

echo "===== 步骤1/2 CombineGVCFs 开始: $(date) ====="

gatk CombineGVCFs \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_01.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_02.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_03.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_04.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_05.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_01.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_02.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_03.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_04.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_05.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_01.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_02.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_03.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_04.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_05.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_06.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_01.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_02.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_03.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_04.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_05.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/sin/sin_01.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/sin/sin_02.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/sin/sin_03.g.vcf.gz" \
    -V "/home/July/honeybee/SNP_Calling/03variant/00gvcf/sin/sin_04.g.vcf.gz" \
    -O "/home/July/honeybee/SNP_Calling/03variant/01genotype/combined.g.vcf.gz"

echo "===== 步骤2/2 GenotypeGVCFs 开始: $(date) ====="

gatk GenotypeGVCFs \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -V "/home/July/honeybee/SNP_Calling/03variant/01genotype/combined.g.vcf.gz" \
    -O "/home/July/honeybee/SNP_Calling/03variant/01genotype/all.raw.vcf.gz"

echo "全部完成: $(date)"
