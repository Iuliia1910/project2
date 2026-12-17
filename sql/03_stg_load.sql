
-- Очистка STG перед повторной загрузкой
TRUNCATE TABLE stg.order_items;
TRUNCATE TABLE stg.orders;
TRUNCATE TABLE stg.campaigns;
TRUNCATE TABLE stg.channels;
TRUNCATE TABLE stg.customers;


-- 1. Клиенты: 100 записей
INSERT INTO stg.customers (
    customer_id,
    customer_name,
    signup_dt,
    region,
    customer_segment
)
SELECT
    id,
    'Customer ' || id,
    DATE '2024-01-01' + (id * 5),
    CASE
        WHEN id % 5 = 0 THEN 'Moscow'
        WHEN id % 5 = 1 THEN 'Saint Petersburg'
        WHEN id % 5 = 2 THEN 'Kazan'
        WHEN id % 5 = 3 THEN 'Novosibirsk'
        ELSE 'Yekaterinburg'
    END,
    CASE
        WHEN id % 3 = 0 THEN 'Premium'
        WHEN id % 3 = 1 THEN 'Standard'
        ELSE 'Basic'
    END
FROM generate_series(1, 100) AS id;


-- 2. Каналы: 4 записи
INSERT INTO stg.channels (
    channel_id,
    channel_name,
    channel_type
)
VALUES
    (1, 'Search', 'Paid'),
    (2, 'Social Media', 'Paid'),
    (3, 'Email', 'Owned'),
    (4, 'Display', 'Paid');


-- 3. Кампании: 10 записей
INSERT INTO stg.campaigns (
    campaign_id,
    campaign_name,
    channel_id,
    start_dt,
    end_dt,
    budget
)
SELECT
    id,
    'Campaign ' || id,
    ((id - 1) % 4) + 1,
    DATE '2025-01-01' + ((id - 1) * 10),
    DATE '2025-12-31',
    (50000 + id * 10000)::NUMERIC(12, 2)
FROM generate_series(1, 10) AS id;


-- 4. Товарные позиции: 4 позиции на каждый заказ
-- Всего 600 * 4 = 2400 записей
INSERT INTO stg.order_items (
    order_item_id,
    order_id,
    product_id,
    product_name,
    quantity,
    price
)
SELECT
    (o.order_id - 1) * 4 + item_number,
    o.order_id,
    ((o.order_id + item_number) % 20) + 1,
    'Product ' || (((o.order_id + item_number) % 20) + 1),
    (floor(random() * 5) + 1)::INTEGER,
    (floor(random() * 9000) + 1000)::NUMERIC(12, 2)
FROM generate_series(1, 600) AS o(order_id)
CROSS JOIN generate_series(1, 4) AS i(item_number);





-- 5. Заказы: 600 записей
-- Клиент и кампания назначаются детерминированно
-- Дата заказа находится в периоде активности кампании
-- и не раньше даты регистрации клиента

WITH item_totals AS (
    SELECT
        order_id,
        SUM(quantity * price)::NUMERIC(12, 2) AS order_amount
    FROM stg.order_items
    GROUP BY order_id
)
INSERT INTO stg.orders (
    order_id,
    order_dt,
    customer_id,
    campaign_id,
    order_amount,
    order_status
)
SELECT
    gs.order_id,
    GREATEST(c.start_dt, cu.signup_dt)
        + FLOOR(
            RANDOM() * (
                c.end_dt - GREATEST(c.start_dt, cu.signup_dt) + 1
            )
        )::INTEGER AS order_dt,
    cu.customer_id,
    c.campaign_id,
    it.order_amount,
    CASE
        WHEN gs.order_id % 20 < 15 THEN 'completed'
        WHEN gs.order_id % 20 < 18 THEN 'cancelled'
        ELSE 'returned'
    END AS order_status
FROM generate_series(1, 600) AS gs(order_id)
JOIN stg.customers cu
    ON cu.customer_id = ((gs.order_id - 1) % 100) + 1
JOIN stg.campaigns c
    ON c.campaign_id = ((gs.order_id - 1) % 10) + 1
JOIN item_totals it
    ON it.order_id = gs.order_id;
