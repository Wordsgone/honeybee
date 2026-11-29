# ============================================================
# Fst + Pi 二合一环形网络图（蜜蜂项目）
#   节点 = 群体：颜色区分群体，点的大小 ∝ 该群体平均 π
#   边   = 两两 Fst：虚线连接，中点标注 Fst 数值
#
# 相对原脚本的适配：
#   1) 项目里没有现成 PI.csv / FST.csv，只有 vcftools 窗口结果，
#      本脚本先汇总生成这两个 csv，输出到 D:/Data/rdata/honeybee
#   2) 现有 color.txt 无表头（原脚本 data[-1,] 会误删首行 car），
#      改为智能识别表头
#   3) 原脚本 seq(0,300,60) 写死 6 个群体，改为按群体数动态计算角度
#
# 输出：D:/Data/rdata/honeybee/PI.csv、FST.csv
#       D:/Data/rdata/honeybee/figures/fst_pi_circle.pdf / .png
# 依赖：tidyverse, ggrepel
# 运行：Rscript D:/Data/rdata/honeybee/fst_pi_circle.R
# ============================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(ggrepel)
})

# ---------- 路径配置 ----------
OUT_DIR <- "D:/Data/rdata/honeybee"
FIG_DIR <- file.path(OUT_DIR, "figures")
PG      <- "//wsl$/Ubuntu/home/July/honeybee/PopGen"
DIV_DIR <- file.path(PG, "02diversity")        # <pop>/<pop>.windowed.pi
FST_DIR <- file.path(PG, "03selection", "fst")  # fst_<p1>_<p2>.windowed.weir.fst
COLOR_F <- file.path(OUT_DIR, "color.txt")
PI_CSV  <- file.path(OUT_DIR, "PI.csv")
FST_CSV <- file.path(OUT_DIR, "FST.csv")

dir.create(FIG_DIR, showWarnings = FALSE, recursive = TRUE)

na_strings <- c(".", "NA", "nan", "NaN", "-nan", "")

# ---------- 0) 读配色表，同时确定群体列表 ----------
# 兼容「有表头」和「无表头」两种 color.txt
stopifnot(file.exists(COLOR_F))
color_lines <- readLines(COLOR_F, warn = FALSE)
color_lines <- trimws(color_lines)
color_lines <- color_lines[nzchar(color_lines)]
# 兼容 Tab 和空格分隔；当前 color.txt 用的是 5 个空格，不能用 "\t" 拆分
cells  <- strsplit(color_lines, "\\s+")
cells  <- cells[lengths(cells) >= 2]
if (!length(cells)) {
  stop("color.txt 至少需要两列（群体 颜色），且用空格或 Tab 分隔：", COLOR_F)
}
cmat   <- do.call(rbind, cells)
colnames(cmat) <- c("group", "color")
# 首行若是常见表头词则去掉；否则视为数据行（当前 color.txt 属于这种）
head_words <- c("group", "pop", "population", "name", "color", "colour", "col", "hex", "群体", "颜色")
if (tolower(cmat[1, "group"]) %in% head_words ||
    tolower(cmat[1, "color"]) %in% head_words) {
  cmat <- cmat[-1, , drop = FALSE]
}
color_mapping <- setNames(cmat[, "color"], cmat[, "group"])
pops <- names(color_mapping)
cat("群体 (", length(pops), "):", paste(pops, collapse = " "), "\n", sep = "")

# ---------- 1) 由窗口结果汇总生成 PI.csv ----------
# 每个窗口一个 π 值；这里取各窗口 π 的算术平均作为该群体的代表性 π。
# 文件列：CHROM BIN_START BIN_END N_VARIANTS PI
pi_files <- file.path(DIV_DIR, pops, paste0(pops, ".windowed.pi"))
miss <- pi_files[!file.exists(pi_files)]
if (length(miss)) stop("缺少 Pi 结果文件：\n", paste(miss, collapse = "\n"))

mean_pi <- vapply(pi_files, function(f) {
  d <- read.delim(f, na.strings = na_strings, stringsAsFactors = FALSE, check.names = FALSE)
  suppressWarnings(mean(as.numeric(d$PI), na.rm = TRUE))
}, numeric(1))

dfpi <- data.frame(V1 = pops, V2 = as.numeric(mean_pi), stringsAsFactors = FALSE)
write.csv(dfpi, PI_CSV, row.names = FALSE)
cat("写出", PI_CSV, "\n")

