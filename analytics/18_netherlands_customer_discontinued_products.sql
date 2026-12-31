WITH product_sales_2010 AS (
    SELECT
        stock_code,
        SUM(line_amount) AS gross_sales_2010,
        SUM(quantity) AS units_purchased_2010,
        COUNT(DISTINCT invoice_no) AS invoice_count_2010,
        COUNT(DISTINCT DATE_TRUNC('month', invoice_timestamp))
            AS active_months_2010
    FROM fct_retail_transactions
    WHERE country = 'Netherlands'
      AND customer_id = 14646
      AND transaction_type = 'positive_sale'
      AND line_category = 'merchandise_candidate'
      AND quantity > 0
      AND EXTRACT(YEAR FROM invoice_timestamp) = 2010
    GROUP BY stock_code
),

product_sales_2011 AS (
    SELECT DISTINCT stock_code
    FROM fct_retail_transactions
    WHERE country = 'Netherlands'
      AND customer_id = 14646
      AND transaction_type = 'positive_sale'
      AND line_category = 'merchandise_candidate'
      AND quantity > 0
      AND EXTRACT(YEAR FROM invoice_timestamp) = 2011
),

discontinued AS (
    SELECT
        p.stock_code,
        d.representative_description,
        p.gross_sales_2010,
        p.units_purchased_2010,
        p.invoice_count_2010,
        p.active_months_2010
    FROM product_sales_2010 p
    LEFT JOIN product_sales_2011 y
        ON p.stock_code = y.stock_code
    LEFT JOIN dim_product d
        ON p.stock_code = d.stock_code
    WHERE y.stock_code IS NULL
)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY gross_sales_2010 DESC
    ) AS product_rank,
    stock_code,
    representative_description,
    ROUND(gross_sales_2010, 2) AS gross_sales_2010,
    ROUND(
        100.0 * gross_sales_2010 /
        SUM(gross_sales_2010) OVER (),
        2
    ) AS share_of_discontinued_sales_pct,
    invoice_count_2010,
    active_months_2010,
    ROUND(units_purchased_2010, 0) AS units_purchased_2010
FROM discontinued
ORDER BY gross_sales_2010 DESC
LIMIT 20;