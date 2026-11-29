#!/usr/bin/env Rscript
# ADMIXTURE 可视化：祖先成分堆叠柱状图 + CV error 曲线
#
# 输入（WSL 中的 PopGen 结果，通过 UNC 路径读取）：
#   //wsl$/Ubuntu/home/July/honeybee/PopGen/01structure/admixture/
#     admixture_K*.Q         Q 矩阵，行=样本，列=祖先成分（由 cv.txt 中的 K 自动决定，
#                            本次含 K=2~7；新增 K=6/7 由 admixture_k67.sh 生成）
#     pruned.fam             样本顺序（FID 即样本名）
#     cv.txt                 已抓取的 CV error（K=2~7，脚本自动读取）
#   //wsl$/Ubuntu/home/July/honeybee/PopGen/config/popmap.tsv
#                           样本 -> 亚种分组
#
# 输出（Windows 本地）：
#   D:/Data/rdata/honeybee/figures/
#     <前缀>_Q.pdf / <前缀>_Q.png    按 K 上下分面、横轴连续且只标亚种的 stacked barplot
#     <前缀>_CV.pdf / <前缀>_CV.png  CV error 随 K 变化曲线
#   前缀默认 admixture；画改进版时传第 4 个参数 admixture1，避免覆盖初版图片
#
# 运行（初版）：Rscript D:/Data/rdata/honeybee/admixture_plot.R
# 运行（改进版）：Rscript D:/Data/rdata/honeybee/admixture_plot.R \
#                   //wsl$/Ubuntu/home/July/honeybee/PopGen/01structure/admixture1 \
#                   //wsl$/Ubuntu/home/July/honeybee/PopGen/config/popmap.tsv \
#                   D:/Data/rdata/honeybee/figures admixture1
# 依赖：ggplot2（若未安装：install.packages("ggplot2")）

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop("需要 ggplot2，请先运行：install.packages('ggplot2')")
}
library(ggplot2)

# ---------------- 路径配置 ----------------
ADM_DIR  <- "//wsl$/Ubuntu/home/July/honeybee/PopGen/01structure/admixture1"
POPMAP   <- "//wsl$/Ubuntu/home/July/honeybee/PopGen/config/popmap.tsv"
CV_FILE  <- file.path(ADM_DIR, "cv.txt")
FAM_FILE <- file.path(ADM_DIR, "pruned.fam")
OUT_DIR  <- "D:/Data/rdata/honeybee/figures"

# 允许命令行覆盖：ADM_DIR, POPMAP, OUT_DIR, OUT_PREFIX（均可省略）
args <- commandArgs(trailingOnly = TRUE)
if (length(args) >= 1) ADM_DIR <- args[1]
if (length(args) >= 2) POPMAP  <- args[2]
if (length(args) >= 3) OUT_DIR <- args[3]
OUT_PREFIX <- "admixture1"
if (length(args) >= 4) OUT_PREFIX <- args[4]

# ---------------- 读取 CV error ----------------
# cv.txt 每行形如：admixture_K2.log:CV error (K=2): 0.88588
cv_lines <- trimws(readLines(CV_FILE, warn = FALSE))
cv_lines <- cv_lines[nzchar(cv_lines)]
cv <- data.frame(
  K  = as.integer(sub(".*K=([0-9]+).*", "\\1", cv_lines)),
  CV = as.numeric(sub(".*:[ \t]*([0-9.]+)[ \t]*$", "\\1", cv_lines))
)
cv <- cv[order(cv$K), ]
ks <- cv$K
cat("CV error:\n")
print(cv, row.names = FALSE)

# ---------------- 读取样本与分组 ----------------
fam <- read.table(FAM_FILE, header = FALSE, sep = "", stringsAsFactors = FALSE)
samples <- fam[[1]]

popmap <- read.table(POPMAP, header = FALSE, sep = "\t",
                     comment.char = "#", stringsAsFactors = FALSE)
colnames(popmap) <- c("sample", "pop")
pop <- setNames(popmap$pop, popmap$sample)[samples]
if (any(is.na(pop))) {
  stop("以下样本在 popmap.tsv 中没有分组：",
       paste(samples[is.na(pop)], collapse = ", "))
}
pop_order <- c("car", "cau", "lig", "scu", "sin")
pop <- factor(pop, levels = pop_order)

