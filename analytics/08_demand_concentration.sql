WITH daily_sales AS (

    SELECT
        stock_code,
        CAST(invoice_timestamp AS DATE) AS sales_date,
        SUM(quantity) AS daily_units

    FROM main.fct_retail_transactions

    WHERE line_category = 'merchandise_candidate'
      AND transaction_type = 'positive_sale'
      AND quantity > 0

    GROUP BY
        stock_code,
        CAST(invoice_timestamp AS DATE)

),

product_summary AS (

    SELECT
        stock_code,
        SUM(daily_units) AS total_units_sold,
        COUNT(*) AS days_with_sales,
        MAX(daily_units) AS max_daily_units,
        ARG_MAX(sales_date, daily_units) AS highest_sales_date

    FROM daily_sales
    GROUP BY stock_code

)

SELECT
    stock_code,
    total_units_sold,
    days_with_sales,
    highest_sales_date,
    max_daily_units,

    ROUND(
        100.0 * max_daily_units / total_units_sold,
        2
    ) AS biggest_day_share_pct

FROM product_summary

WHERE total_units_sold >= 1000

ORDER BY biggest_day_share_pct DESC

LIMIT 20;