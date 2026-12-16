WITH product_descriptions AS (
    SELECT
        stock_code,
        description,
        COUNT(*) AS description_count
    FROM {{ ref('int_retail_enriched') }}
    WHERE description IS NOT NULL
    GROUP BY
        stock_code,
        description
),

ranked_descriptions AS (
    SELECT
        stock_code,
        description,
        description_count,
        ROW_NUMBER() OVER (
            PARTITION BY stock_code
            ORDER BY
                description_count DESC,
                description
        ) AS description_rank
    FROM product_descriptions
)

SELECT
    retail.stock_code,
    descriptions.description AS representative_description
FROM (
    SELECT DISTINCT stock_code
    FROM {{ ref('int_retail_enriched') }}
) AS retail
LEFT JOIN ranked_descriptions AS descriptions
    ON retail.stock_code = descriptions.stock_code
    AND descriptions.description_rank = 1