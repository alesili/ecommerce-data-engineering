WITH market_sales AS (
    SELECT
        country,
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,
        SUM(line_amount) AS total_gross_sales,
        SUM(
            CASE WHEN customer_id IS NULL
                 THEN line_amount ELSE 0 END
        ) AS unidentified_sales
    FROM main.fct_retail_transactions
    WHERE line_category = 'merchandise_candidate'
      AND transaction_type = 'positive_sale'
      AND quantity > 0
      AND EXTRACT(YEAR FROM invoice_timestamp) IN (2010, 2011)
    GROUP BY 1, 2
),

customer_sales AS (
    SELECT
        country,
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,
        customer_id,
        SUM(line_amount) AS gross_sales
    FROM main.fct_retail_transactions
    WHERE customer_id IS NOT NULL
      AND line_category = 'merchandise_candidate'
      AND transaction_type = 'positive_sale'
      AND quantity > 0
      AND EXTRACT(YEAR FROM invoice_timestamp) IN (2010, 2011)
    GROUP BY 1, 2, 3
),

ranked_customers AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY country, sales_year
            ORDER BY gross_sales DESC
        ) AS customer_rank,
        SUM(gross_sales) OVER (
            PARTITION BY country, sales_year
        ) AS identified_sales
    FROM customer_sales
),

customer_concentration AS (
    SELECT
        country,
        sales_year,
        COUNT(*) AS identified_customers,
        MAX(identified_sales) AS identified_gross_sales,
        MAX(
            CASE WHEN customer_rank = 1
                 THEN gross_sales END
        ) AS largest_customer_sales,
        MAX(
            CASE WHEN customer_rank = 1
                 THEN 100.0 * gross_sales
                      / NULLIF(identified_sales, 0)
            END
        ) AS top_customer_share_pct,
        100.0 * SUM(
            CASE WHEN customer_rank <= 5
                 THEN gross_sales ELSE 0 END
        ) / NULLIF(MAX(identified_sales), 0)
            AS top_five_share_pct
    FROM ranked_customers
    GROUP BY 1, 2
)

SELECT
    m.country,
    m.sales_year,
    ROUND(m.total_gross_sales, 2) AS total_gross_sales,
    c.identified_customers,
    ROUND(c.identified_gross_sales, 2) AS identified_gross_sales,
    ROUND(c.largest_customer_sales, 2) AS largest_customer_sales,
    ROUND(c.top_customer_share_pct, 2) AS top_customer_share_pct,
    ROUND(c.top_five_share_pct, 2) AS top_five_share_pct,
    ROUND(
        100.0 * m.unidentified_sales
        / NULLIF(m.total_gross_sales, 0),
        2
    ) AS unidentified_sales_share_pct
FROM market_sales m
JOIN customer_concentration c
    ON m.country = c.country
   AND m.sales_year = c.sales_year
WHERE m.total_gross_sales >= 10000
ORDER BY
    c.largest_customer_sales DESC;