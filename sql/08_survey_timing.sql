-- A pesquisa chega e é respondida antes ou depois do pacote?
-- Is the survey sent and answered before or after the package arrives?
SELECT CASE WHEN is_late THEN 'Late' ELSE 'On time' END                                          AS delivery,
       COUNT(*)                                                                                  AS reviews,
       ROUND(100 * AVG((surveyed_date < delivered_date)::int), 1)                                AS surveyed_before_package_pct,
       ROUND(100 * AVG((answered_date < delivered_date)::int), 1)                                AS answered_before_package_pct,
       ROUND(AVG(review_score) FILTER (WHERE answered_date <  delivered_date), 2)                AS score_answered_before,
       ROUND(AVG(review_score) FILTER (WHERE answered_date >= delivered_date), 2)                AS score_answered_after
FROM marts.deliveries
WHERE review_score IS NOT NULL
GROUP BY 1
ORDER BY 1;
