
-- Обновление статистики STG
ANALYZE stg.customers;
ANALYZE stg.channels;
ANALYZE stg.campaigns;
ANALYZE stg.order_items;
ANALYZE ROOTPARTITION stg.orders;

-- Обновление статистики DDS
ANALYZE dds.dim_customers;
ANALYZE dds.dim_channels;
ANALYZE dds.dim_campaigns;
ANALYZE dds.fact_order_items;
ANALYZE ROOTPARTITION dds.fact_orders;

-- Обновление статистики CDM
ANALYZE cdm.dm_sales_performance;
