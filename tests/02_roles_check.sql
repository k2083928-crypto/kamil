-- tests/02_roles_check.sql — проверка прав ролей (A10, A11)
-- Запускать отдельными подключениями под каждой ролью:
--   psql ... -U verdiev_operator -d verdiev_service_center -f tests/02_roles_check.sql
--   psql ... -U verdiev_observer -d verdiev_service_center -f tests/02_roles_check.sql
SET search_path TO service_center;

SELECT current_user, session_user;

-- Права PUBLIC (ожидается f во всех столбцах)
SELECT has_database_privilege('public', 'verdiev_service_center', 'CONNECT') AS public_connect,
       has_database_privilege('public', 'verdiev_service_center', 'TEMPORARY') AS public_temp,
       has_schema_privilege('public', 'service_center', 'USAGE') AS public_usage,
       has_table_privilege('public', 'service_center.orders', 'SELECT') AS public_select_orders;

-- Сводка прав текущей роли на таблицы
SELECT c.relname AS table_name,
       has_table_privilege(c.oid, 'SELECT') AS sel,
       has_table_privilege(c.oid, 'INSERT') AS ins,
       has_table_privilege(c.oid, 'UPDATE') AS upd,
       has_table_privilege(c.oid, 'DELETE') AS del,
       pg_get_userbyid(c.relowner) AS owner
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'service_center' AND c.relkind = 'r'
ORDER BY c.relname;

-- Разрешённое чтение (обе роли)
SELECT COUNT(*) AS orders_visible FROM orders;
SELECT COUNT(*) AS clients_visible FROM clients;

-- Разрешённые изменения (оператор — успех, наблюдатель — отказ)
BEGIN;
INSERT INTO orders (device_id, employee_id, planned_completion_date, status)
VALUES (1, 1, CURRENT_DATE + 5, 'accepted') RETURNING order_id, status;
ROLLBACK;

BEGIN;
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
VALUES (50, 4, 1, 1500.00) RETURNING order_item_id, order_id;
ROLLBACK;

BEGIN;
UPDATE orders SET status = 'in_progress' WHERE order_id = 50 RETURNING order_id, status;
ROLLBACK;

BEGIN;
UPDATE order_items SET quantity = quantity + 1 WHERE order_item_id = 1 RETURNING order_item_id, quantity;
ROLLBACK;

-- Запрещённые операции (отказ для обеих ролей)
DELETE FROM order_items WHERE order_item_id = 1;
DELETE FROM orders WHERE order_id = 1;
TRUNCATE order_items;
INSERT INTO clients (full_name, phone) VALUES ('Проверка прав', '+70000000077');
UPDATE services SET current_price = 1 WHERE service_id = 1;
DELETE FROM employees WHERE employee_id = 5;
CREATE TABLE service_center.roles_check (id int);
CREATE TABLE public.roles_check (id int);
ALTER TABLE orders ADD COLUMN roles_check int;
DROP TABLE order_items;
CREATE ROLE verdiev_roles_check;