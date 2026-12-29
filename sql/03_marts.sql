-- Camada marts: tabela final de análise, uma linha por pedido entregue de um único vendedor.
-- Marts layer: final analysis table, one row per delivered, single-seller order.
DROP SCHEMA IF EXISTS marts CASCADE;
CREATE SCHEMA marts;

CREATE TABLE marts.deliveries AS
SELECT o.order_id,
       s.seller_id,
       se.seller_state,
       c.customer_state,
       se.seller_state || '-' || c.customer_state        AS route,
       o.purchased_at::date                              AS purchase_date,
       date_trunc('month', o.purchased_at)::date         AS purchase_month,
       o.delivered_at::date                              AS delivered_date,
       o.promised_date,
       o.promised_date - o.purchased_at::date            AS promised_days,
       o.delivered_at::date - o.purchased_at::date       AS actual_days,
       o.delivered_at::date > o.promised_date            AS is_late,
       o.shipped_at > s.shipping_limit_at                AS seller_shipped_late,
       s.items_value,
       s.freight_value,
       r.review_score,
       r.surveyed_date,
       r.answered_date
FROM staging.orders o
JOIN staging.order_sellers s USING (order_id)
JOIN raw.sellers   se ON se.seller_id  = s.seller_id
JOIN raw.customers c  ON c.customer_id = o.customer_id
LEFT JOIN staging.reviews r USING (order_id)
WHERE o.order_status = 'delivered'
  AND o.delivered_at IS NOT NULL
  AND s.sellers = 1;

ALTER TABLE marts.deliveries ADD PRIMARY KEY (order_id);
CREATE INDEX idx_deliveries_purchase_date ON marts.deliveries (purchase_date);
ANALYZE marts.deliveries;
