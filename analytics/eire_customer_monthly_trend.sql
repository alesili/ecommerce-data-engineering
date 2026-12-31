SELECT
    DATE_TRUNC('month', invoice_timestamp)::DATE AS sales_month,
    customer_id,
    COUNT(DISTINCT invoice_no) AS invoice_count,
    ROUND(SUM(line_amount), 2) AS gross_sales,
    ROUND(SUM(quantity), 0) AS units_purchased
FROM main.fct_retail_transactions
WHERE country = 'EIRE'
  AND customer_id IN (14156, 14911)
  AND line_category = 'merchandise_candidate'
  AND transaction_type = 'positive_sale'
  AND quantity > 0
  AND EXTRACT(YEAR FROM invoice_timestamp) = 2011
GROUP BY 1, 2
ORDER BY 1, 2;