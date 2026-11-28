#!/usr/bin/env bash
# 群体结构 v2：ADMIXTURE K=2..7（改进 QC，独立于初版 admixture.sh / admixture/）
#
# 与初版的差异：
#   1) 输出全部写入 01structure/admixture1/，不碰初版 admixture/
#   2) --mind 0.1 -> 0.2，尽量保回 lig02 / lig04 / lig06
#   3) --maf 0.05 -> 0.02，保留更多群体私有低频变异
#   4) 去掉合并样本上的 --hwe（Wahlund 效应会误删真正有分化信号的位点）
#   5) K 扩展到 2..7，统一在一个脚本里完成
#
# 输入: SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz
# 输出: 01structure/admixture1/
#         nc.vcf.gz, qc.*, ld.*, pruned.*
#         admixture_K{2..7}.Q / .P / .log
#         cv.txt
# 依赖: bcftools, plink2, admixture 1.4.0（独立二进制，不用 conda 1.3.0）
# 运行: cd PopGen/scripts/01structure && bash admixture1.sh
# 断点: RESUME=1 bash admixture1.sh （复用中间文件，已完成 K 自动跳过）
set -euo pipefail
export PATH="/home/July/miniconda3/envs/tools/bin:$PATH"

PG="/home/July/honeybee/PopGen"
ADMIXTURE="/home/July/packages/admixture_linux-1.4.0/admixture"
VCF="/home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz"
WORK="${PG}/01structure/admixture1"
LOG_DIR="${PG}/logs"
mkdir -p "${WORK}" "${LOG_DIR}"
RESUME="${RESUME:-0}"
LOG_FILE="${LOG_DIR}/admixture1_$(date +%Y%m%d_%H%M%S).log"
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
    echo "[ERROR] 找不到可执行的 ADMIXTURE 1.4.0: ${ADMIXTURE}" >&2
    exit 1
}
echo "ADMIXTURE: $("${ADMIXTURE}" --version | head -1)"
echo "改进版 QC: --geno 0.10 --mind 0.20 --maf 0.02，不做合并样本 HWE"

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

# ---------- 2) 质控（改进版） ----------
echo ">>> [2/4] 质控: plink2 (geno<=0.1, mind<=0.2, MAF>=0.02, 不做 HWE)"
# VCF 的 ID 列全是 "."；--indep-pairwise 要求唯一 ID，故生成 chr:pos ID
# 并用 --rm-dup force-first 丢弃同位置重复记录
plink2 --vcf "${WORK}/nc.vcf.gz" --double-id --allow-extra-chr \
    --set-all-var-ids @:# --rm-dup force-first \
    --geno 0.1 --mind 0.2 --maf 0.02 \
    --make-bed --out "${WORK}/qc"

# ---------- 3) LD 剪枝 ----------
echo ">>> [3/4] LD 剪枝: 50 SNP 窗口, step 10, r2 < 0.2"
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

# ---------- 4) ADMIXTURE K=2..7 ----------
echo ">>> [4/4] ADMIXTURE K=2..7"
cd "${WORK}"
for K in 2 3 4 5 6 7; do
    Q="${WORK}/admixture_K${K}.Q"
    LOG="${WORK}/admixture_K${K}.log"
    if [[ "${RESUME}" == "1" && -s "${Q}" && -s "${LOG}" ]] && grep -q "CV error" "${LOG}"; then
        echo "--- K=${K} 已完成 (${Q})，跳过 ---"
        continue
    fi
    echo "--- K=${K} ---"
    "${ADMIXTURE}" pruned.bed "${K}" --cv -j6 -B10 > "${LOG}"
    mv "${WORK}/pruned.${K}.Q" "${Q}"
    mv "${WORK}/pruned.${K}.P" "${WORK}/admixture_K${K}.P" 2>/dev/null || true
    grep "CV error" "${LOG}" || true
done

# 重建 cv.txt：扫描全部 admixture_K*.log，按 K 数值排序
grep "CV error" admixture_K*.log > "${WORK}/cv.txt.tmp"
sort -V "${WORK}/cv.txt.tmp" > "${WORK}/cv.txt"
rm -f "${WORK}/cv.txt.tmp"
echo ">>> cv.txt："
cat "${WORK}/cv.txt"
echo "完成: $(date)"
