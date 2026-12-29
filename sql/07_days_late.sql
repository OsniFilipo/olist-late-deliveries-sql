-- Quantos dias de atraso o cliente tolera?
-- How many days late do customers tolerate?
SELECT CASE WHEN delivered_date - promised_date <= -8 THEN -8
            WHEN delivered_date - promised_date >= 15 THEN 15
            ELSE delivered_date - promised_date END                 AS days_after_promise,
       COUNT(*)                                                     AS reviews,
       ROUND(AVG(review_score), 2)                                  AS avg_score,
       ROUND(100 * AVG((review_score = 1)::int), 1)                 AS one_star_pct
FROM marts.deliveries
WHERE review_score IS NOT NULL
GROUP BY 1
ORDER BY 1;
