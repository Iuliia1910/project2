
-- Очистка DDS перед повторной загрузкой
TRUNCATE TABLE dds.fact_order_items;
TRUNCATE TABLE dds.fact_orders;
TRUNCATE TABLE dds.dim_campaigns;
TRUNCATE TABLE dds.dim_channels;
TRUNCATE TABLE dds.dim_customers;


-- 1. Загрузка измерения клиентов
INSERT INTO dds.dim_customers (
    customer_id,
    customer_name,
    signup_dt,
    region,
    customer_segment
)
SELECT
    customer_id,
    customer_name,
    signup_dt,
    region,
    customer_segment
FROM stg.customers;


-- 2. Загрузка измерения каналов
INSERT INTO dds.dim_channels (
    channel_id,
    channel_name,
    channel_type
)
SELECT
    channel_id,
    channel_name,
    channel_type
FROM stg.channels;


-- 3. Загрузка измерения кампаний
INSERT INTO dds.dim_campaigns (
    campaign_id,
    campaign_name,
    channel_id,
    start_dt,
    end_dt,
    budget
)
SELECT
    campaign_id,
    campaign_name,
    channel_id,
    start_dt,
    end_dt,
    budget
FROM stg.campaigns;


-- 4. Загрузка фактов заказов
INSERT INTO dds.fact_orders (
    order_id,
    order_dt,
    customer_id,
    campaign_id,
    order_amount,
    order_status
)
SELECT
    order_id,
    order_dt,
    customer_id,
    campaign_id,
    order_amount,
    order_status
FROM stg.orders;


-- 5. Загрузка товарных позиций заказов
INSERT INTO dds.fact_order_items (
    order_item_id,
    order_id,
    product_id,
    product_name,
    quantity,
    price
)
SELECT
    order_item_id,
    order_id,
    product_id,
    product_name,
    quantity,
    price
FROM stg.order_items;