# ---------- 2) 由窗口结果汇总生成 FST.csv ----------
# 文件名 fst_<p1>_<p2>.windowed.weir.fst；列含 WEIGHTED_FST / MEAN_FST。
# 这里取 MEAN_FST 各窗口的算术平均（需要加权版把 MEAN_FST 改成 WEIGHTED_FST）。
fst_files <- list.files(FST_DIR, pattern = "^fst_.*\\.windowed\\.weir\\.fst$", full.names = TRUE)
if (!length(fst_files)) stop("未找到 Fst 结果文件：", FST_DIR)

pairs <- lapply(basename(fst_files), function(b) {
  x <- sub("^fst_", "", b)
  x <- sub("\\.windowed\\.weir\\.fst$", "", x)
  strsplit(x, "_")[[1]]
})
p1 <- vapply(pairs, function(x) x[1], character(1))
p2 <- vapply(pairs, function(x) x[2], character(1))

mean_fst <- vapply(fst_files, function(f) {
  d <- read.delim(f, na.strings = na_strings, stringsAsFactors = FALSE, check.names = FALSE)
  suppressWarnings(mean(as.numeric(d$MEAN_FST), na.rm = TRUE))
}, numeric(1))

dffst <- data.frame(pop = p1, pop2 = p2, Fst = as.numeric(mean_fst),
                    stringsAsFactors = FALSE)
dffst <- dffst %>% filter(pop %in% pops & pop2 %in% pops)
write.csv(dffst, FST_CSV, row.names = FALSE)
cat("写出", FST_CSV, "(", nrow(dffst), "对 )\n", sep = "")

# ---------- 3) 环形坐标 ----------
dfpi <- read.csv(PI_CSV, header = TRUE)
n <- nrow(dfpi)
# 原脚本 seq(0,300,60) 是 6 个群体的写法；这里按实际群体数均分一圈
angle <- (seq_len(n) - 1) * 360 / n
dfpi$x <- 2 * sin(angle * pi / 180)
dfpi$y <- 2 * cos(angle * pi / 180)
# 归一化后的 π（备用，绘图用原始 V2 控制点大小）
dfpi$d <- (dfpi$V2 - min(dfpi$V2)) / (max(dfpi$V2) - min(dfpi$V2))

# ---------- 4) 把每条 Fst 边两端群体的坐标拼上 ----------
dffst <- read.csv(FST_CSV, header = TRUE)
colnames(dffst) <- c("pop", "pop2", "Fst")

dffst1 <- merge(dffst, dfpi, by.x = "pop", by.y = "V1") %>%
  select(pop, pop2, Fst, x, y) %>%
  rename(x1 = x, y1 = y) %>%
  merge(dfpi, by.x = "pop2", by.y = "V1") %>%
  select(pop, pop2, Fst, x, y, x1, y1)

# ---------- 5) 绘图 ----------
p <- ggplot() +
  geom_segment(data = dffst1,
               aes(x = x, y = y, xend = x1, yend = y1),
               size = 0.5, lty = "dashed", color = "grey") +
  geom_text_repel(data = dffst1,
                  aes(x = (x + x1) / 2, y = (y + y1) / 2,
                      label = sprintf("%.3f", Fst)),
                  size = 3) +
  geom_point(data = dfpi, aes(x = x, y = y, color = V1, size = V2),
             show.legend = FALSE) +
  xlim(-2.5, 2.5) + ylim(-2.5, 2.5) +
  theme_void() +
  geom_text(data = dfpi, aes(x = x, y = y, label = V1),
            vjust = -0.5, color = "grey0", size = 3) +
  geom_text(data = dfpi,
            aes(x = x, y = y,
                label = paste0(round(V2 * 1000, 2), "~x~", "10**-3")),
            vjust = 1, parse = TRUE, color = "grey0", size = 3) +
  scale_color_manual(values = color_mapping) +
  scale_size_continuous(range = c(5, 20))

ggsave(file.path(FIG_DIR, "fst_pi_circle.pdf"), p, width = 7, height = 7)
ggsave(file.path(FIG_DIR, "fst_pi_circle.png"), p, width = 7, height = 7, dpi = 300)
cat("图形写出：", file.path(FIG_DIR, "fst_pi_circle.pdf"), "和 .png\n", sep = "")
