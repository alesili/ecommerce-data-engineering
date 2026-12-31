-- Business analysis: Customer Concentration by Country and Year
--
-- Measures customer dependency using gross positive
-- merchandise sales, excluding credit notes.
--
-- Also measures the share of sales with missing customer IDs.

WITH customer_sales AS (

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

    GROUP BY
        country,
        sales_year,
        customer_id

),

ranked_customers AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY country, sales_year
            ORDER BY gross_sales DESC, customer_id
        ) AS customer_rank

    FROM customer_sales

),

market_sales AS (

    SELECT
        country,
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,

        SUM(line_amount) AS total_gross_sales,

        SUM(
            CASE
                WHEN customer_id IS NULL
                THEN line_amount
                ELSE 0
            END
        ) AS unidentified_gross_sales

    FROM main.fct_retail_transactions

    WHERE line_category = 'merchandise_candidate'
      AND transaction_type = 'positive_sale'
      AND quantity > 0

    GROUP BY
        country,
        sales_year

),

concentration AS (

    SELECT
        country,
        sales_year,
        COUNT(*) AS identified_customers,
        SUM(gross_sales) AS identified_gross_sales,

        SUM(
            CASE
                WHEN customer_rank = 1
                THEN gross_sales
                ELSE 0
            END
        ) AS top_customer_sales,

        SUM(
            CASE
                WHEN customer_rank <= 5
                THEN gross_sales
                ELSE 0
            END
        ) AS top_five_sales

    FROM ranked_customers

    GROUP BY
        country,
        sales_year

)

SELECT
    c.country,
    c.sales_year,
    c.identified_customers,

    ROUND(c.identified_gross_sales, 2)
        AS identified_gross_sales,

    ROUND(
        100.0 * c.top_customer_sales
        / NULLIF(c.identified_gross_sales, 0),
        2
    ) AS top_customer_share_pct,

    ROUND(
        100.0 * c.top_five_sales
        / NULLIF(c.identified_gross_sales, 0),
        2
    ) AS top_five_share_pct,

    ROUND(
        100.0 * m.unidentified_gross_sales
        / NULLIF(m.total_gross_sales, 0),
        2
    ) AS missing_customer_sales_share_pct

FROM concentration AS c

JOIN market_sales AS m
    ON c.country = m.country
   AND c.sales_year = m.sales_year

ORDER BY
    c.country,
    c.sales_year;