WITH date_spine AS (
    SELECT
        CAST(date_value AS DATE) AS date_day
    FROM generate_series(
        DATE '2009-12-01',
        DATE '2011-12-09',
        INTERVAL 1 DAY
    ) AS dates(date_value)
)

SELECT
    date_day,
    EXTRACT(YEAR FROM date_day) AS year,
    EXTRACT(QUARTER FROM date_day) AS quarter,
    EXTRACT(MONTH FROM date_day) AS month_number,
    MONTHNAME(date_day) AS month_name,
    EXTRACT(WEEK FROM date_day) AS week_number,
    EXTRACT(DAY FROM date_day) AS day_of_month,
    DAYNAME(date_day) AS day_name,
    EXTRACT(ISODOW FROM date_day) AS day_of_week
FROM date_spine