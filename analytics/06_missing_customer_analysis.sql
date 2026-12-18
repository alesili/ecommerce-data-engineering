-- Data quality analysis: Missing customer IDs
--
-- Measures revenue and transaction volume associated
-- with missing customer identifiers.
-- Does not remove these transactions from revenue.

SELECT
    CASE
        WHEN customer_id IS NULL THEN 'Missing customer ID'
        ELSE 'Identified customer'
    END AS customer_status,

    COUNT(*) AS transaction_lines,
    COUNT(DISTINCT invoice_no) AS invoice_count,
    ROUND(SUM(line_amount), 2) AS net_revenue,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_lines

FROM main.fct_retail_transactions

WHERE line_category = 'merchandise_candidate'
  AND transaction_type IN (
      'positive_sale',
      'credit_note'
  )

GROUP BY 1
ORDER BY 1;