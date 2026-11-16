
from openpyxl import load_workbook

file_path = "/Users/alesia/Documents/online_retail_II.xlsx"

# Open the Excel workbook in read-only mode
workbook = load_workbook(file_path, read_only=True)

# Display worksheet names
print("Worksheets:", workbook.sheetnames)

# Inspect each worksheet
for sheet in workbook.worksheets:
    print(f"\nWorksheet: {sheet.title}")
    print("Rows:", sheet.max_row)
    print("Columns:", sheet.max_column)

    # Display column names
    headers = next(
        sheet.iter_rows(min_row=1, max_row=1, values_only=True)
    )
    print("Column names:", headers)

workbook.close()
