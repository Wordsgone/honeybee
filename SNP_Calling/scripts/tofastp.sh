#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SRC_DIR="${PROJECT_ROOT}/00rawdata"
OUT="${SCRIPT_DIR}/fastp.sh"
THREAD=8

: > "$OUT"
echo "#!/usr/bin/env bash" >> "$OUT"
echo "set -euo pipefail" >> "$OUT"
echo "" >> "$OUT"
while IFS= read -r raw; do
    r1=$(realpath -s "$raw")
    base=$(basename "$r1" _1.fastq.gz)
    r2="${r1%_1.fastq.gz}_2.fastq.gz"

    [ -f "$r2" ] || { echo "[WARN] missing pair for $r1" >&2; continue; }

    subspecies=$(basename "$(dirname "$r1")")
    clean_dir="${PROJECT_ROOT}/01qc/$subspecies"
    mkdir -p "$clean_dir"                 # ← 生成阶段就建好

    o1="$clean_dir/${base}_1.clean.fastq.gz"
    o2="$clean_dir/${base}_2.clean.fastq.gz"
    log="$clean_dir/${base}.fastp.log"
    echo "fastp -i \"$r1\" -I \"$r2\" -o \"$o1\" -O \"$o2\" -w $THREAD -h /dev/null -j /dev/null 2> \"$log\"" >> "$OUT"
    done < <(find -L "$SRC_DIR" -type f -name "*_1.fastq.gz" | sort)

chmod +x "$OUT"
echo "generated: $OUT"
echo "commands: $(grep -c '^fastp' "$OUT" || true)"
