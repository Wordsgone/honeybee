# PopGen — 蜜蜂群体遗传学分析

这是 `honeybee/` 项目下游的群体遗传学分析阶段，与上游 `SNP_Calling/` 平级。

## 数据流

```
SNP_Calling/03variant/02filter/
  └── all.renamed.snp.filtered.norm.vcf.gz   (900 MB, 25 样本友好名, 双等位 SNP)
          │
          ▼
PopGen/  (本目录)
```

用 `renamed` 版 VCF：样本名是 `car01`/`scu02` 这类友好 ID（不是 SRR），图件可读；已拆分多等位、仅保留 SNP。上游 `SNP_Calling/` 已封存，本目录脚本只读它、不修改。

## 目录结构

```
PopGen/
├── config/
│   └── popmap.tsv             25 样本 ↔ 5 亚种分组（vcftools/plink 通用）
├── scripts/
│   ├── 01structure/
│   │   ├── structure.sh       群体结构总入口（只调用，不实现）
│   │   ├── pca.sh              PCA
│   │   ├── admixture.sh        ADMIXTURE（NC 过滤 → QC → LD 剪枝 → K=2..5）
│   │   ├── tree.sh             IQ-TREE 系统树（调用 thin_snps.sh，再建树）
│   │   ├── thin_snps.sh        SNP 抽稀（每 10 kb 1 个，可单独重跑）
│   ├── 02diversity/
│   │   ├── diversity.sh       遗传多样性：π / Watterson θ / 杂合度（旧版 100kb 窗口）
│   │   ├── pi.sh              π：全体 + 各分群，5000bp 窗口
│   │   └── tajima_d.sh        Tajima's D：全体 + 各分群，5000bp 窗口
│   ├── 03selection/
│   │   ├── fst.sh             群体分化：10 组两两 Fst + 窗口 Fst
│   │   ├── gen_loop_fst.py    读群名表生成两两 FST 的 vcftools 命令（源自笔记）
│   │   ├── groups.txt         群名表样例（car/cau/lig/scu/sin）
│   │   └── loop_fst.sh        由 gen_loop_fst.py 生成的 10 组 FST 命令
│   ├── 04selection/
│   │   └── selection.sh       选择信号：Fst outlier + π 比值 + XP-EHH(可选)
│   └── 05ld/
│       └── ld.sh              连锁不平衡：r² 衰减曲线
├── logs/                      各脚本运行日志（脚本内部自动重定向）
├── 01structure/               PCA、ADMIXTURE Q 矩阵、IQ-TREE 树文件
├── 02diversity/               π、Tajima's D（全体在根目录，分群在各自子目录）
│   ├── all.windowed.pi        全体 π，5000bp 窗口
│   ├── all.Tajima.D           全体 Tajima's D，5000bp 窗口
│   └── car/ cau/ lig/ scu/ sin/   各分群的 <pop>.windowed.pi 与 <pop>.Tajima.D
└── 03selection/               选择信号相关结果
    └── fst/                   两两 Fst、窗口 Fst、汇总表
```

## 依赖工具

当前环境只有 `plink2` + `bcftools`。其余用 conda 装（tools 环境，GATK 用的 Java 17 也在这个环境）：

```bash
conda install -n tools vcftools iqtree
# XP-EHH 需要时再装：
conda install -n tools selscan
```

注意：ADMIXTURE 不用 conda 里的 1.3.0（本环境静态二进制必段错误）。
已下载并解压 1.4.0 到 `/home/July/packages/admixture_linux-1.4.0/`，
`admixture.sh` 直接调用该目录下的 `admixture`（含 `-j6 -B10` 已验证可用）。

注意：IQ-TREE 的包名是 **`iqtree`**（不是 `iqtree2`）！清华 bioconda 镜像里
搜 `iqtree2` 会找不到，得搜 `iqtree`；装好后命令行仍叫 `iqtree2`（也兼容 `iqtree`）。
本环境已安装 `iqtree 2.4.0`。因 `~/.condarc` 已配置清华 bioconda/conda-forge
镜像并设 `channel_priority: strict`，安装时无需再带 `-c bioconda`。

装完验证：`conda run -n tools bash -c 'command -v vcftools admixture iqtree2 plink2'`

每个脚本头部有 `require` 检查，缺工具会打印对应安装命令并退出，不会静默跑错。
（`tree.sh` 里 require 的是命令名 `iqtree2`，与包名 `iqtree` 不同，属正常。）

tree.sh 用 GitHub 的 `vcf2phylip.py`（同目录）把 VCF 转为 PHYLIP。注意：
531 万 SNP 全量建树需 >43 GB 内存（WSL 仅 7 GB）会 bad_alloc 崩溃，
故脚本先按物理距离每 10 kb 抽稀 1 个 SNP（约 2.2 万位点，22 秒），再建树。
抽稀已拆成独立脚本 `thin_snps.sh`（输出 `tree/aln_snps.vcf` 已存在时自动跳过，
方便分步重跑；`FORCE=1 bash thin_snps.sh` 强制重跑）。
`WINDOW` 调窗口（如 `WINDOW=5000 bash tree.sh`，默认 10000），`THREADS` 调线程（默认 4）。
`-st DNA` 强制按 DNA 处理 IUPAC 简并码。

## 运行

