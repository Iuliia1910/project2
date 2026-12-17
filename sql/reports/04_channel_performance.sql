
-- Эффективность рекламных каналов

SELECT
    channel_id,
    channel_name,
    COUNT(DISTINCT campaign_id) AS campaigns_count,
    SUM(orders_count) AS completed_orders,
    SUM(customers_count) AS customer_days,
    SUM(new_customers) AS new_customers,
    SUM(revenue) AS total_revenue,
    SUM(spend) AS total_spend,
    SUM(revenue) - SUM(spend) AS profit,
    CASE
        WHEN SUM(spend) > 0
        THEN (SUM(revenue) - SUM(spend)) / SUM(spend)
        ELSE NULL
    END AS roi
FROM cdm.dm_sales_performance
GROUP BY
    channel_id,
    channel_name
ORDER BY roi DESC;
