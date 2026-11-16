"""
Load the Online Retail II source dataset into DuckDB.

This module handles the initial data ingestion process.
"""

from pathlib import Path

import duckdb
from openpyxl import load_workbook


# Project paths

PROJECT_ROOT = Path(__file__).resolve().parents[2]

SOURCE_FILE = Path("/Users/alesia/Documents/online_retail_II.xlsx")

DATABASE_FILE = PROJECT_ROOT / "data" / "ecommerce.duckdb"


print("Project root:", PROJECT_ROOT)
print("Source file:", SOURCE_FILE)
print("Database file:", DATABASE_FILE)

print("Source exists:", SOURCE_FILE.is_file())


# Inspect worksheet headers

workbook = load_workbook(
    filename=SOURCE_FILE,
    read_only=True,
    data_only=True
)

for sheet in workbook.worksheets:
    print(f"\nWorksheet: {sheet.title}")

    rows = sheet.iter_rows(values_only=True)
    headers = next(rows)

    print("Columns:", headers)


    print("First 3 records:")

    for row in sheet.iter_rows(
        min_row=2,
        max_row=4,
        values_only=True
    ):
        print(row)

workbook.close()
