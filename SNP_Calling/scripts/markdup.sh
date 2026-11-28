#!/usr/bin/env bash
# 自动生成于 2026-11-17 18:01:58
# 源目录: /home/July/honeybee/SNP_Calling/02alignment
set -euo pipefail

echo "开始: $(date)"


# car / SRR17188278
echo ">>> MarkDuplicates: SRR17188278"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188278.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188278.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188278.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# car / SRR17188279
echo ">>> MarkDuplicates: SRR17188279"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188279.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188279.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188279.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# car / SRR17188280
echo ">>> MarkDuplicates: SRR17188280"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188280.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188280.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188280.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# car / SRR17188281
echo ">>> MarkDuplicates: SRR17188281"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188281.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188281.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188281.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# car / SRR17188282
echo ">>> MarkDuplicates: SRR17188282"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188282.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188282.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/car/SRR17188282.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# cau / SRR17188269
echo ">>> MarkDuplicates: SRR17188269"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188269.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188269.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188269.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# cau / SRR17188270
echo ">>> MarkDuplicates: SRR17188270"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188270.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188270.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188270.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# cau / SRR17188271
echo ">>> MarkDuplicates: SRR17188271"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188271.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188271.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188271.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# cau / SRR17188272
echo ">>> MarkDuplicates: SRR17188272"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188272.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188272.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188272.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# cau / SRR17188273
echo ">>> MarkDuplicates: SRR17188273"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188273.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188273.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/cau/SRR17188273.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# lig / SRR17188289
echo ">>> MarkDuplicates: SRR17188289"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188289.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188289.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188289.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# lig / SRR17188290
echo ">>> MarkDuplicates: SRR17188290"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188290.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188290.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188290.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# lig / SRR17188291
echo ">>> MarkDuplicates: SRR17188291"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188291.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188291.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188291.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# lig / SRR17188292
echo ">>> MarkDuplicates: SRR17188292"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188292.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188292.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188292.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# lig / SRR17188293
echo ">>> MarkDuplicates: SRR17188293"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188293.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188293.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188293.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# lig / SRR17188294
echo ">>> MarkDuplicates: SRR17188294"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188294.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188294.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/lig/SRR17188294.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# scu / SRR10055110
echo ">>> MarkDuplicates: SRR10055110"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055110.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055110.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055110.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# scu / SRR10055111
echo ">>> MarkDuplicates: SRR10055111"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055111.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055111.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055111.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# scu / SRR10055112
echo ">>> MarkDuplicates: SRR10055112"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055112.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055112.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055112.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# scu / SRR10055113
echo ">>> MarkDuplicates: SRR10055113"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055113.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055113.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055113.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# scu / SRR10055114
echo ">>> MarkDuplicates: SRR10055114"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055114.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055114.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/scu/SRR10055114.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# sin / SRR2911292
echo ">>> MarkDuplicates: SRR2911292"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2911292.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2911292.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2911292.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# sin / SRR2912414
echo ">>> MarkDuplicates: SRR2912414"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912414.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912414.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912414.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# sin / SRR2912415
echo ">>> MarkDuplicates: SRR2912415"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912415.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912415.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912415.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

# sin / SRR2912416
echo ">>> MarkDuplicates: SRR2912416"
gatk MarkDuplicates \
    -I "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912416.sorted.bam" \
    -O "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912416.sorted.markdup.bam" \
    -M "/home/July/honeybee/SNP_Calling/02alignment/sin/SRR2912416.sorted.markdup.metrics.txt" \
    --CREATE_INDEX true

echo "完成: $(date)"
