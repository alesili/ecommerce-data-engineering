SELECT
    invoice_no,
    MIN(invoice_timestamp) AS invoice_date,
    COUNT(DISTINCT stock_code) AS distinct_products,
    COUNT(*) AS invoice_lines,
    ROUND(SUM(line_amount), 2) AS gross_sales,
    ROUND(SUM(quantity), 0) AS units_purchased
FROM main.fct_retail_transactions
WHERE country = 'Australia'
  AND customer_id = 12415
  AND line_category = 'merchandise_candidate'
  AND transaction_type = 'positive_sale'
  AND quantity > 0
  AND EXTRACT(YEAR FROM invoice_timestamp) = 2011
GROUP BY invoice_no
ORDER BY gross_sales DESC;