WITH invoice_sales AS (
    SELECT
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER AS sales_year,
        DATE_TRUNC('month', invoice_timestamp) AS sales_month,
        invoice_no,
        SUM(line_amount) AS invoice_revenue,
        SUM(quantity) AS units_purchased,
        COUNT(DISTINCT stock_code) AS distinct_products
    FROM fct_retail_transactions
    WHERE country = 'Netherlands'
      AND customer_id = 14646
      AND transaction_type = 'positive_sale'
      AND line_category = 'merchandise_candidate'
      AND quantity > 0
    GROUP BY 1, 2, 3
),

ranked_invoices AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY sales_year
            ORDER BY invoice_revenue DESC
        ) AS invoice_rank
    FROM invoice_sales
)

SELECT
    sales_year,
    COUNT(*) AS sales_invoice_count,
    COUNT(DISTINCT sales_month) AS active_months,
    ROUND(SUM(invoice_revenue), 2) AS gross_sales,
    ROUND(AVG(invoice_revenue), 2) AS average_invoice_revenue,
    ROUND(MEDIAN(invoice_revenue), 2) AS median_invoice_revenue,
    ROUND(MAX(invoice_revenue), 2) AS largest_invoice_revenue,
    ROUND(
        100.0 * SUM(
            CASE WHEN invoice_rank <= 5
                 THEN invoice_revenue ELSE 0 END
        ) / SUM(invoice_revenue),
        2
    ) AS top_5_invoice_share_pct,
    MAX(CASE WHEN invoice_rank = 1 THEN invoice_no END)
        AS largest_invoice_no,
    MAX(units_purchased) AS largest_invoice_units,
    ROUND(SUM(units_purchased), 0) AS total_units_purchased
FROM ranked_invoices
GROUP BY sales_year
ORDER BY sales_year;