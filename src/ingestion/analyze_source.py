 
from openpyxl import load_workbook
from collections import Counter

file_path = "/Users/alesia/Documents/online_retail_II.xlsx"

workbook = load_workbook(file_path, read_only=True)

for sheet in workbook.worksheets:
    print(f"\n{'=' * 50}")
    print(f"WORKSHEET: {sheet.title}")
    print("=" * 50)

    rows = sheet.iter_rows(values_only=True)
    headers = next(rows)

    missing_values = Counter()
    min_date = None
    max_date = None
    negative_quantities = 0
    negative_quantity_examples = []
    negative_without_c = 0
    negative_without_c_examples = []
    negative_prices = 0
    negative_without_c_descriptions = Counter()
    negative_without_c_zero_price = 0
    negative_without_c_nonzero_price = 0
    cancelled_invoices = 0
    sample_rows = []

    for row in rows:
        for column, value in zip(headers, row):
            if value is None or (
                isinstance(value, str) and not value.strip()
            ):
                missing_values[column] += 1


        invoice_date = row[4]

        if invoice_date is not None:
            if min_date is None or invoice_date < min_date:
                min_date = invoice_date
            if max_date is None or invoice_date > max_date:
                max_date = invoice_date

        quantity = row[3]
        price = row[5]

        if quantity is not None and quantity < 0:
            negative_quantities += 1

            if len(negative_quantity_examples) < 10:
                negative_quantity_examples.append(row)

            if not str(row[0]).startswith("C"):
                negative_without_c += 1

                description = row[2]
                negative_without_c_descriptions[description] += 1

                if price == 0:
                    negative_without_c_zero_price += 1
                elif price is not None:
                    negative_without_c_nonzero_price += 1

                if len(negative_without_c_examples) < 10:
                    negative_without_c_examples.append(row)

        if price is not None and price < 0:
            negative_prices += 1

        invoice = str(row[0])
        if invoice.startswith("C"):
            cancelled_invoices += 1

        if len(sample_rows) < 5:
            sample_rows.append(row)

    print("Date range:", min_date, "to", max_date)
    print("Missing values:", dict(missing_values))
    print("Negative quantities:", negative_quantities)
    print("Negative quantities without C:", negative_without_c)

    print("\nExamples without C:")
    for record in negative_without_c_examples:
        print(record)

    print("\nExamples of negative quantities:")
    for record in negative_quantity_examples:
        print(record)

    print("Negative prices:", negative_prices)
    print("Cancelled invoice rows:", cancelled_invoices)

    print("\nTop descriptions for negative quantities without C:")
    for description, count in negative_without_c_descriptions.most_common(15):
        print(description, ":", count)

    print("Zero-price rows:", negative_without_c_zero_price)
    print("Non-zero-price rows:", negative_without_c_nonzero_price)

    print("\nFirst five records:")
    for record in sample_rows:
        print(record)
 

workbook.close()
