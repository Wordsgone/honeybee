# Honeybee SNP calling (Snakemake)

把原先 9 个 shell 脚本（`fastp.sh` → `bwa.sh` → `markdup.sh` → `gvcf.sh` → `rawvcf.sh` → `snpfilter.sh` 等）改写成一条可复现、可断点续跑的 Snakemake 工作流。

## 目录结构

```
snakemake/
├── Snakefile      主工作流：9 条规则
├── config.yaml    路径、线程、过滤配置
├── samples.tsv    样本表：sample(SRR) + sub(亚种)，共 25 行
└── README.md
```

## 流程

```
00rawdata/{sub}/{SRR}_{1,2}.fastq.gz
  → [fastp]        01qc/{sub}/{SRR}_*.clean.fastq.gz
  → [align]        02alignment/{sub}/{SRR}.sorted.bam(.bai)
  → [markdup]      02alignment/{sub}/{SRR}.sorted.markdup.bam(.bai) + metrics
  → [haplotypecaller]  03variant/00gvcf/{sub}/{SRR}.g.vcf.gz
  → [combine]      03variant/01genotype/combined.g.vcf.gz      (25 个 gVCF 合并)
  → [genotype]     03variant/01genotype/all.raw.vcf.gz
  → [filtration]   03variant/02filter/all.snp.filter.vcf.gz    (9 条硬过滤)
  → [select]       03variant/02filter/all.snp.filtered.vcf.gz  (PASS)
  → [norm]         03variant/02filter/all.snp.filtered.norm.vcf.gz(.tbi)  (拆分多等位 + 仅 SNP)
```

## 运行

在 `SNP_Calling/snakemake/` 目录下：

```bash
# 0) 需要 snakemake（本机 tools 环境已装 9.22）
conda activate tools

# 1) 干跑预览：确认要执行哪些步骤
snakemake -s Snakefile --dry-run --cores 8

# 2) 正式运行（后台，日志写入 SNP_Calling/logs/snakemake/run.log）
mkdir -p ../logs/snakemake
nohup snakemake -s Snakefile --cores 8 --rerun-incomplete \
  > ../logs/snakemake/run.log 2>&1 &

# 3) 只重跑某一步（例如强制重做过滤）
snakemake -s Snakefile --cores 8 --forcerun filtration norm
```

## 换取本机以外环境

`config.yaml` 的 `env_path` 指向本机 tools 环境与 GATK 目录。换机器时只改这一行；或去掉它、改用 `--use-conda` 由 Snakemake 管理环境。

## 与原 shell 脚本的关系

- 输出路径与命名**完全一致**（均用 SRR 原名）。已跑完的 105 个输出文件会被识别为 up-to-date，`--dry-run` 显示 `Nothing to be done`，不会误重算。
- 原 `scripts/` 下的 `to*.sh` 和生成脚本保留未动，可作对照。
- 样本表用 SRR 而非友好 ID：`config/rename_map.txt` 仍保留 SRR→友好 ID 的对应关系，供下游群体遗传分析使用。
- GVCF 内部的样本名仍是 SRR（GATK 从 BAM 的 `@RG SM` 读取），与原结果一致。

## 设计要点（面试可讲）

- **样本驱动**：`samples.tsv` 定义 sample 与亚种，`expand(..., zip, ...)` 保证 25 个 gVCF 与样本一一对应，不产生笛卡尔积。
- **wildcard 约束**：`wildcard_constraints` 限定 sample/sub 取值，避免歧义匹配。
- **可复现**：线程数写进 `threads:`，日志写进 `log:`，过滤阈值从 `config/variant_filter.txt` 读取而非硬编码。
- **断点续跑**：`--rerun-incomplete` 清理中断产生的半截文件；`--forcerun` 精确重跑单步。
- **明确的环境**：`shell.prefix` 统一注入 PATH，不依赖交互式 shell 的 `conda activate`。
