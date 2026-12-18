-- Business analysis: Top 10 customers by net merchandise revenue
--
-- Aggregates revenue by identified customer.
-- Excludes missing customer IDs because individual
-- customer spending requires a known customer identity.

SELECT
    customer_id,
    ROUND(SUM(line_amount), 2) AS net_revenue,
    COUNT(DISTINCT invoice_no) AS invoice_count

FROM main.fct_retail_transactions

WHERE line_category = 'merchandise_candidate'
  AND transaction_type IN (
      'positive_sale',
      'credit_note'
  )
  AND customer_id IS NOT NULL

GROUP BY customer_id

ORDER BY net_revenue DESC

LIMIT 10;