#!/bin/sh

set -eu

PROJECT_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
RAW_DIR="$PROJECT_ROOT/data/raw"
ZIP_FILE="/tmp/online_retail_ii.zip"
SOURCE_FILE="$RAW_DIR/online_retail_II.xlsx"

echo "Starting complete data pipeline..."

# 1. Download and extract the source dataset
mkdir -p "$RAW_DIR"

python - "$ZIP_FILE" "$SOURCE_FILE" <<'PY'
import shutil
import sys
import urllib.request
import zipfile
from pathlib import Path

url = "https://archive.ics.uci.edu/static/public/502/online+retail+ii.zip"
archive = Path(sys.argv[1])
destination = Path(sys.argv[2])

print("Downloading Online Retail II dataset...")
urllib.request.urlretrieve(url, archive)

with zipfile.ZipFile(archive) as zip_file:
    files = [
        name for name in zip_file.namelist()
        if name.lower().endswith(".xlsx")
    ]

    if len(files) != 1:
        raise RuntimeError(f"Expected one Excel file, found: {files}")

    with zip_file.open(files[0]) as source:
        with destination.open("wb") as target:
            shutil.copyfileobj(source, target)

archive.unlink()

print(f"Dataset extracted to: {destination}")
PY

# 2. Run Python ingestion
echo "Running Python ingestion..."
python "$PROJECT_ROOT/src/ingestion/load_data.py"

# 3. Run dbt transformations and tests
echo "Running dbt build..."
cd "$PROJECT_ROOT/ecommerce_dbt"
dbt build

echo "Complete data pipeline finished successfully."