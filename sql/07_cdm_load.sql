
-- Очистка витрины перед повторной загрузкой
TRUNCATE TABLE cdm.dm_sales_performance;


-- 1. Создание календаря по каждой кампании
WITH campaign_calendar AS (
    SELECT
        c.campaign_id,
        c.campaign_name,
        c.channel_id,
        ch.channel_name,
        c.start_dt,
        c.end_dt,
        c.budget,
        gs.report_dt
    FROM dds.dim_campaigns c
    JOIN dds.dim_channels ch
        ON c.channel_id = ch.channel_id
    CROSS JOIN LATERAL generate_series(
        c.start_dt,
        c.end_dt,
        INTERVAL '1 day'
    ) AS gs(report_dt)
),

-- 2. Определение первого завершённого заказа каждого клиента
first_orders AS (
    SELECT
        customer_id,
        order_id,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_dt, order_id
        ) AS rn
    FROM dds.fact_orders
    WHERE order_status = 'completed'
),

-- 3. Агрегация завершённых заказов
sales_agg AS (
    SELECT
        o.order_dt AS report_dt,
        o.campaign_id,
        COUNT(*) AS orders_count,
        COUNT(DISTINCT o.customer_id) AS customers_count,
        SUM(o.order_amount) AS order_amount,

        COUNT(DISTINCT CASE
            WHEN fo.rn = 1 THEN o.customer_id
        END) AS new_customers

    FROM dds.fact_orders o
    JOIN dds.dim_customers cu
        ON o.customer_id = cu.customer_id

    LEFT JOIN first_orders fo
        ON o.order_id = fo.order_id
       AND o.customer_id = fo.customer_id
       AND fo.rn = 1

    WHERE o.order_status = 'completed'

    GROUP BY
        o.order_dt,
        o.campaign_id
)

-- 4. Загрузка витрины
INSERT INTO cdm.dm_sales_performance (
    report_dt,
    campaign_id,
    campaign_name,
    channel_id,
    channel_name,
    orders_count,
    customers_count,
    order_amount,
    avg_order_amount,
    new_customers,
    campaign_budget,
    spend,
    revenue,
    roi
)
SELECT
    cc.report_dt,
    cc.campaign_id,
    cc.campaign_name,
    cc.channel_id,
    cc.channel_name,

    COALESCE(sa.orders_count, 0)::INTEGER,
    COALESCE(sa.customers_count, 0)::INTEGER,
    COALESCE(sa.order_amount, 0)::NUMERIC(18, 2),

    CASE
        WHEN COALESCE(sa.orders_count, 0) > 0
        THEN sa.order_amount / sa.orders_count
        ELSE 0
    END::NUMERIC(18, 2),

    COALESCE(sa.new_customers, 0)::INTEGER,

    cc.budget,

    (
        cc.budget /
        (cc.end_dt - cc.start_dt + 1)
    )::NUMERIC(18, 2) AS spend,

    COALESCE(sa.order_amount, 0)::NUMERIC(18, 2) AS revenue,

    CASE
        WHEN cc.budget > 0
        THEN (
            COALESCE(sa.order_amount, 0)
            - cc.budget / (cc.end_dt - cc.start_dt + 1)
        ) / (
            cc.budget / (cc.end_dt - cc.start_dt + 1)
        )
        ELSE NULL
    END::NUMERIC(12, 4) AS roi

FROM campaign_calendar cc
LEFT JOIN sales_agg sa
    ON cc.report_dt = sa.report_dt
   AND cc.campaign_id = sa.campaign_id;
