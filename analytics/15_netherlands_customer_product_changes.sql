WITH product_year AS (
    SELECT
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,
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
      AND EXTRACT(YEAR FROM invoice_timestamp) IN (2010, 2011)
    GROUP BY 1, 2
),

comparison AS (
    SELECT
        stock_code,
        MAX(CASE WHEN sales_year = 2010
            THEN gross_sales END) AS sales_2010,
        MAX(CASE WHEN sales_year = 2011
            THEN gross_sales END) AS sales_2011,
        MAX(CASE WHEN sales_year = 2010
            THEN units_purchased END) AS units_2010,
        MAX(CASE WHEN sales_year = 2011
            THEN units_purchased END) AS units_2011,
        MAX(CASE WHEN sales_year = 2010
            THEN invoice_count END) AS invoices_2010,
        MAX(CASE WHEN sales_year = 2011
            THEN invoice_count END) AS invoices_2011,
        MAX(CASE WHEN sales_year = 2010
            THEN active_months END) AS months_2010,
        MAX(CASE WHEN sales_year = 2011
            THEN active_months END) AS months_2011
    FROM product_year
    GROUP BY stock_code
)

SELECT
    stock_code,
    ROUND(sales_2010, 2) AS sales_2010,
    ROUND(sales_2011, 2) AS sales_2011,
    ROUND(sales_2011 - sales_2010, 2) AS sales_change,
    CASE
        WHEN sales_2010 IS NULL THEN 'New in 2011'
        WHEN sales_2011 IS NULL THEN 'Not purchased in 2011'
        ELSE 'Purchased in both years'
    END AS purchase_pattern,
    invoices_2010,
    invoices_2011,
    months_2010,
    months_2011,
    ROUND(units_2010, 0) AS units_2010,
    ROUND(units_2011, 0) AS units_2011
FROM comparison
ORDER BY COALESCE(sales_2011, 0) DESC
LIMIT 40;