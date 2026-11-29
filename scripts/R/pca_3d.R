#!/usr/bin/env Rscript
# PCA 三维散点图（蜜蜂版）
# 参考: D:/Data/traceability/pca/VCF2PCACluster/thi/thi.3D_v2.r
# 改为读取蜜蜂 PopGen 的 plink2 PCA 结果，按亚种着色/分形，画垂线到参考平面。
#
# 输入（WSL 中的 PopGen 结果，通过 UNC 路径读取）：
#   //wsl$/Ubuntu/home/July/honeybee/PopGen/01structure/pca/pca.eigenvec
#       plink2 --pca 输出，表头: #FID IID PC1 PC2 ... PC10
#   //wsl$/Ubuntu/home/July/honeybee/PopGen/config/popmap.tsv
#       样本 -> 亚种分组
#
# 输出（Windows 本地）：
#   D:/Data/rdata/honeybee/figures/
#     pca.3D_PC1PC2PC3_with_drop_lines.pdf / .png
#
# 运行：Rscript D:/Data/rdata/honeybee/pca_3d.R
# 可选参数覆盖路径：Rscript pca_3d.R <eigenvec> <popmap> <outdir>
# 依赖：scatterplot3d（若未安装会自动尝试 install.packages）

if (!requireNamespace("scatterplot3d", quietly = TRUE)) {
  install.packages("scatterplot3d")
}
library(scatterplot3d)

# ---------------- 路径配置 ----------------
EIGENVEC <- "//wsl$/Ubuntu/home/July/honeybee/PopGen/01structure/pca/pca.eigenvec"
POPMAP   <- "//wsl$/Ubuntu/home/July/honeybee/PopGen/config/popmap.tsv"
OUT_DIR  <- "D:/Data/rdata/honeybee/figures"
args <- commandArgs(trailingOnly = TRUE)
if (length(args) >= 1) EIGENVEC <- args[1]
if (length(args) >= 2) POPMAP   <- args[2]
if (length(args) >= 3) OUT_DIR  <- args[3]

# ---------------- 亚种配色与形状 ----------------
# 5 个亚种，颜色取 Set1 高区分度配色；pch: 0=方块 1=圆 2=三角 3=加号 4=叉
pop_colors <- c(
  "car" = "#E41A1C",
  "cau" = "#FF7F00",
  "lig" = "#4DAF4A",
  "scu" = "#377EB8",
  "sin" = "#984EA3"
)
pop_shapes <- c(
  "car" = 0,
  "cau" = 1,
  "lig" = 2,
  "scu" = 3,
  "sin" = 4
)

# ---------------- 读取 PCA 结果 ----------------
# plink2 表头首列是 "#FID"，# 是 read.table 默认注释符，须设 comment.char=""
loads <- read.table(EIGENVEC, header = TRUE, sep = "\t", comment.char = "",
                    check.names = FALSE, stringsAsFactors = FALSE)
pcs <- c("PC1", "PC2", "PC3")
miss <- setdiff(pcs, colnames(loads))
if (length(miss)) {
  stop("eigenvec 缺少列: ", paste(miss, collapse = ", "))
}
samples <- as.character(loads$IID)

# ---------------- 读取分组并匹配 ----------------
popmap <- read.table(POPMAP, header = FALSE, sep = "\t",
                     comment.char = "#", stringsAsFactors = FALSE)
colnames(popmap) <- c("sample", "pop")
pop <- setNames(popmap$pop, popmap$sample)[samples]
if (any(is.na(pop))) {
  stop("以下样本在 popmap.tsv 中没有分组: ",
       paste(samples[is.na(pop)], collapse = ", "))
}
unknown <- setdiff(unique(as.character(pop)), names(pop_colors))
if (length(unknown)) {
  stop("配色/形状表缺少以下亚种: ", paste(unknown, collapse = ", "))
}
color  <- unname(pop_colors[pop])
shapes <- unname(pop_shapes[pop])

# 参考平面：略低于 PC3 最小值，随数据自适应（原脚本固定 -0.7 不适用于本数据）
zplane <- min(loads$PC3) - 0.1 * diff(range(loads$PC3))
cat("样本数:", nrow(loads),
    " 亚种:", paste(names(table(pop)), collapse = "/"),
    " PC3参考平面:", round(zplane, 4), "\n")

# ---------------- 绘图函数（供 PDF / PNG 各调用一次） ----------------
draw_pca3d <- function() {
  s3d <- scatterplot3d(
    x = loads$PC1, y = loads$PC2, z = loads$PC3, type = "n",
    xlab = "PC1", ylab = "PC2", zlab = "PC3", angle = 48,
    scale.y = 2, box = FALSE,
    col.axis = "SteelBlue4", col.grid = "LavenderBlush2"
  )

  # 每个点画垂线到参考平面，颜色与点一致
  for (i in seq_len(nrow(loads))) {
    s3d$points3d(
      c(loads$PC1[i], loads$PC1[i]),
      c(loads$PC2[i], loads$PC2[i]),
      c(zplane, loads$PC3[i]),
      type = "l", lty = 1, col = color[i]
    )
  }

  # 样本点：按亚种着色 + 分形
  s3d$points3d(loads$PC1, loads$PC2, loads$PC3,
               col = color, pch = shapes, cex = 1.2)

  # 参考平面
  s3d$plane3d(Intercept = zplane, x.coef = 0, y.coef = 0,
              lty.box = "solid", col = "gray90", alpha = 0.3)

  # 图例：颜色、形状分开（与原脚本一致）
  legend("topleft", names(pop_colors), col = pop_colors, pch = 16,
         bty = "n", cex = 0.9, title = "亚种（颜色）")
  legend("topright", names(pop_shapes), pch = unname(pop_shapes), col = "black",
         bty = "n", cex = 0.9, title = "亚种（形状）")
}

# ---------------- 输出 ----------------
dir.create(OUT_DIR, recursive = TRUE, showWarnings = FALSE)
pdf(file.path(OUT_DIR, "pca.3D_PC1PC2PC3_with_drop_lines.pdf"), width = 8, height = 7)
draw_pca3d()
dev.off()

png(file.path(OUT_DIR, "pca.3D_PC1PC2PC3_with_drop_lines.png"),
    width = 1600, height = 1400, res = 200)
draw_pca3d()
dev.off()

cat("图片已保存到:", OUT_DIR, "\n")
