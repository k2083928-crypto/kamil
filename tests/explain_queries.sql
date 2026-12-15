-- tests/explain_queries.sql — замер планов двух запросов (A09).
-- Запускается до 07_indexes.sql (→ evidence/plans_before.txt) и после (→ evidence/plans_after.txt)
-- на одних и тех же данных. Настройки планировщика не меняются.
SET search_path TO service_center;
ANALYZE orders, order_items;

SELECT indexname FROM pg_indexes WHERE schemaname = 'service_center' AND indexname LIKE 'idx\_%' ORDER BY 1;

-- План №1 — Q01: активные заказы за ноябрь 2026 с сортировкой по дате (индекс I03)
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, device_id, employee_id, receive_date, status
FROM orders
WHERE status IN ('accepted', 'in_progress')
  AND receive_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
ORDER BY receive_date, order_id;

SELECT COUNT(*) AS rows_q1, md5(string_agg(t::text, ';' ORDER BY t.receive_date, t.order_id)) AS checksum_q1
FROM (SELECT order_id, device_id, employee_id, receive_date, status FROM orders
      WHERE status IN ('accepted', 'in_progress')
        AND receive_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30') AS t;

-- План №2 — Q05 за период: стоимость заказов 01.03.2025–07.03.2025 (индексы I02, I01)
EXPLAIN (ANALYZE, BUFFERS)
SELECT o.order_id, o.receive_date, SUM(oi.quantity * oi.price_at_order) AS total_cost
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.receive_date BETWEEN DATE '2025-03-01' AND DATE '2025-03-07'
GROUP BY o.order_id, o.receive_date
ORDER BY o.receive_date, o.order_id;

SELECT COUNT(*) AS rows_q2, md5(string_agg(t::text, ';' ORDER BY t.receive_date, t.order_id)) AS checksum_q2
FROM (SELECT o.order_id, o.receive_date, SUM(oi.quantity * oi.price_at_order) AS total_cost
      FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
      WHERE o.receive_date BETWEEN DATE '2025-03-01' AND DATE '2025-03-07'
      GROUP BY o.order_id, o.receive_date) AS t;
