WITH product_sales AS (
    SELECT
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,
        stock_code,
        MAX(description) AS description,
        SUM(line_amount) AS gross_sales,
        SUM(quantity) AS units_purchased,
        COUNT(DISTINCT invoice_no) AS invoice_count
    FROM main.fct_retail_transactions
    WHERE country = 'Australia'
      AND customer_id = 12415
      AND line_category = 'merchandise_candidate'
      AND transaction_type = 'positive_sale'
      AND quantity > 0
      AND EXTRACT(YEAR FROM invoice_timestamp) IN (2010, 2011)
    GROUP BY 1, 2
),

ranked AS (
    SELECT
        *,
        SUM(gross_sales) OVER (
            PARTITION BY sales_year
        ) AS annual_sales,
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
    description,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(100.0 * gross_sales / NULLIF(annual_sales, 0), 2)
        AS revenue_share_pct,
    units_purchased,
    invoice_count
FROM ranked
WHERE product_rank <= 15
ORDER BY sales_year, product_rank;