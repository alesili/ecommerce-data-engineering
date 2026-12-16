WITH invoice_metrics AS (

    SELECT
        invoice_no,
        COUNTIF(quantity > 0) AS positive_line_count,
        COUNTIF(quantity < 0) AS negative_line_count

    FROM {{ ref('int_retail_source_overlap_resolved') }}

    GROUP BY invoice_no

)

SELECT
    invoice_no,
    positive_line_count,
    negative_line_count,

    CASE
        WHEN invoice_no LIKE 'C%' THEN 'credit_note'
        WHEN positive_line_count > 0
         AND negative_line_count > 0 THEN 'mixed_transaction'
        WHEN negative_line_count > 0 THEN 'non_credit_adjustment'
        ELSE 'positive_sale'
    END AS transaction_type

FROM invoice_metrics
