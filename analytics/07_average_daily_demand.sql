-- Business analysis: Average Daily Product Demand
--
-- Calculates average units sold per calendar day.
-- Includes positive merchandise sales only.
-- Uses the full dataset observation period,
-- including days with zero sales.

WITH observation_period AS (

    SELECT
        DATE_DIFF(
            'day',
            MIN(CAST(invoice_timestamp AS DATE)),
            MAX(CAST(invoice_timestamp AS DATE))
        ) + 1 AS total_days

    FROM main.fct_retail_transactions

),

product_demand AS (

    SELECT
        f.stock_code,
        p.representative_description,

        SUM(f.quantity) AS total_units_sold,

        COUNT(DISTINCT CAST(f.invoice_timestamp AS DATE))
            AS days_with_sales

    FROM main.fct_retail_transactions AS f

    LEFT JOIN main.dim_product AS p
        ON f.stock_code = p.stock_code

    WHERE f.line_category = 'merchandise_candidate'
      AND f.transaction_type = 'positive_sale'
      AND f.quantity > 0

    GROUP BY
        f.stock_code,
        p.representative_description

)

SELECT
    d.stock_code,
    d.representative_description,
    d.total_units_sold,
    o.total_days,
    d.days_with_sales,

    ROUND(
        d.total_units_sold::DOUBLE / o.total_days,
        2
    ) AS average_daily_demand,

    ROUND(
        d.total_units_sold::DOUBLE / d.days_with_sales,
        2
    ) AS average_units_per_sales_day

FROM product_demand AS d
CROSS JOIN observation_period AS o

ORDER BY average_daily_demand DESC

LIMIT 20;