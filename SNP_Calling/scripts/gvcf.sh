#!/usr/bin/env bash
# 自动生成，请勿手工编辑；如需调整请修改 togvcf.sh 后重新生成
# GATK 4.7 需要 Java 17（conda tools 环境）
export PATH="/home/July/miniconda3/envs/tools/bin:/home/July/packages/gatk-4.7.0.0:$PATH"
set -euo pipefail

echo "开始: $(date)"


# car_01 (SRR17188278)
echo ">>> HaplotypeCaller: car_01"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188278.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_01.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# car_02 (SRR17188279)
echo ">>> HaplotypeCaller: car_02"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188279.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_02.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# car_03 (SRR17188280)
echo ">>> HaplotypeCaller: car_03"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188280.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_03.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# car_04 (SRR17188281)
echo ">>> HaplotypeCaller: car_04"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188281.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_04.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# car_05 (SRR17188282)
echo ">>> HaplotypeCaller: car_05"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188282.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/car/car_05.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# cau_01 (SRR17188269)
echo ">>> HaplotypeCaller: cau_01"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188269.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_01.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# cau_02 (SRR17188270)
echo ">>> HaplotypeCaller: cau_02"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188270.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_02.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# cau_03 (SRR17188271)
echo ">>> HaplotypeCaller: cau_03"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188271.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_03.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# cau_04 (SRR17188272)
echo ">>> HaplotypeCaller: cau_04"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188272.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_04.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# cau_05 (SRR17188273)
echo ">>> HaplotypeCaller: cau_05"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188273.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/cau/cau_05.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# lig_01 (SRR17188289)
echo ">>> HaplotypeCaller: lig_01"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188289.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_01.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# lig_02 (SRR17188290)
echo ">>> HaplotypeCaller: lig_02"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188290.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_02.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# lig_03 (SRR17188291)
echo ">>> HaplotypeCaller: lig_03"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188291.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_03.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# lig_04 (SRR17188292)
echo ">>> HaplotypeCaller: lig_04"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188292.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_04.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# lig_05 (SRR17188293)
echo ">>> HaplotypeCaller: lig_05"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188293.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_05.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# lig_06 (SRR17188294)
echo ">>> HaplotypeCaller: lig_06"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188294.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/lig/lig_06.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# scu_01 (SRR10055110)
echo ">>> HaplotypeCaller: scu_01"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055110.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_01.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# scu_02 (SRR10055111)
echo ">>> HaplotypeCaller: scu_02"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055111.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_02.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# scu_03 (SRR10055112)
echo ">>> HaplotypeCaller: scu_03"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055112.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_03.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# scu_04 (SRR10055113)
echo ">>> HaplotypeCaller: scu_04"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055113.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_04.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# scu_05 (SRR10055114)
echo ">>> HaplotypeCaller: scu_05"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055114.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/scu/scu_05.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# sin_01 (SRR2911292)
echo ">>> HaplotypeCaller: sin_01"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2911292.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/sin/sin_01.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# sin_02 (SRR2912414)
echo ">>> HaplotypeCaller: sin_02"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912414.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/sin/sin_02.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# sin_03 (SRR2912415)
echo ">>> HaplotypeCaller: sin_03"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912415.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/sin/sin_03.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

# sin_04 (SRR2912416)
echo ">>> HaplotypeCaller: sin_04"
gatk HaplotypeCaller \
    -R "/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna" \
    -I "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912416.sorted.markdup.bam" \
    -O "/home/July/honeybee/SNP_Calling/03variant/00gvcf/sin/sin_04.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4

echo "完成: $(date)"
