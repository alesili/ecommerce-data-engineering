WITH customer_year_sales AS (
    SELECT
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,
        customer_id,
        SUM(line_amount) AS gross_sales,
        COUNT(DISTINCT invoice_no) AS sales_invoice_count,
        COUNT(DISTINCT DATE_TRUNC('month', invoice_timestamp)) AS active_months,
        SUM(quantity) AS units_purchased
    FROM main.fct_retail_transactions
    WHERE country = 'Australia'
      AND customer_id IS NOT NULL
      AND line_category = 'merchandise_candidate'
      AND transaction_type = 'positive_sale'
      AND quantity > 0
      AND EXTRACT(YEAR FROM invoice_timestamp) IN (2010, 2011)
    GROUP BY 1, 2
),

ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY sales_year
            ORDER BY gross_sales DESC, customer_id
        ) AS customer_rank,
        SUM(gross_sales) OVER (
            PARTITION BY sales_year
        ) AS identified_market_sales
    FROM customer_year_sales
)

SELECT
    sales_year,
    customer_rank,
    customer_id,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(
        100.0 * gross_sales / NULLIF(identified_market_sales, 0),
        2
    ) AS revenue_share_pct,
    sales_invoice_count,
    active_months,
    ROUND(units_purchased, 0) AS units_purchased
FROM ranked
WHERE customer_rank <= 10
ORDER BY sales_year, customer_rank;