-- tests/03_restore_check.sql — сверка исходной и восстановленной базы (A12).
-- Выполняется в обеих базах, выводы сравниваются командой diff.
SET search_path TO service_center;

SELECT 'clients' AS table_name, COUNT(*) AS rows FROM clients
UNION ALL SELECT 'devices', COUNT(*) FROM devices
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'services', COUNT(*) FROM services
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;

SELECT conrelid::regclass AS table_name, conname, contype
FROM pg_constraint WHERE connamespace = 'service_center'::regnamespace ORDER BY conrelid::regclass::text, conname;

SELECT tablename, indexname FROM pg_indexes WHERE schemaname = 'service_center' ORDER BY 1, 2;

SELECT SUM(quantity * price_at_order) AS items_total_sum FROM order_items;
SELECT md5(string_agg(o::text, ';' ORDER BY o.order_id)) AS orders_md5 FROM orders AS o;

SELECT grantee, table_name, string_agg(privilege_type, ', ' ORDER BY privilege_type) AS privileges
FROM information_schema.role_table_grants
WHERE table_schema = 'service_center' AND grantee IN ('verdiev_operator', 'verdiev_observer')
GROUP BY grantee, table_name ORDER BY grantee, table_name;
