
-- Топ рекламных кампаний по ROI

SELECT
    campaign_id,
    campaign_name,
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
    campaign_id,
    campaign_name
ORDER BY roi DESC
LIMIT 10;
