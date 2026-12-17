
-- Витрина ежедневной эффективности рекламных кампаний

CREATE TABLE IF NOT EXISTS cdm.dm_sales_performance (
    report_dt DATE NOT NULL,
    campaign_id INTEGER NOT NULL,
    campaign_name VARCHAR(150) NOT NULL,
    channel_id INTEGER NOT NULL,
    channel_name VARCHAR(100) NOT NULL,

    orders_count INTEGER NOT NULL DEFAULT 0,
    customers_count INTEGER NOT NULL DEFAULT 0,
    order_amount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    avg_order_amount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    new_customers INTEGER NOT NULL DEFAULT 0,

    campaign_budget NUMERIC(12, 2) NOT NULL,
    spend NUMERIC(18, 2) NOT NULL DEFAULT 0,
    revenue NUMERIC(18, 2) NOT NULL DEFAULT 0,
    roi NUMERIC(12, 4),

    load_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (report_dt, campaign_id)
)
DISTRIBUTED BY (campaign_id);
