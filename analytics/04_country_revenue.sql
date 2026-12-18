-- Business analysis: Net Merchandise Revenue by Country
--
-- Aggregates merchandise revenue by customer country.
-- Includes positive sales and merchandise credit notes.
-- Retains transactions with missing customer IDs.

SELECT
    country,
    ROUND(SUM(line_amount), 2) AS net_revenue,
    COUNT(DISTINCT invoice_no) AS invoice_count,
    COUNT(DISTINCT customer_id) AS customer_count

FROM main.fct_retail_transactions

WHERE line_category = 'merchandise_candidate'
  AND transaction_type IN (
      'positive_sale',
      'credit_note'
  )

GROUP BY country

ORDER BY net_revenue DESC;