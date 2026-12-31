WITH customer_revenue AS (

    SELECT
        customer_id,
        SUM(line_amount) AS net_revenue

    FROM main.fct_retail_transactions

    WHERE customer_id IS NOT NULL
      AND line_category = 'merchandise_candidate'
      AND transaction_type IN ('positive_sale', 'credit_note')

    GROUP BY customer_id

),

total_revenue AS (

    SELECT
        SUM(net_revenue) AS total_net_revenue
    FROM customer_revenue

),

ranked_customers AS (

    SELECT
        customer_id,
        net_revenue,

        ROW_NUMBER() OVER (
            ORDER BY net_revenue DESC, customer_id
        ) AS customer_rank,

        SUM(net_revenue) OVER (
            ORDER BY net_revenue DESC, customer_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue

    FROM customer_revenue

)

SELECT
    r.customer_rank,
    r.customer_id,
    ROUND(r.net_revenue, 2) AS net_revenue,

    ROUND(
        100.0 * r.net_revenue / t.total_net_revenue,
        2
    ) AS revenue_share_pct,

    ROUND(
        100.0 * r.cumulative_revenue / t.total_net_revenue,
        2
    ) AS cumulative_revenue_share_pct

FROM ranked_customers r
CROSS JOIN total_revenue t

WHERE r.customer_rank <= 10

ORDER BY r.customer_rank;