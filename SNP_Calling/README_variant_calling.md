# SNP calling 项目说明

蜜蜂群体 SNP calling 练习项目。工作目录：`/home/July/honeybee/SNP_Calling`

## 目录结构

```
SNP_Calling/
├── 00rawdata/     原始数据（软链接 -> /mnt/d/WintoUbuntu）
├── 01qc/          fastp 质控：clean fastq + log
├── 02alignment/   bwa 比对 + GATK markdup：BAM + 索引 + metrics
├── 03variant/     变异检测（按阶段分层）
│   ├── 00gvcf/<亚种>/<样本ID>.g.vcf.gz    单样本 gVCF（HaplotypeCaller -ERC GVCF）
│   ├── 01genotype/all.raw.vcf.gz            全体联合分型（GenotypeGVCFs，未过滤）
│   ├── 02filter/all.filter.vcf.gz           硬过滤打标签（VariantFiltration）
│   │           all.pass.vcf.gz              仅 PASS 位点（SelectVariants）
│   └── 03stats/summary.txt                  各阶段 VCF 统计
├── config/        样本对照表 + 过滤阈值（见下）
├── reference/     参考基因组 + 索引 + .dict
├── reports/       报告
└── scripts/       生成器脚本（to*.sh）、命令脚本、Python 工具
```

## 样本命名规则

SRR 编号不易读，统一改为 `<亚种>_NN`：

- car_01..05 / cau_01..05 / lig_01..06 / scu_01..05 / sin_01..04（共 25 个）
- 新 ID、原 SRR、亚种、gVCF 路径、BAM 路径的对应关系见 `config/sample_map.tsv`
- 纯改名对照见 `config/rename_map.txt`（<SRR>\t<新ID>）
- 文件已重命名，但 VCF 内部样本名仍为 SRR（来自 BAM 的 @RG SM 标签，GATK 原生行为）

## 环境与运行顺序

GATK 4.7 需要 Java 17，所有 gatk 脚本头部已自动 export conda `tools` 环境 PATH。

从项目根目录依次执行：

```bash
cd /home/July/honeybee/SNP_Calling/scripts

# 0) gVCF 已完成：25 个样本在 03variant/00gvcf/
#    如需重新生成：bash togvcf.sh && bash gvcf.sh

# 1) 联合分型 -> 01genotype/all.raw.vcf.gz
bash togenotype.sh && bash genotype.sh

# 2) 硬过滤 -> 02filter/all.filter.vcf.gz + all.pass.vcf.gz
bash tofilter.sh && bash filter.sh

# 3) 统计 -> 03stats/summary.txt
bash tostat.sh && bash stat.sh
```

## 过滤阈值

过滤规则在 `config/variant_filter.txt`，每行 `名称<TAB>表达式`：
QUAL<30 / QD<2 / SOR>3 / FS>60 / MQ<40 / MQRankSum<-12.5 / ReadPosRankSum<-8 / DP<4。
修改后重跑 `bash tofilter.sh && bash filter.sh` 即可，无需手改命令。

## 可选：把 VCF 内部样本名也改成友好 ID

环境里未安装 bcftools。若之后装了，可对最终 VCF 执行：

```bash
cut -f1,2 config/rename_map.txt > /tmp/samples.txt
bcftools reheader -s /tmp/samples.txt 03variant/02filter/all.pass.vcf.gz -o all.pass.named.vcf.gz
tabix -p vcf all.pass.named.vcf.gz
```

（scripts/rename_vcf_samples.py 是纯 Python 备选，但会破坏 bgzip 索引，仅作备份方案。）
