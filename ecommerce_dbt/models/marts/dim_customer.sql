SELECT DISTINCT
    customer_id
FROM {{ ref('int_retail_enriched') }}
WHERE customer_id IS NOT NULL