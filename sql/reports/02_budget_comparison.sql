
-- Сравнение фактических расходов с бюджетом кампаний

SELECT
    campaign_id,
    campaign_name,
    MAX(campaign_budget) AS campaign_budget,
    SUM(spend) AS actual_spend,
    MAX(campaign_budget) - SUM(spend) AS remaining_budget,
    CASE
        WHEN MAX(campaign_budget) > 0
        THEN SUM(spend) / MAX(campaign_budget) * 100
        ELSE NULL
    END AS budget_utilization_pct
FROM cdm.dm_sales_performance
GROUP BY
    campaign_id,
    campaign_name
ORDER BY budget_utilization_pct DESC;
