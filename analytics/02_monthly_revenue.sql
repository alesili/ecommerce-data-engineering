-- Business analysis: Monthly Net Merchandise Revenue
--
-- Groups merchandise revenue by month.
-- Includes positive sales and merchandise credit notes.
-- Excludes non-merchandise adjustments and charges.

SELECT
    DATE_TRUNC('month', invoice_timestamp) AS sales_month,
    ROUND(SUM(line_amount), 2) AS net_merchandise_revenue,
    COUNT(*) AS transaction_lines,
    COUNT(DISTINCT invoice_no) AS invoice_count

FROM main.fct_retail_transactions

WHERE line_category = 'merchandise_candidate'
  AND transaction_type IN (
      'positive_sale',
      'credit_note'
  )

GROUP BY 1
ORDER BY 1;