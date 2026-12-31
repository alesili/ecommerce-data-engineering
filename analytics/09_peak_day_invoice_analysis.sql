WITH daily_sales AS (

    SELECT
        stock_code,
        CAST(invoice_timestamp AS DATE) AS sales_date,
        SUM(quantity) AS daily_units

    FROM main.fct_retail_transactions

    WHERE line_category = 'merchandise_candidate'
      AND transaction_type = 'positive_sale'
      AND quantity > 0

    GROUP BY stock_code, CAST(invoice_timestamp AS DATE)

),

ranked_days AS (

    SELECT
        stock_code,
        sales_date,
        daily_units,
        ROW_NUMBER() OVER (
            PARTITION BY stock_code
            ORDER BY daily_units DESC
        ) AS day_rank

    FROM daily_sales

),

product_totals AS (

    SELECT
        stock_code,
        SUM(daily_units) AS total_units_sold
    FROM daily_sales
    GROUP BY stock_code

),

peak_days AS (

    SELECT
        d.stock_code,
        d.sales_date,
        d.daily_units,
        t.total_units_sold

    FROM ranked_days AS d

    JOIN product_totals AS t
        ON d.stock_code = t.stock_code

    WHERE d.day_rank = 1
      AND t.total_units_sold >= 1000
      AND 100.0 * d.daily_units / t.total_units_sold >= 90

),

invoice_sales AS (

    SELECT
        f.stock_code,
        f.invoice_no,
        f.customer_id,
        p.sales_date,
        SUM(f.quantity) AS invoice_units

    FROM main.fct_retail_transactions AS f

    JOIN peak_days AS p
        ON f.stock_code = p.stock_code
       AND CAST(f.invoice_timestamp AS DATE) = p.sales_date

    WHERE f.line_category = 'merchandise_candidate'
      AND f.transaction_type = 'positive_sale'
      AND f.quantity > 0

    GROUP BY
        f.stock_code,
        f.invoice_no,
        f.customer_id,
        p.sales_date

),

ranked_invoices AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY stock_code
            ORDER BY invoice_units DESC
        ) AS invoice_rank

    FROM invoice_sales

)

SELECT
    stock_code,
    sales_date,
    invoice_no,
    customer_id,
    invoice_units,
    invoice_rank

FROM ranked_invoices

WHERE invoice_rank <= 3

ORDER BY sales_date, stock_code, invoice_rank;