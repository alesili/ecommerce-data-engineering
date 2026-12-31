WITH product_year AS (
    SELECT
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,
        stock_code,
        SUM(line_amount) AS gross_sales
    FROM fct_retail_transactions
    WHERE country = 'Netherlands'
      AND customer_id = 14646
      AND transaction_type = 'positive_sale'
      AND line_category = 'merchandise_candidate'
      AND quantity > 0
      AND EXTRACT(YEAR FROM invoice_timestamp) IN (2010, 2011)
    GROUP BY 1, 2
),

product_comparison AS (
    SELECT
        stock_code,
        SUM(CASE WHEN sales_year = 2010
            THEN gross_sales ELSE 0 END) AS sales_2010,
        SUM(CASE WHEN sales_year = 2011
            THEN gross_sales ELSE 0 END) AS sales_2011,
        COUNT(DISTINCT sales_year) AS years_purchased
    FROM product_year
    GROUP BY stock_code
),

classified AS (
    SELECT
        *,
        CASE
            WHEN years_purchased = 2 THEN 'Retained'
            WHEN sales_2010 = 0 THEN 'New in 2011'
            ELSE 'Not purchased in 2011'
        END AS portfolio_status
    FROM product_comparison
)

SELECT
    portfolio_status,
    COUNT(*) AS product_count,
    ROUND(SUM(sales_2010), 2) AS gross_sales_2010,
    ROUND(SUM(sales_2011), 2) AS gross_sales_2011,
    ROUND(SUM(sales_2011) - SUM(sales_2010), 2)
        AS sales_change
FROM classified
GROUP BY portfolio_status
ORDER BY product_count DESC;