# Honeybee population genomics

蜜蜂全基因组重测序数据分析流程：从原始下机数据到群体遗传学结论。

本项目对应论文：Zhao et al. *A Genomic Method for Combating Wildlife Trafficking: SNP-Based Traceability of Four Endangered Species in China.* Animals 2026, 16, 1052.（一作，SCI 2 区）

> 本仓库只包含**代码、配置、文档和小的汇总结果文件**。
> 原始数据、参考基因组、VCF/BAM 等大体积文件（约 206 GB）不入库，
> 通过 `.gitignore` 排除；运行时的目录结构见各子目录 README。

## 项目结构

```
honeybee/
├── SNP_Calling/           # 从 raw reads 到过滤后的 SNP VCF
│   ├── scripts/           #   各步骤的 shell 脚本
│   ├── snakemake/         #   等价的 Snakemake 工作流（9 条规则，可复现、可断点续跑）
│   ├── config/            #   样本改名表、过滤阈值
│   └── README
└── PopGen/                # 群体遗传学分析
    ├── config/            #   样本分组表
    ├── scripts/           #   按分析方向分类：01structure / 02diversity / 03selection
    ├── 01structure/       #   PCA、ADMIXTURE、系统发育树
    ├── 02diversity/       #   核苷酸多样性 π、Tajima's D
    ├── 03selection/       #   群体分化 Fst
    └── PopGen_README.md
```

## 分析流程

```
                    SNP_Calling/
00rawdata → fastp → bwa/samtools → MarkDuplicates → HaplotypeCaller(gVCF)
          → CombineGVCFs → GenotypeGVCFs → VariantFiltration → bcftools norm
                              │
                              ▼  all.snp.filtered.norm.vcf.gz
                        PopGen/
          ┌───────────────┼────────────────┐
        PCA / ADMIXTURE   π / Tajima's D    两两 Fst
          └───────────────┼────────────────┘
                    R 可视化（figures/）
```

## 复现

1. SNP calling：`cd SNP_Calling/snakemake && snakemake -s Snakefile --cores 8 -n`（详见该目录 README）
2. 群体遗传：`cd PopGen/scripts && bash structure.sh`（详见 `PopGen/PopGen_README.md`）

## 技术栈

Python / R / Shell / Snakemake / GATK / bcftools / plink2 / ADMIXTURE / IQ-TREE / vcftools
