-- O cliente pune a espera ou a promessa quebrada?
-- Compara pedidos com o MESMO tempo de entrega, no prazo e atrasados.
-- Do customers punish the wait or the broken promise?
-- Compares orders with the SAME delivery time, on time and late.
SELECT CASE WHEN actual_days <= 7  THEN '01-07'
            WHEN actual_days <= 14 THEN '08-14'
            WHEN actual_days <= 21 THEN '15-21'
            WHEN actual_days <= 28 THEN '22-28'
            WHEN actual_days <= 35 THEN '29-35'
            ELSE '36+' END                                                                      AS days_to_deliver,
       COUNT(*) FILTER (WHERE NOT is_late)                                                      AS on_time_reviews,
       COUNT(*) FILTER (WHERE is_late)                                                          AS late_reviews,
       ROUND(AVG(review_score) FILTER (WHERE NOT is_late), 2)                                   AS score_on_time,
       ROUND(AVG(review_score) FILTER (WHERE is_late), 2)                                       AS score_late,
       ROUND(100 * AVG((review_score = 1)::int) FILTER (WHERE NOT is_late), 1)                  AS one_star_pct_on_time,
       ROUND(100 * AVG((review_score = 1)::int) FILTER (WHERE is_late), 1)                      AS one_star_pct_late
FROM marts.deliveries
WHERE review_score IS NOT NULL
GROUP BY 1
ORDER BY 1;
