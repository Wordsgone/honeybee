#!/usr/bin/env bash
# 群体结构分析总入口：只负责调用，具体实现见 pca.sh / admixture.sh / tree.sh
# 运行: cd PopGen/scripts/01structure && nohup bash structure.sh &
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for s in pca.sh admixture.sh tree.sh; do
    if [[ ! -f "${SCRIPT_DIR}/${s}" ]]; then
        echo "[ERROR] 缺少子脚本: ${SCRIPT_DIR}/${s}" >&2
        exit 1
    fi
done

echo ">>> [1/3] PCA        (pca.sh)"
bash "${SCRIPT_DIR}/pca.sh"

echo ">>> [2/3] ADMIXTURE  (admixture.sh)"
bash "${SCRIPT_DIR}/admixture.sh"

echo ">>> [3/3] 系统树     (tree.sh)"
bash "${SCRIPT_DIR}/tree.sh"

echo "全部完成: $(date)"
