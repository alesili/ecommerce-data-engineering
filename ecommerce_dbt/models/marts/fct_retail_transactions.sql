SELECT
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_timestamp,
    unit_price,
    customer_id,
    country,
    source_sheet,
    transaction_type,
    quantity * unit_price AS line_amount,
    line_category

FROM {{ ref('int_retail_line_classified') }}