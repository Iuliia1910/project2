-- Количество новых клиентов по рекламным кампаниям

WITH first_orders AS (
    SELECT
        customer_id,
        campaign_id,
        order_dt,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_dt, order_id
        ) AS rn
    FROM dds.fact_orders
    WHERE order_status = 'completed'
),

new_customers_by_campaign AS (
    SELECT
        campaign_id,
        COUNT(DISTINCT customer_id) AS new_customers
    FROM first_orders
    WHERE rn = 1
    GROUP BY campaign_id
),

campaign_metrics AS (
    SELECT
        campaign_id,
        campaign_name,
        SUM(customers_count) AS customer_days,
        SUM(orders_count) AS completed_orders,
        SUM(revenue) AS revenue
    FROM cdm.dm_sales_performance
    GROUP BY campaign_id, campaign_name
)

SELECT
    cm.campaign_id,
    cm.campaign_name,
    COALESCE(nc.new_customers, 0) AS new_customers,
    cm.customer_days,
    cm.completed_orders,
    cm.revenue
FROM campaign_metrics cm
LEFT JOIN new_customers_by_campaign nc
    ON cm.campaign_id = nc.campaign_id
ORDER BY new_customers DESC;
