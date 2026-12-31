WITH monthly_sales AS (
    SELECT
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,
        EXTRACT(MONTH FROM invoice_timestamp)::INTEGER AS sales_month,
        COUNT(DISTINCT invoice_no) AS invoice_count,
        SUM(line_amount) AS gross_sales,
        SUM(quantity) AS units_purchased
    FROM fct_retail_transactions
    WHERE country = 'Netherlands'
      AND customer_id = 14646
      AND transaction_type = 'positive_sale'
      AND line_category = 'merchandise_candidate'
      AND quantity > 0
    GROUP BY 1, 2
)

SELECT
    sales_year,
    sales_month,
    invoice_count,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(units_purchased, 0) AS units_purchased,
    ROUND(gross_sales / invoice_count, 2) AS average_invoice_value,
    ROUND(
        100.0 * gross_sales /
        SUM(gross_sales) OVER (PARTITION BY sales_year),
        2
    ) AS annual_sales_share_pct
FROM monthly_sales
ORDER BY sales_year, sales_month;