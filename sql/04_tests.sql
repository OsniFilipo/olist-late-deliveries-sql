-- Testes de qualidade: o processo para se algum falhar.
-- Data quality tests: the pipeline stops if any of them fails.
DO $$
DECLARE bad bigint;
BEGIN
  SELECT COUNT(*) - COUNT(DISTINCT order_id) INTO bad FROM raw.orders;
  IF bad <> 0 THEN RAISE EXCEPTION 'raw.orders: % repeated order_id', bad; END IF;

  SELECT COUNT(*) INTO bad FROM raw.order_items i LEFT JOIN raw.orders o USING (order_id) WHERE o.order_id IS NULL;
  IF bad <> 0 THEN RAISE EXCEPTION 'raw.order_items: % items without an order', bad; END IF;

  SELECT COUNT(*) INTO bad FROM raw.order_items i LEFT JOIN raw.sellers s USING (seller_id) WHERE s.seller_id IS NULL;
  IF bad <> 0 THEN RAISE EXCEPTION 'raw.order_items: % items without a seller', bad; END IF;

  SELECT COUNT(*) INTO bad FROM marts.deliveries WHERE actual_days < 0 OR promised_days < 0;
  IF bad <> 0 THEN RAISE EXCEPTION 'marts.deliveries: % rows with negative days', bad; END IF;

  SELECT COUNT(*) INTO bad FROM marts.deliveries WHERE review_score NOT BETWEEN 1 AND 5;
  IF bad <> 0 THEN RAISE EXCEPTION 'marts.deliveries: % invalid review scores', bad; END IF;

  SELECT COUNT(*) INTO bad FROM marts.deliveries WHERE answered_date < surveyed_date;
  IF bad <> 0 THEN RAISE EXCEPTION 'marts.deliveries: % reviews answered before the survey', bad; END IF;

  -- Nenhum pedido entregue pode sumir sem explicação.
  -- No delivered order may disappear without an explanation.
  SELECT (SELECT COUNT(*) FROM staging.orders WHERE order_status = 'delivered')
       - (SELECT COUNT(*) FROM marts.deliveries)
       - (SELECT COUNT(*) FROM staging.orders WHERE order_status = 'delivered' AND delivered_at IS NULL)
       - (SELECT COUNT(*) FROM staging.orders o JOIN staging.order_sellers s USING (order_id)
          WHERE o.order_status = 'delivered' AND o.delivered_at IS NOT NULL AND s.sellers > 1) INTO bad;
  IF bad <> 0 THEN RAISE EXCEPTION 'marts.deliveries: % orders lost without a reason', bad; END IF;

  RAISE NOTICE 'All data tests passed';
END $$;
