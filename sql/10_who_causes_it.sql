-- O atraso nasce no vendedor ou no transporte?
-- Does the delay start with the seller or with transport?
SELECT CASE WHEN seller_shipped_late THEN 'Seller shipped late' ELSE 'Seller shipped on time' END AS origin,
       COUNT(*)                                                              AS orders,
       COUNT(*) FILTER (WHERE is_late)                                       AS late_orders,
       ROUND(100 * AVG(is_late::int), 1)                                     AS late_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_late)
             / SUM(COUNT(*) FILTER (WHERE is_late)) OVER (), 1)              AS share_of_late_pct
FROM marts.deliveries
WHERE seller_shipped_late IS NOT NULL
GROUP BY 1
ORDER BY late_orders DESC;
