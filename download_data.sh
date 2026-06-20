#!/usr/bin/env bash
# Tải bộ dữ liệu Schreyer journal-entry từ repo nguồn GitiHubi/deepAI
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p data
BASE="https://raw.githubusercontent.com/GitiHubi/deepAI/master/data"
for f in fraud_dataset_v1.csv fraud_dataset_v2.csv; do
  echo "Đang tải $f ..."
  curl -L -o "data/$f" "$BASE/$f"
done
echo "Xong — dữ liệu nằm trong ./data/"