# 按亚种、样本名排序，便于柱状图分组展示
sample_levels <- samples[order(as.integer(pop), samples)]
samples <- factor(samples, levels = sample_levels)
cat("样本数:", length(samples), " 分组:", paste(names(table(pop)), collapse = "/"), "\n")

# ---------------- 读取 Q 矩阵并转长表 ----------------
q_list <- lapply(ks, function(k) {
  f <- file.path(ADM_DIR, sprintf("admixture_K%d.Q", k))
  q <- as.matrix(read.table(f, header = FALSE, sep = "", check.names = FALSE))
  if (nrow(q) != length(samples)) {
    stop(sprintf("%s 有 %d 行，但 pruned.fam 有 %d 个样本",
                 basename(f), nrow(q), length(samples)))
  }
  colnames(q) <- paste0("C", seq_len(ncol(q)))
  q  # 保持 matrix：as.vector(q) 才会展平成数值向量
})

q_long <- do.call(rbind, lapply(seq_along(ks), function(i) {
  q <- q_list[[i]]
  data.frame(
    sample  = samples,
    pop     = pop,
    K       = ks[i],
    cluster = rep(seq_len(ncol(q)), each = nrow(q)),
    value   = as.vector(q),
    stringsAsFactors = FALSE
  )
}))
q_long$cluster <- factor(q_long$cluster)

# 横轴用连续序号（已按亚种、样本名排好序）；不显示样本名，只在每组中心标亚种
q_long$idx <- as.integer(q_long$sample)
pop_info <- unique(q_long[q_long$K == ks[1], c("idx", "pop")])
pop_info <- pop_info[order(pop_info$idx), ]
pop_breaks <- tapply(pop_info$idx, pop_info$pop, mean)
pop_labels <- names(pop_breaks)

# ---------------- 绘图 1：祖先成分堆叠柱状图 ----------------
p_q <- ggplot(q_long, aes(x = idx, y = value, fill = cluster)) +
  geom_bar(stat = "identity", width = 1) +
  facet_wrap(~ K, ncol = 1) +
  scale_x_continuous(expand = c(0, 0), breaks = pop_breaks, labels = pop_labels) +
  scale_y_continuous(expand = c(0, 0), limits = c(0, 1)) +
  labs(
    title = sprintf("ADMIXTURE 祖先成分（K = %d~%d）", min(ks), max(ks)),
    x = "亚种",
    y = "祖先成分比例",
    fill = "Cluster"
  ) +
  theme_bw() +
  theme(
    plot.title    = element_text(hjust = 0.5, size = 14),
    axis.text.x   = element_text(size = 11),
    axis.ticks.x  = element_blank(),
    strip.text.x  = element_text(size = 11),
    legend.position = "right",
    panel.grid.major.x = element_blank()
  )

# ---------------- 绘图 2：CV error 曲线 ----------------
best_k <- cv$K[which.min(cv$CV)]
p_cv <- ggplot(cv, aes(x = K, y = CV)) +
  geom_line() +
  geom_point(size = 3) +
  geom_vline(xintercept = best_k, linetype = "dashed", colour = "red") +
  annotate("text", x = best_k, y = max(cv$CV),
           label = paste0("最小 CV: K=", best_k),
           colour = "red", vjust = 1.2) +
  scale_x_continuous(breaks = ks) +
  labs(
    title = "ADMIXTURE 交叉验证误差",
    x = "K",
    y = "CV error"
  ) +
  theme_bw() +
  theme(plot.title = element_text(hjust = 0.5, size = 14))

# ---------------- 输出 ----------------
dir.create(OUT_DIR, recursive = TRUE, showWarnings = FALSE)
# K 面板从 4 个增加到 6 个，适当加高画布避免柱状图过挤
ggsave(file.path(OUT_DIR, paste0(OUT_PREFIX, "_Q.pdf")),  p_q,  width = 12, height = 11)
ggsave(file.path(OUT_DIR, paste0(OUT_PREFIX, "_Q.png")),  p_q,  width = 12, height = 11, dpi = 300)
ggsave(file.path(OUT_DIR, paste0(OUT_PREFIX, "_CV.pdf")), p_cv, width = 7,  height = 5)
ggsave(file.path(OUT_DIR, paste0(OUT_PREFIX, "_CV.png")), p_cv, width = 7,  height = 5, dpi = 300)
cat("图片已保存到:", OUT_DIR, " 前缀:", OUT_PREFIX, "\n")
