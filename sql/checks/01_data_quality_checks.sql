
-- 1. ПРОВЕРКА ПОЛНОТЫ ЗАГРУЗКИ STG И DDS
SELECT 'customers' AS entity,
       (SELECT COUNT(*) FROM stg.customers) AS stg_count,
       (SELECT COUNT(*) FROM dds.dim_customers) AS dds_count;

SELECT 'channels' AS entity,
       (SELECT COUNT(*) FROM stg.channels) AS stg_count,
       (SELECT COUNT(*) FROM dds.dim_channels) AS dds_count;

SELECT 'campaigns' AS entity,
       (SELECT COUNT(*) FROM stg.campaigns) AS stg_count,
       (SELECT COUNT(*) FROM dds.dim_campaigns) AS dds_count;

SELECT 'orders' AS entity,
       (SELECT COUNT(*) FROM stg.orders) AS stg_count,
       (SELECT COUNT(*) FROM dds.fact_orders) AS dds_count;

SELECT 'order_items' AS entity,
       (SELECT COUNT(*) FROM stg.order_items) AS stg_count,
       (SELECT COUNT(*) FROM dds.fact_order_items) AS dds_count;

-- 2. ПРОВЕРКА NULL В КЛЮЧЕВЫХ ПОЛЯХ

SELECT
    'stg.customers' AS table_name,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)
        AS null_keys
FROM stg.customers

UNION ALL

SELECT
    'stg.orders',
    COUNT(*),
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)
FROM stg.orders

UNION ALL

SELECT
    'stg.campaigns',
    COUNT(*),
    SUM(CASE WHEN campaign_id IS NULL THEN 1 ELSE 0 END)
FROM stg.campaigns

UNION ALL

SELECT
    'stg.channels',
    COUNT(*),
    SUM(CASE WHEN channel_id IS NULL THEN 1 ELSE 0 END)
FROM stg.channels

UNION ALL

SELECT
    'stg.order_items',
    COUNT(*),
    SUM(CASE WHEN order_item_id IS NULL THEN 1 ELSE 0 END)
FROM stg.order_items;


-- 3. ПРОВЕРКА ДУБЛИКАТОВ ИДЕНТИФИКАТОРОВ В STG

SELECT customer_id, COUNT(*) AS duplicate_count
FROM stg.customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT channel_id, COUNT(*) AS duplicate_count
FROM stg.channels
GROUP BY channel_id
HAVING COUNT(*) > 1;

SELECT campaign_id, COUNT(*) AS duplicate_count
FROM stg.campaigns
GROUP BY campaign_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) AS duplicate_count
FROM stg.orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_item_id, COUNT(*) AS duplicate_count
FROM stg.order_items
GROUP BY order_item_id
HAVING COUNT(*) > 1;


-- 4. ПРОВЕРКА ДУБЛИКАТОВ В DDS

SELECT customer_id, COUNT(*) AS duplicate_count
FROM dds.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT channel_id, COUNT(*) AS duplicate_count
FROM dds.dim_channels
GROUP BY channel_id
HAVING COUNT(*) > 1;

SELECT campaign_id, COUNT(*) AS duplicate_count
FROM dds.dim_campaigns
GROUP BY campaign_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) AS duplicate_count
FROM dds.fact_orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_item_id, COUNT(*) AS duplicate_count
FROM dds.fact_order_items
GROUP BY order_item_id
HAVING COUNT(*) > 1;


-- 5. ПРОВЕРКА ЦЕЛОСТНОСТИ СВЯЗЕЙ В DDS

-- Заказы без соответствующего клиента
SELECT COUNT(*) AS orders_without_customer
FROM dds.fact_orders o
LEFT JOIN dds.dim_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- Заказы без соответствующей рекламной кампании
SELECT COUNT(*) AS orders_without_campaign
FROM dds.fact_orders o
LEFT JOIN dds.dim_campaigns c
    ON o.campaign_id = c.campaign_id
WHERE c.campaign_id IS NULL;


-- Кампании без соответствующего канала
SELECT COUNT(*) AS campaigns_without_channel
FROM dds.dim_campaigns c
LEFT JOIN dds.dim_channels ch
    ON c.channel_id = ch.channel_id
WHERE ch.channel_id IS NULL;


-- Товарные позиции без соответствующего заказа
SELECT COUNT(*) AS items_without_order
FROM dds.fact_order_items i
LEFT JOIN dds.fact_orders o
    ON i.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 6. ПРОВЕРКА СТАТУСОВ ЗАКАЗОВ

SELECT
    order_status,
    COUNT(*) AS orders_count
FROM dds.fact_orders
GROUP BY order_status
ORDER BY orders_count DESC;


-- Заказы с неизвестным или некорректным статусом
SELECT COUNT(*) AS invalid_status_count
FROM dds.fact_orders
WHERE order_status IS NULL
   OR order_status NOT IN (
       'completed',
       'cancelled',
       'returned'
   );


-- 7. ПРОВЕРКА УНИКАЛЬНОСТИ ЗАПИСЕЙ В CDM

SELECT
    report_dt,
    campaign_id,
    COUNT(*) AS duplicate_count
FROM cdm.dm_sales_performance
GROUP BY report_dt, campaign_id
HAVING COUNT(*) > 1;


-- 8. ПРОВЕРКА КОРРЕКТНОСТИ ПОКАЗАТЕЛЕЙ CDM

-- Отрицательные значения показателей
SELECT
    COUNT(*) AS invalid_metrics_count
FROM cdm.dm_sales_performance
WHERE orders_count < 0
   OR customers_count < 0
   OR new_customers < 0
   OR order_amount < 0
   OR spend < 0
   OR revenue < 0;


-- Проверка выручки по завершённым заказам
SELECT
    (SELECT SUM(order_amount)
     FROM dds.fact_orders
     WHERE order_status = 'completed')
        AS dds_revenue,

    (SELECT SUM(revenue)
     FROM cdm.dm_sales_performance)
        AS cdm_revenue;


-- Проверка количества завершённых заказов
SELECT
    (SELECT COUNT(*)
     FROM dds.fact_orders
     WHERE order_status = 'completed')
        AS dds_completed_orders,

    (SELECT SUM(orders_count)
     FROM cdm.dm_sales_performance)
        AS cdm_completed_orders;


-- 9. ПРОВЕРКА РАСЧЁТА НОВЫХ КЛИЕНТОВ

WITH first_orders AS (
    SELECT
        customer_id,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_dt, order_id
        ) AS rn
    FROM dds.fact_orders
    WHERE order_status = 'completed'
),

expected AS (
    SELECT COUNT(*) AS expected_new_customers
    FROM first_orders
    WHERE rn = 1
),

actual AS (
    SELECT SUM(new_customers) AS actual_new_customers
    FROM cdm.dm_sales_performance
)

SELECT
    expected.expected_new_customers,
    actual.actual_new_customers,
    expected.expected_new_customers
        - actual.actual_new_customers AS difference
FROM expected
CROSS JOIN actual;