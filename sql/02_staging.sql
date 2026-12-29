-- Camada staging: tipos corretos, uma linha por pedido em cada tabela.
-- Staging layer: proper types, one row per order in each table.
DROP SCHEMA IF EXISTS staging CASCADE;
CREATE SCHEMA staging;

CREATE TABLE staging.orders AS
SELECT order_id,
       customer_id,
       order_status,
       order_purchase_timestamp::timestamp      AS purchased_at,
       order_delivered_carrier_date::timestamp  AS shipped_at,
       order_delivered_customer_date::timestamp AS delivered_at,
       order_estimated_delivery_date::date      AS promised_date
FROM raw.orders;
ALTER TABLE staging.orders ADD PRIMARY KEY (order_id);

-- Um pedido pode ter vários itens e vendedores. Resumimos para uma linha por pedido.
-- An order may have several items and sellers. Summarized to one row per order.
CREATE TABLE staging.order_sellers AS
SELECT order_id,
       MIN(seller_id)                       AS seller_id,
       COUNT(DISTINCT seller_id)            AS sellers,
       MAX(shipping_limit_date::timestamp)  AS shipping_limit_at,
       SUM(price::numeric)                  AS items_value,
       SUM(freight_value::numeric)          AS freight_value
FROM raw.order_items
GROUP BY order_id;
ALTER TABLE staging.order_sellers ADD PRIMARY KEY (order_id);

-- Alguns pedidos têm mais de uma avaliação. Fica a mais recente.
-- Some orders have more than one review. The latest one is kept.
CREATE TABLE staging.reviews AS
SELECT order_id, review_score, surveyed_date, answered_date
FROM (
    SELECT order_id,
           review_score::int                          AS review_score,
           review_creation_date::timestamp::date      AS surveyed_date,
           review_answer_timestamp::timestamp::date   AS answered_date,
           ROW_NUMBER() OVER (PARTITION BY order_id
                              ORDER BY review_answer_timestamp::timestamp DESC, review_id) AS rn
    FROM raw.order_reviews
) r
WHERE rn = 1;
ALTER TABLE staging.reviews ADD PRIMARY KEY (order_id);
