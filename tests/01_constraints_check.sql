-- tests/01_constraints_check.sql — негативные проверки ограничений
SET search_path TO service_center;

-- Состояние до проверок
SELECT (SELECT COUNT(*) FROM clients) AS clients, (SELECT COUNT(*) FROM devices) AS devices,
       (SELECT COUNT(*) FROM orders) AS orders, (SELECT COUNT(*) FROM order_items) AS items;

-- A03. Несуществующий обязательный внешний ключ
INSERT INTO devices (client_id, model, serial_number) VALUES (999999, 'Проверка FK', 'CHK-FK-1');
INSERT INTO orders (device_id, employee_id, status) VALUES (999999, 1, 'accepted');
INSERT INTO orders (device_id, employee_id, status) VALUES (1, 999999, 'accepted');
INSERT INTO order_items (order_id, service_id, quantity, price_at_order) VALUES (999999, 1, 1, 500);
INSERT INTO order_items (order_id, service_id, quantity, price_at_order) VALUES (1, 999999, 1, 500);

-- A04. UNIQUE, CHECK, NOT NULL
INSERT INTO clients (full_name, phone) SELECT 'Дубликат', phone FROM clients WHERE client_id = 1;
INSERT INTO devices (client_id, model, serial_number) SELECT 1, 'Дубликат', serial_number FROM devices WHERE device_id = 1;
INSERT INTO services (service_name, current_price) VALUES ('Диагностика', 100);
INSERT INTO orders (device_id, employee_id, status) VALUES (1, 1, 'потерян');
INSERT INTO order_items (order_id, service_id, quantity, price_at_order) VALUES (1, 1, 0, 500);
INSERT INTO order_items (order_id, service_id, quantity, price_at_order) VALUES (1, 1, 1, -1);
UPDATE services SET current_price = -100 WHERE service_id = 1;
UPDATE orders SET status = 'completed', actual_completion_date = NULL WHERE order_id = 50;
UPDATE orders SET actual_completion_date = receive_date WHERE order_id = 50;
UPDATE orders SET planned_completion_date = receive_date - 1 WHERE order_id = 49;
INSERT INTO clients (full_name, phone) VALUES (NULL, '+70000000099');
INSERT INTO order_items (order_id, service_id, quantity, price_at_order) VALUES (1, 1, 1, NULL);

-- ON DELETE RESTRICT
DELETE FROM clients WHERE client_id = 1;
DELETE FROM employees WHERE employee_id = 1;
DELETE FROM services WHERE service_id = 1;

-- A07. Атомарность создания заказа с позициями
BEGIN;
INSERT INTO orders (device_id, employee_id, status) VALUES (1, 1, 'accepted');
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
VALUES (currval(pg_get_serial_sequence('service_center.orders', 'order_id')), 999999, 1, 500);
ROLLBACK;

-- Состояние после проверок (должно совпадать с исходным)
SELECT (SELECT COUNT(*) FROM clients) AS clients, (SELECT COUNT(*) FROM devices) AS devices,
       (SELECT COUNT(*) FROM orders) AS orders, (SELECT COUNT(*) FROM order_items) AS items;