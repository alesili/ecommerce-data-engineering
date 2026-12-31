WITH product_sales AS (
    SELECT
        stock_code,
        SUM(line_amount) AS gross_sales,
        SUM(quantity) AS units_purchased,
        COUNT(DISTINCT invoice_no) AS invoice_count,
        COUNT(DISTINCT DATE_TRUNC('month', invoice_timestamp))
            AS active_months
    FROM fct_retail_transactions
    WHERE country = 'Netherlands'
      AND customer_id = 14646
      AND transaction_type = 'positive_sale'
      AND line_category = 'merchandise_candidate'
      AND quantity > 0
      AND EXTRACT(YEAR FROM invoice_timestamp) = 2011
    GROUP BY stock_code
),

previous_products AS (
    SELECT DISTINCT stock_code
    FROM fct_retail_transactions
    WHERE country = 'Netherlands'
      AND customer_id = 14646
      AND transaction_type = 'positive_sale'
      AND line_category = 'merchandise_candidate'
      AND quantity > 0
      AND EXTRACT(YEAR FROM invoice_timestamp) = 2010
),

new_products AS (
    SELECT *
    FROM product_sales
    WHERE stock_code NOT IN (
        SELECT stock_code FROM previous_products
    )
),

ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            ORDER BY gross_sales DESC
        ) AS product_rank
    FROM new_products
)

SELECT
    product_rank,
    stock_code,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(
        100.0 * gross_sales /
        SUM(gross_sales) OVER (),
        2
    ) AS share_of_new_product_sales_pct,
    invoice_count,
    active_months,
    ROUND(units_purchased, 0) AS units_purchased
FROM ranked
ORDER BY product_rank
LIMIT 20;