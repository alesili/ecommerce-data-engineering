SELECT
    "Invoice" AS invoice_no,
    TRIM("StockCode") AS stock_code,
    REGEXP_REPLACE(
        REGEXP_REPLACE(TRIM("Description"), ' +', ' ', 'g'),
        ' *, *',
        ', ',
        'g'
    ) AS description,
    "Quantity" AS quantity,
    "InvoiceDate" AS invoice_timestamp,
    "Price" AS unit_price,
    cast("Customer ID" as bigint) AS customer_id,
    "Country" AS country,
    "source_sheet" AS source_sheet

from {{ source('raw', 'retail_raw') }}