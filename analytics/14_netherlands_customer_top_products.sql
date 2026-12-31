WITH product_sales AS (
    SELECT
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,
        stock_code,
        COUNT(DISTINCT invoice_no) AS invoice_count,
        COUNT(DISTINCT DATE_TRUNC('month', invoice_timestamp))
            AS active_months,
        SUM(line_amount) AS gross_sales,
        SUM(quantity) AS units_purchased
    FROM fct_retail_transactions
    WHERE country = 'Netherlands'
      AND customer_id = 14646
      AND transaction_type = 'positive_sale'
      AND line_category = 'merchandise_candidate'
      AND quantity > 0
    GROUP BY 1, 2
),

ranked_products AS (
    SELECT
        *,
        ROUND(
            100.0 * gross_sales /
            SUM(gross_sales) OVER (PARTITION BY sales_year),
            2
        ) AS sales_share_pct,
        ROW_NUMBER() OVER (
            PARTITION BY sales_year
            ORDER BY gross_sales DESC
        ) AS product_rank
    FROM product_sales
)

SELECT
    sales_year,
    product_rank,
    stock_code,
    invoice_count,
    active_months,
    ROUND(gross_sales, 2) AS gross_sales,
    sales_share_pct,
    ROUND(units_purchased, 0) AS units_purchased
FROM ranked_products
WHERE product_rank <= 15
ORDER BY sales_year, product_rank;