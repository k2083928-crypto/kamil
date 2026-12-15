SET search_path TO service_center;

-- D01: Создать заказ и связанные позиции услуг в одной транзакции с COMMIT
BEGIN;
INSERT INTO orders (device_id, employee_id, receive_date, status)
VALUES (1, 1, CURRENT_DATE, 'accepted')
RETURNING order_id;

-- Используем currval, чтобы получить id только что созданного заказа
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
VALUES 
(currval(pg_get_serial_sequence('service_center.orders', 'order_id')), 1, 1, 5000.00),
(currval(pg_get_serial_sequence('service_center.orders', 'order_id')), 2, 1, 2500.00);
COMMIT;

-- D02: Изменить статус заказа и связанные с завершением поля
BEGIN;
UPDATE orders 
SET status = 'completed', 
    actual_completion_date = CURRENT_DATE
WHERE order_id = currval(pg_get_serial_sequence('service_center.orders', 'order_id'));
COMMIT;

-- D03: Удалить специально добавленную тестовую запись с соблюдением ссылочной целостности
BEGIN;
DELETE FROM order_items 
WHERE order_id = currval(pg_get_serial_sequence('service_center.orders', 'order_id'));
DELETE FROM orders 
WHERE order_id = currval(pg_get_serial_sequence('service_center.orders', 'order_id'));
COMMIT;

-- D04: Выполнить изменение в транзакции с ROLLBACK и подтвердить, что исходные данные сохранены
BEGIN;
UPDATE clients SET full_name = 'ТЕСТОВОЕ ИМЯ' WHERE client_id = 1;
ROLLBACK;
SELECT client_id, full_name FROM clients WHERE client_id = 1;