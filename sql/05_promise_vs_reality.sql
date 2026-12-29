-- O prazo prometido tem folga? E a média conta a história toda?
-- Is the promised date padded? And does the average tell the whole story?
SELECT COUNT(*)                                                                   AS orders,
       ROUND(AVG(promised_days), 1)                                               AS avg_promised_days,
       ROUND(AVG(actual_days), 1)                                                 AS avg_actual_days,
       PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY actual_days)                  AS median_actual_days,
       PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY actual_days)                  AS p90_actual_days,
       PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY actual_days)                  AS p95_actual_days,
       COUNT(*) FILTER (WHERE is_late)                                            AS late_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_late) / COUNT(*), 1)               AS late_pct
FROM marts.deliveries;
