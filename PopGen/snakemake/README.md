# PopGen 群体遗传学工作流 (Snakemake)

把 `PopGen/scripts/` 下的 shell 脚本改写为可复现、可断点续跑的 Snakemake 工作流。

## 目录结构

```
PopGen/snakemake/
├── Snakefile          主工作流：15 条规则
├── config.yaml        路径、参数、群体列表、两版 ADMIXTURE QC 配置
├── make_nc_regions.py 辅助：从 VCF header 提取 NC_ contig
├── recode_bim.py      辅助：ADMIXTURE 染色体号重编码（幂等）
├── thin_snps.py       辅助：系统树 SNP 抽稀
├── fst_summary.py     辅助：两两 Fst 汇总
└── README.md
```

## 流程概览

```
输入：SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz
  │
  ├─ 01structure/
  │   ├─ PCA            plink2 --pca 10
  │   ├─ ADMIXTURE      basic(初版QC) 与 improved(改进QC) 两版并列，K=2..7
  │   │                 每版：NC过滤 → QC → LD剪枝 → 染色体重编码 → K 循环 → cv.txt
  │   └─ 系统树         SNP抽稀 → vcf2phylip → IQ-TREE
  │
  ├─ 02diversity/       π 与 Tajima's D，全体 + 5 个群体，窗口 5000bp
  │
  └─ 03selection/fst/   10 组两两 Fst + fst_summary.tsv
```

## 运行

在 `PopGen/snakemake/` 目录下：

```bash
conda activate tools

# 干跑预览
snakemake -s Snakefile --cores 8 -n

# 正式运行（后台，日志写入 PopGen/logs/snakemake/run.log）
mkdir -p ../logs/snakemake
nohup snakemake -s Snakefile --cores 8 --rerun-incomplete \
  > ../logs/snakemake/run.log 2>&1 &

# 只跑某一部分
snakemake -s Snakefile --cores 8 pca                    # PCA
snakemake -s Snakefile --cores 8 adm_cv                 # 初版 ADMIXTURE
snakemake -s Snakefile --cores 8 adm1_cv                # 改进版 ADMIXTURE
snakemake -s Snakefile --cores 8 iqtree                 # 系统树

# 强制重跑某一步
snakemake -s Snakefile --cores 8 --forcerun fst_summary
```

## 与原 shell 脚本的关系

- 输出路径与原脚本**完全一致**（均沿用原目录与文件名），已完成的 42 个分析步骤会被识别为 up-to-date，不误重算。
- 原 `scripts/` 下的脚本保留未动，可作对照。
- 两版 ADMIXTURE 的区别在 `config.yaml`：
  - **basic**：mind 0.1 / MAF 0.05 / HWE 1e-6 → `01structure/admixture/`
  - **improved**：mind 0.2 / MAF 0.02 / 不做 HWE → `01structure/admixture1/`
- **修正了原 `fst.sh` 的一个 bug**：原汇总脚本取第 3 列 `N_VARIANTS` 当 Fst 求均值，得出 700 万量级的荒谬值；本工作流按表头定位 `MEAN_FST` 列，结果在 0~1 的合理范围。

## 设计要点

- **资源声明**：每条规则有 `threads` 和 `log`，便于集群提交与排错。
- **wildcard 约束**：`grp` / `k` / `method` 均有限定，避免歧义匹配（注意 `pop` 是 Snakemake 保留字，不能作 wildcard）。
- **配置驱动**：群体列表、K 值、窗口大小、QC 阈值、Fst 配对全部来自 `config.yaml`。
- **辅助脚本外置**：Python 逻辑放在独立 `.py` 文件而非 heredoc，避免 Snakemake 把 f-string 的 `{}` 误认为通配符。
