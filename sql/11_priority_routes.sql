-- Onde agir primeiro: rotas com mais atrasos ACIMA do esperado.
-- As rotas são escolhidas com pedidos até fevereiro de 2018 e conferidas de março a agosto.
-- Where to act first: routes with the most late orders ABOVE expectation.
-- Routes are chosen with orders up to February 2018 and checked from March to August.
WITH base AS (
    SELECT route, is_late, purchase_date < DATE '2018-03-01' AS choosing
    FROM marts.deliveries
    WHERE purchase_date >= DATE '2017-09-01'
),
rates AS (
    SELECT route, choosing, COUNT(*) AS orders, SUM(is_late::int) AS late,
           SUM(is_late::int) - COUNT(*) * (SUM(SUM(is_late::int)) OVER (PARTITION BY choosing)
                           / SUM(COUNT(*)) OVER (PARTITION BY choosing)) AS excess_late
    FROM base
    GROUP BY route, choosing
),
ranked AS (
    SELECT *, RANK() OVER (ORDER BY excess_late DESC) AS priority
    FROM rates
    WHERE choosing
)
SELECT r.priority, r.route,
       r.orders                                      AS orders_before,
       ROUND(100.0 * r.late / r.orders, 1)           AS late_pct_before,
       ROUND(r.excess_late, 0)                       AS excess_before,
       c.orders                                      AS orders_after,
       ROUND(100.0 * c.late / c.orders, 1)           AS late_pct_after,
       ROUND(c.excess_late, 0)                       AS excess_after
FROM ranked r
JOIN rates c ON c.route = r.route AND NOT c.choosing
WHERE r.priority <= 10
ORDER BY r.priority;
