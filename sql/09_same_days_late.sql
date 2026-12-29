-- Com o MESMO número de dias de atraso, quem respondeu sem o pacote dá nota menor?
-- Cada dia de atraso recebe o peso de quantos clientes responderam sem o pacote.
-- With the SAME number of days late, do customers without the package give lower scores?
-- Each day of delay is weighted by how many customers answered without the package.
WITH by_day AS (
    SELECT delivered_date - promised_date                                       AS days_late,
           COUNT(*)          FILTER (WHERE answered_date <  delivered_date)     AS n_before,
           COUNT(*)          FILTER (WHERE answered_date >= delivered_date)     AS n_after,
           AVG(review_score) FILTER (WHERE answered_date <  delivered_date)     AS score_before,
           AVG(review_score) FILTER (WHERE answered_date >= delivered_date)     AS score_after
    FROM marts.deliveries
    WHERE is_late AND review_score IS NOT NULL
    GROUP BY 1
)
SELECT days_late                                                AS sort_key,
       days_late::text                                          AS days_late,
       n_before, n_after,
       ROUND(score_before, 2)                                   AS score_before_package,
       ROUND(score_after, 2)                                    AS score_after_package
FROM by_day
WHERE days_late BETWEEN 1 AND 10
UNION ALL
SELECT 999, 'weighted total', SUM(n_before), SUM(n_after),
       ROUND(SUM(score_before * n_before) / SUM(n_before), 2),
       ROUND(SUM(score_after  * n_before) / SUM(n_before), 2)
FROM by_day
WHERE n_before > 0 AND n_after > 0
ORDER BY sort_key;
