
-- Количество новых клиентов по рекламным кампаниям

SELECT
    campaign_id,
    campaign_name,
    SUM(new_customers) AS new_customers,
    SUM(customers_count) AS customer_days,
    SUM(orders_count) AS completed_orders,
    SUM(revenue) AS revenue,
    CASE
        WHEN SUM(customers_count) > 0
        THEN SUM(new_customers)::NUMERIC
             / SUM(customers_count) * 100
        ELSE 0
    END AS new_customers_pct
FROM cdm.dm_sales_performance
GROUP BY
    campaign_id,
    campaign_name
ORDER BY new_customers DESC;
