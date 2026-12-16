SELECT
    retail.*,
    invoices.transaction_type

FROM {{ ref('int_retail_source_overlap_resolved') }} AS retail

LEFT JOIN {{ ref('int_invoices_classified') }} AS invoices
    ON retail.invoice_no = invoices.invoice_no