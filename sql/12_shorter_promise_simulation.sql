-- Simulação: daria para prometer menos dias sem atrasar mais?
-- Todo mês, o prazo de cada rota vira um percentil do que ela levou nos 6 meses anteriores.
-- Só usa o que já se sabia no dia 1 do mês. Pedido ainda não entregue conta com os dias já esperados.
-- Rota com menos de 100 pedidos usa o estado do cliente e, se faltar, o país.
--
-- Simulation: could the company promise fewer days without more late orders?
-- Every month, each route's promise becomes a percentile of its previous 6 months.
-- It only uses what was known on day 1 of the month. Orders not yet delivered count the days waited so far.
-- Routes with fewer than 100 orders fall back to the customer's state, then to the country.
WITH months AS (
    SELECT generate_series(DATE '2017-07-01', DATE '2018-08-01', INTERVAL '1 month')::date AS month
),
history AS (
    SELECT m.month, d.route, d.customer_state,
           CASE WHEN d.delivered_date < m.month THEN d.actual_days
                ELSE m.month - d.purchase_date END AS known_days
    FROM months m
    JOIN marts.deliveries d
      ON d.purchase_date >= m.month - INTERVAL '6 months'
     AND d.purchase_date <  m.month - INTERVAL '30 days'
),
levels AS (SELECT UNNEST(ARRAY[0.88, 0.90, 0.91, 0.92, 0.95, 0.97]) AS pct),
rules AS (
    SELECT l.pct, h.month, h.customer_state, h.route,
           GROUPING(h.customer_state) + GROUPING(h.route) AS level,   -- 0 route, 1 state, 2 country
           COUNT(*) AS orders,
           CEIL(PERCENTILE_CONT(l.pct) WITHIN GROUP (ORDER BY h.known_days))::int AS promise
    FROM history h CROSS JOIN levels l
    GROUP BY GROUPING SETS ((l.pct, h.month, h.customer_state, h.route),
                            (l.pct, h.month, h.customer_state),
                            (l.pct, h.month))
),
simulated AS (
    SELECT c.pct, d.purchase_month, d.promised_days, d.actual_days, d.is_late,
           CASE WHEN r.orders >= 100 THEN r.promise
                WHEN s.orders >= 100 THEN s.promise
                ELSE c.promise END AS new_promise
    FROM marts.deliveries d
    JOIN rules c      ON c.level = 2 AND c.month = d.purchase_month
    LEFT JOIN rules s ON s.level = 1 AND s.month = c.month AND s.pct = c.pct AND s.customer_state = d.customer_state
    LEFT JOIN rules r ON r.level = 0 AND r.month = c.month AND r.pct = c.pct AND r.route = d.route
)
SELECT CASE WHEN purchase_month < DATE '2018-01-01' THEN '2017 Jul-Dec' ELSE '2018 Jan-Aug' END AS period,
       pct                                                      AS percentile,
       COUNT(*)                                                 AS orders,
       ROUND(AVG(promised_days), 1)                             AS real_promise_days,
       ROUND(AVG(new_promise), 1)                               AS new_promise_days,
       ROUND(100 * AVG(is_late::int), 1)                        AS real_late_pct,
       ROUND(100 * AVG((actual_days > new_promise)::int), 1)    AS new_late_pct
FROM simulated
GROUP BY 1, 2
ORDER BY 1, 2;
