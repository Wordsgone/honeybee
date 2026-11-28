#!/usr/bin/env bash
# 群体结构 2/3：ADMIXTURE 祖先成分（K=2..5）
# 流程: 只留 NC_ contig -> QC -> LD 剪枝 -> ADMIXTURE
# 输入: all.renamed.snp.filtered.norm.vcf.gz
# 输出: PopGen/01structure/
#         admixture_K{2..5}.Q / .P / .log
#         admixture/       (NC VCF、plink bed/bim/fam、prune.in 等中间文件)
# 依赖: bcftools, plink2, admixture 1.4.0（独立二进制，不用 conda 1.3.0）
# 运行: cd PopGen/scripts/01structure && bash admixture.sh
# 断点重跑: RESUME=1 bash admixture.sh  （复用中间文件，已完成 K 自动跳过）
# 注意: 先只留 NC_ contig，脚本会把 .bim 第一列重编码为整数；
#       bioconda 的 admixture 1.3.0 静态二进制在本环境必段错误，改用 1.4.0。
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
ADMIXTURE="/home/July/packages/admixture_linux-1.4.0/admixture"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
OUT="${PG}/01structure/"
WORK="${OUT}/admixture"
LOG_DIR="${PG}/logs"
mkdir -p "${OUT}" "${WORK}" "${LOG_DIR}"
RESUME="${RESUME:-0}"
LOG_FILE="${LOG_DIR}/admixture_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "${LOG_FILE}") 2>&1
echo "日志文件: ${LOG_FILE}"
echo "开始: $(date)"

require() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "[ERROR] 缺少工具: $1" >&2
        echo "  安装: conda install -c bioconda -n tools $1" >&2
        exit 1
    }
}
require bcftools
require plink2
[[ -x "${ADMIXTURE}" ]] || {
    echo "[ERROR] 找不到可执行的 admixture 1.4.0: ${ADMIXTURE}" >&2
    exit 1
}
echo "ADMIXTURE: $("${ADMIXTURE}" --version | head -1)"

if [[ "${RESUME}" == "1" ]]; then
    for f in nc.vcf.gz nc.vcf.gz.tbi qc.bed qc.bim qc.fam \
             ld.prune.in pruned.bed pruned.bim pruned.fam; do
        [[ -s "${WORK}/${f}" ]] || {
            echo "[ERROR] 断点文件缺失: ${WORK}/${f}" >&2
            exit 1
        }
    done
    echo ">>> RESUME=1: 跳过过滤/QC/LD，复用 ${WORK}/ 下已有中间文件"
else

# ---------- 1) 过滤：只保留 NC_ contig ----------
echo ">>> [1/4] 过滤: 只保留 NC_ contig"
# bcftools 1.3.1 的 -i 表达式不支持 CHROM，故从 header 生成 -R 区域文件
python3 - "${VCF}" "${WORK}/nc_regions.tsv" <<'PY'
import gzip, re, sys
vcf, out = sys.argv[1], sys.argv[2]
n = 0
with gzip.open(vcf, "rt") as f, open(out, "w") as o:
    for line in f:
        if line.startswith("##contig"):
            m = re.search(r"[<,]ID=([^,>]+).*length=(\d+)", line)
            if m and m.group(1).startswith("NC_"):
                o.write(f"{m.group(1)}\t1\t{m.group(2)}\n")
                n += 1
        elif line.startswith("#CHROM"):
            break
print(f"NC contig: {n} 个 -> {out}")
PY
bcftools view -R "${WORK}/nc_regions.tsv" -O z -o "${WORK}/nc.vcf.gz" "${VCF}"
bcftools index -f -t "${WORK}/nc.vcf.gz"
echo "NC VCF: ${WORK}/nc.vcf.gz"

# ---------- 2) 质控 ----------
echo ">>> [2/4] 质控: plink2 (geno<=0.1, mind<=0.1, MAF>=0.05, HWE p>=1e-6)"
# VCF 的 ID 列全是 "."；--indep-pairwise 要求唯一 ID，故生成 chr:pos ID
# 并用 --rm-dup force-first 丢弃同位置重复记录
plink2 --vcf "${WORK}/nc.vcf.gz" --double-id --allow-extra-chr \
    --set-all-var-ids @:# --rm-dup force-first \
    --geno 0.1 --mind 0.1 --maf 0.05 --hwe 1e-6 \
    --make-bed --out "${WORK}/qc"

# ---------- 3) LD 剪枝 ----------
echo ">>> [3/4] LD 剪枝: 50 SNP 窗口, step 10, r2 < 0.2"
# 25 样本同样需要 --bad-ld 才能从样本自身估计 LD
plink2 --bfile "${WORK}/qc" --indep-pairwise 50 10 0.2 --bad-ld --out "${WORK}/ld"
plink2 --bfile "${WORK}/qc" --extract "${WORK}/ld.prune.in" \
    --make-bed --out "${WORK}/pruned"

fi

# ---------- 染色体编号转换（幂等，重跑安全） ----------
# plink2 保留原始 NC_ 名称，ADMIXTURE 只接受整数染色体号；
# bed 不含染色体标签，改 bim 第一列即可
python3 - "${WORK}/pruned.bim" <<'PY'
import sys
p = sys.argv[1]
mapping = {}
with open(p) as f:
    lines = f.readlines()
out = []
for line in lines:
    c = line.rstrip("\n").split("\t")
    if c[0] not in mapping:
        mapping[c[0]] = len(mapping) + 1
    c[0] = str(mapping[c[0]])
    out.append("\t".join(c) + "\n")
with open(p, "w") as f:
    f.writelines(out)
print(f"染色体重编码: {len(mapping)} 个 contig -> 1..{len(mapping)}")
PY

# ---------- 4) ADMIXTURE K=2..5 ----------
echo ">>> [4/4] ADMIXTURE K=2..5"
for K in 2 3 4 5; do
    if [[ "${RESUME}" == "1" && -s "${OUT}/admixture_K${K}.Q" ]]; then
        echo "--- K=${K} 已完成 (${OUT}/admixture_K${K}.Q)，跳过 ---"
        continue
    fi
    echo "--- K=${K} ---"
    if ! ( cd "${WORK}" && "${ADMIXTURE}" pruned.bed "${K}" --cv -j6 -B10 > "${OUT}/admixture_K${K}.log" ); then
        echo "[ERROR] ADMIXTURE K=${K} 失败，查看 ${OUT}/admixture_K${K}.log" >&2
        exit 1
    fi
    mv "${WORK}/pruned.${K}.Q" "${OUT}/admixture_K${K}.Q"
    mv "${WORK}/pruned.${K}.P" "${OUT}/admixture_K${K}.P" 2>/dev/null || true
done
grep "CV error" admixture_K*.log > cv.txt
echo "完成: $(date)"
