WITH quality_metrics AS (

    SELECT
        COUNT(*) AS total_lines,
        COUNT(DISTINCT invoice_no) AS invoice_count,
        COUNT(DISTINCT customer_id) AS identified_customers,

        COUNT(*) FILTER (
            WHERE customer_id IS NULL
        ) AS missing_customer_id_lines,

        COUNT(*) FILTER (
            WHERE description IS NULL
        ) AS missing_description_lines,

        COUNT(*) FILTER (
            WHERE quantity < 0
        ) AS negative_quantity_lines,

        COUNT(*) FILTER (
            WHERE unit_price = 0
        ) AS zero_price_lines

    FROM {{ ref('fct_retail_transactions') }}

)

SELECT 'total_lines' AS metric_name,
       total_lines::DOUBLE AS metric_value,
       'rows' AS metric_unit
FROM quality_metrics

UNION ALL

SELECT 'invoice_count', invoice_count::DOUBLE, 'invoices'
FROM quality_metrics

UNION ALL

SELECT 'identified_customers', identified_customers::DOUBLE, 'customers'
FROM quality_metrics

UNION ALL

SELECT 'missing_customer_id_lines',
       missing_customer_id_lines::DOUBLE, 'rows'
FROM quality_metrics

UNION ALL

SELECT 'missing_customer_id_pct',
       ROUND(100.0 * missing_customer_id_lines / total_lines, 2),
       'percent'
FROM quality_metrics

UNION ALL

SELECT 'missing_description_lines',
       missing_description_lines::DOUBLE, 'rows'
FROM quality_metrics

UNION ALL

SELECT 'negative_quantity_lines',
       negative_quantity_lines::DOUBLE, 'rows'
FROM quality_metrics

UNION ALL

SELECT 'zero_price_lines',
       zero_price_lines::DOUBLE, 'rows'
FROM quality_metrics