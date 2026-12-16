WITH invoice_source_choice AS (

    SELECT
        invoice_no,
        CASE
            WHEN COUNTIF(source_sheet = 'Year 2010-2011') > 0
                THEN 'Year 2010-2011'
            ELSE 'Year 2009-2010'
        END AS selected_source_sheet
    FROM {{ ref('stg_retail') }}
    GROUP BY invoice_no

)

SELECT
    retail.*
FROM {{ ref('stg_retail') }} AS retail
INNER JOIN invoice_source_choice AS choice
    ON retail.invoice_no = choice.invoice_no
    AND retail.source_sheet = choice.selected_source_sheet