**注意**：五个脚本都带日志自重定向，用 `nohup ... &` 后台跑即可，日志自动进 `logs/<脚本名>_<时间戳>.log`。

```bash
# 按需要选跑（无先后依赖，除 selection 建议放在 fst/div 之后）：

cd /home/July/honeybee/PopGen/scripts/01structure
nohup bash structure.sh  &   # 依次调用 pca.sh + admixture.sh + tree.sh
# tree.sh 内的抽稀可单独分步跑（输出已存在时 tree.sh 会自动跳过）：
bash thin_snps.sh           # 只抽稀 SNP，约 22 秒
# admixture 中断后断点重跑（跳过 NC 过滤/QC/LD，已完成 K 自动跳过）：
RESUME=1 nohup bash admixture.sh &

cd /home/July/honeybee/PopGen/scripts/02diversity
nohup bash diversity.sh  &   # π + θ + 杂合度（旧版 100kb 窗口）

# 新版 5000bp 窗口：全体 + 各分群，Pi 与 Tajima's D 放同一目录体系
# 样本表在 config/pop_sample/*.txt，分群结果目录在 02diversity/<pop>/
nohup bash pi.sh         &   # all.windowed.pi + <pop>/<pop>.windowed.pi
nohup bash tajima_d.sh   &   # all.Tajima.D    + <pop>/<pop>.Tajima.D
# WINDOW=10000 bash pi.sh      # 调整窗口（两个脚本都支持，默认 5000bp）

cd /home/July/honeybee/PopGen/scripts/03selection
nohup bash fst.sh        &   # 两两 Fst → 03selection/fst/

cd /home/July/honeybee/PopGen/scripts/05ld
nohup bash ld.sh         &   # LD 衰减

cd /home/July/honeybee/PopGen/scripts/04selection
nohup bash selection.sh  &   # 选择信号（读前几步结果）
```

`selection.sh` 依赖 `fst.sh` 和 `diversity.sh` 的产物，建议最后跑。其余可并行。

## 各脚本产出

| 脚本 | 关键产物 | 说明 |
|---|---|---|
| structure.sh → pca.sh | `pca.eigenvec`, `pca.eigenval` | PCA 前 10 主成分 |
| structure.sh → admixture.sh | `01structure/admixture/admixture_K{2..5}.Q/.P/.log` | 只留 NC contig；plink2 QC（geno/mind/MAF/HWE，唯一 chr:pos ID + 去重）→ LD 剪枝（50/10/r²<0.2，--bad-ld）→ bim 重编码 1..17 → ADMIXTURE K=2..5 |
| structure.sh → tree.sh | `tree/tree.treefile`, `tree.ckp.gz` | 先抽稀 SNP（每 10 kb 1 个，约 2.2 万位点），再 IQ-TREE ML 树（`-st DNA` + 模型自动选择 + 1000 bootstrap，产物全在 `01structure/tree/`） |
| diversity.sh | `*_het.het`, `*.window.pi`, `watterson_theta.tsv` | 各亚种 π（100kb 窗口）、期望杂合度、Watterson θ |
| fst.sh | `03selection/fst/fst_*.weir.fst`, `fst_summary.tsv` | 10 组两两 Fst + 100kb 窗口 Fst |
| selection.sh | `outlier_*.tsv`, `fst_outlier_summary.tsv`, `pi_ratio.tsv` | Fst > mean+3SD 的窗口；群体间 π 比 |
| ld.sh | `ld_*.ld`, `ld_decay_summary.tsv` | r² 随距离（0-100kb）衰减，全群体 + 各亚种 |


### 笔记脚本：gen_loop_fst.py（03selection/）
源自笔记《双循环fst.py》，改为 honeybee 路径并完善（可视化注释/去重/缺文件检查）：
读取群名表（每行一个群体），按双循环生成所有两两组合的 vcftools FST 命令。

```bash
cd /home/July/honeybee/PopGen/scripts/03selection
python3 gen_loop_fst.py groups.txt            # 生成 loop_fst.sh（10 组）
nohup bash loop_fst.sh &                       # 批量跑 FST
# 自定义：--window-size 50000 --window-step 25000；--dry-run 只预览
# 群名表可由 popmap 生成：cut -f2 ../../config/popmap.tsv | grep -v '^#' | sort -u > groups.txt
```
输出与 `fst.sh` 相同目录风格（`03selection/fst/fst_<p1>_<p2>.*`）。

## 样本分组

`config/popmap.tsv` 内容（25 样本，5 亚种）：

| 亚种 | 样本数 | 样本 ID |
|---|---|---|
| car | 5 | car01–car05 |
| cau | 5 | cau01–cau05 |
| lig | 6 | lig01–lig06 |
| scu | 5 | scu01–scu05 |
| sin | 4 | sin01–sin04 |

若要调整分组，直接改 `popmap.tsv`（第一列样本名必须和 VCF 的 `#CHROM` 行样本名一致），所有脚本会自动读取，无需改脚本。

## 结果与作图

脚本产出的是数据文件。作图可用 R（ggplot2）或 Python（matplotlib/seaborn）：
- PCA：`pca.eigenvec` 前两列按 popmap 上色
- ADMIXTURE：`admixture_K{2,3,4,5}.Q` 按样本画堆叠柱状图
- 系统树：`tree.treefile` 用 iTOL/ggtree 可视化
- LD：`ld_decay_summary.tsv` 画 r²–距离曲线
