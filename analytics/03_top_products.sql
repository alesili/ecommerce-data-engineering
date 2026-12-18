-- Business analysis: Top 10 products by net merchandise revenue
--
-- Uses the curated product description from dim_product.
-- Includes positive sales and merchandise credit notes.

SELECT
    f.stock_code,
    p.representative_description,
    ROUND(SUM(f.line_amount), 2) AS net_revenue,
    SUM(f.quantity) AS net_quantity_sold

FROM main.fct_retail_transactions AS f

LEFT JOIN main.dim_product AS p
    ON f.stock_code = p.stock_code

WHERE f.line_category = 'merchandise_candidate'
  AND f.transaction_type IN (
      'positive_sale',
      'credit_note'
  )

GROUP BY
    f.stock_code,
    p.representative_description

ORDER BY
    net_revenue DESC,
    f.stock_code

LIMIT 10;