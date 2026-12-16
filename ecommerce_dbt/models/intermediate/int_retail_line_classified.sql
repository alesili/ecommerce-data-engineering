SELECT
    retail.*,

    CASE
        WHEN stock_code IN ('POST', 'DOT')
            THEN 'shipping_charge'

        WHEN stock_code IN ('C2', '23444')
            THEN 'carriage_charge'

        WHEN stock_code = '23574'
            THEN 'packing_charge'

        WHEN stock_code = 'D'
            THEN 'discount_adjustment'

        WHEN stock_code = 'BANK CHARGES'
            THEN 'bank_charge'

        WHEN stock_code = 'AMAZONFEE'
            THEN 'marketplace_fee'

        WHEN stock_code = 'B'
            THEN 'bad_debt_adjustment'

        WHEN stock_code IN ('ADJUST', 'ADJUST2')
            THEN 'manual_adjustment'

        WHEN stock_code = 'M'
            THEN 'manual_adjustment'

        ELSE 'merchandise_candidate'
    END AS line_category

FROM {{ ref('int_retail_enriched') }} AS retail