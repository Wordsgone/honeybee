# Honeybee population genomics

蜜蜂（*Apis mellifera*）全基因组重测序数据分析：从原始下机数据到群体遗传学结论。

样本下载自 NCBI，编号见 `SNP_Calling/snakemake/samples.tsv`。

> 求职作品集仓库。仅包含代码、配置、文档与小体积结果；原始数据、参考基因组、VCF/BAM 等约 206 GB 文件通过 `.gitignore` 排除。

## 成果预览

| 分析 | 图件 |
|---|---|
| ADMIXTURE 祖先成分与 CV 曲线 | `figures/admixture1_Q.png`, `figures/admixture1_CV.png` |
| 3D PCA | `figures/pca.3D_PC1PC2PC3_with_drop_lines.png` |
| Fst + π 环形图 | `figures/fst_pi_circle.png` |

![ADMIXTURE Q](figures/admixture1_Q.png)

对应论文：Zhao J, Wang X, Teng Y, Garber PA, Pan H, Qi J. *A Genomic Method for Combating Wildlife Trafficking: SNP-Based Traceability of Four Endangered Species in China.* **Animals** 2026, 16, 1052. [DOI](https://doi.org/10.3390/ani16071052)（SCI 2 区，第一作者）

## 技能栈

`Python` `R` `Shell` `Snakemake` `GATK` `bcftools` `plink2` `ADMIXTURE` `IQ-TREE` `vcftools` `ggplot2`

## 项目结构

```
honeybee/
├── SNP_Calling/           # 从 raw reads 到过滤后的 SNP VCF
│   ├── scripts/           #   各步骤 shell 脚本（fastp/bwa/markdup/...）
│   ├── snakemake/         #   等价的 Snakemake 工作流（9 规则，可复现 + 断点续跑）
│   ├── config/            #   样本改名表、过滤阈值
│   └── README_variant_calling.md
├── PopGen/                # 群体遗传学分析
│   ├── config/            #   样本分组表
│   ├── scripts/           #   按方向分类：01structure / 02diversity / 03selection
│   ├── 01structure/       #   PCA、ADMIXTURE、系统发育树
│   ├── 02diversity/       #   核苷酸多样性 π、Tajima's D
│   ├── 03selection/       #   群体分化 Fst
│   └── PopGen_README.md
├── scripts/R/             # R 可视化脚本（ADMIXTURE / PCA / Fst-π）
└── figures/               # 可视化图件与汇总 CSV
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
                    scripts/R/ → figures/
```

## 复现

环境：Linux / WSL2；conda 环境 `tools`（GATK 4.7 需 Java 17）；R 4.x + tidyverse + ggplot2 + scatterplot3d + ggrepel。

```bash
# 1. SNP calling（干跑预览，正式运行去掉 -n）
cd SNP_Calling/snakemake
snakemake -s Snakefile --cores 8 -n

# 2. 群体遗传分析
cd ../../PopGen/scripts
bash structure.sh        # PCA / ADMIXTURE / 系统树

# 3. R 可视化（在 Windows 本地）
Rscript D:/Data/rdata/honeybee/admixture_plot.R
```

详见 `SNP_Calling/snakemake/README.md` 与 `PopGen/PopGen_README.md`。

## License

MIT — 详见 [LICENSE](LICENSE)。
