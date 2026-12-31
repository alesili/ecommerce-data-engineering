SELECT
    DATE_TRUNC('month', invoice_timestamp)::DATE AS sales_month,
    COUNT(DISTINCT invoice_no) AS invoice_count,
    ROUND(SUM(line_amount), 2) AS gross_sales,
    ROUND(
        SUM(line_amount) / NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS average_invoice_value,
    ROUND(SUM(quantity), 0) AS units_purchased
FROM main.fct_retail_transactions
WHERE country = 'Australia'
  AND customer_id = 12415
  AND line_category = 'merchandise_candidate'
  AND transaction_type = 'positive_sale'
  AND quantity > 0
  AND EXTRACT(YEAR FROM invoice_timestamp) = 2011
GROUP BY 1
ORDER BY 1;