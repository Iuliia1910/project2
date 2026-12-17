
-- 1. Измерение клиентов
CREATE TABLE IF NOT EXISTS dds.dim_customers (
    customer_id INTEGER NOT NULL,
    customer_name VARCHAR(150) NOT NULL,
    signup_dt DATE NOT NULL,
    region VARCHAR(100),
    customer_segment VARCHAR(50),
    load_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    load_src VARCHAR(50) DEFAULT 'stg.customers',
    PRIMARY KEY (customer_id)
)
DISTRIBUTED BY (customer_id);


-- 2. Измерение каналов
CREATE TABLE IF NOT EXISTS dds.dim_channels (
    channel_id INTEGER NOT NULL,
    channel_name VARCHAR(100) NOT NULL,
    channel_type VARCHAR(50),
    load_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    load_src VARCHAR(50) DEFAULT 'stg.channels',
    PRIMARY KEY (channel_id)
)
DISTRIBUTED BY (channel_id);


-- 3. Измерение рекламных кампаний
CREATE TABLE IF NOT EXISTS dds.dim_campaigns (
    campaign_id INTEGER NOT NULL,
    campaign_name VARCHAR(150) NOT NULL,
    channel_id INTEGER NOT NULL,
    start_dt DATE NOT NULL,
    end_dt DATE NOT NULL,
    budget NUMERIC(12, 2) NOT NULL,
    load_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    load_src VARCHAR(50) DEFAULT 'stg.campaigns',
    PRIMARY KEY (campaign_id)
)
DISTRIBUTED BY (campaign_id);


-- 4. Факт заказов
CREATE TABLE IF NOT EXISTS dds.fact_orders (
    order_id INTEGER NOT NULL,
    order_dt DATE NOT NULL,
    customer_id INTEGER NOT NULL,
    campaign_id INTEGER NOT NULL,
    order_amount NUMERIC(12, 2) NOT NULL,
    order_status VARCHAR(30) NOT NULL,
    load_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    load_src VARCHAR(50) DEFAULT 'stg.orders',
    PRIMARY KEY (order_id, order_dt)
)
DISTRIBUTED BY (order_id)
PARTITION BY RANGE (order_dt)
(
    START (DATE '2025-01-01') INCLUSIVE
    END (DATE '2026-01-01') EXCLUSIVE
    EVERY (INTERVAL '1 month'),
    DEFAULT PARTITION other_orders
);


-- 5. Факт товарных позиций
CREATE TABLE IF NOT EXISTS dds.fact_order_items (
    order_item_id INTEGER NOT NULL,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    quantity INTEGER NOT NULL,
    price NUMERIC(12, 2) NOT NULL,
    load_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    load_src VARCHAR(50) DEFAULT 'stg.order_items',
    PRIMARY KEY (order_item_id, order_id)
)
DISTRIBUTED BY (order_id);
