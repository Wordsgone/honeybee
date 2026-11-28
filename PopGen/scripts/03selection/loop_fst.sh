#!/usr/bin/env bash
# 由 gen_loop_fst.py 自动生成：群体两两 FST（vcftools --weir-fst-pop）
# 群体 (5): car cau lig scu sin
# 组合数: 10
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

echo ">>> Fst: car vs cau"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/car.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/cau.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_car_cau

echo ">>> Fst: car vs lig"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/car.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/lig.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_car_lig

echo ">>> Fst: car vs scu"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/car.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/scu.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_car_scu

echo ">>> Fst: car vs sin"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/car.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/sin.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_car_sin

echo ">>> Fst: cau vs lig"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/cau.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/lig.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_cau_lig

echo ">>> Fst: cau vs scu"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/cau.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/scu.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_cau_scu

echo ">>> Fst: cau vs sin"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/cau.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/sin.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_cau_sin

echo ">>> Fst: lig vs scu"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/lig.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/scu.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_lig_scu

echo ">>> Fst: lig vs sin"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/lig.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/sin.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_lig_sin

echo ">>> Fst: scu vs sin"
vcftools --gzvcf /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/scu.txt \
  --weir-fst-pop /home/July/honeybee/PopGen/03selection/fst/work/sin.txt \
  --fst-window-size 100000 --fst-window-step 50000 \
  --out /home/July/honeybee/PopGen/03selection/fst/fst_scu_sin

echo "完成: $(date)"
