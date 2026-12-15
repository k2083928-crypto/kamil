SET search_path TO service_center;

-- D01: Создать заказ и связанные позиции услуг в одной транзакции с COMMIT
BEGIN;
INSERT INTO orders (device_id, employee_id, receive_date, status)
VALUES (1, 1, CURRENT_DATE, 'accepted')
RETURNING order_id;

-- Используем currval, чтобы получить id только что созданного заказа
-- цена позиций берётся из прайса на момент оформления
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
SELECT currval(pg_get_serial_sequence('service_center.orders', 'order_id')), service_id, 1, current_price
FROM services
WHERE service_id IN (1, 2);
COMMIT;

SELECT o.order_id, o.status, COUNT(oi.order_item_id) AS items, SUM(oi.quantity * oi.price_at_order) AS total
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_id = currval(pg_get_serial_sequence('service_center.orders', 'order_id'))
GROUP BY o.order_id, o.status;

-- D02: Изменить статус заказа и связанные с завершением поля
BEGIN;
UPDATE orders 
SET status = 'completed', 
    actual_completion_date = CURRENT_DATE
WHERE order_id = currval(pg_get_serial_sequence('service_center.orders', 'order_id'));
COMMIT;

SELECT order_id, status, actual_completion_date FROM orders
WHERE order_id = currval(pg_get_serial_sequence('service_center.orders', 'order_id'));

-- D03: Удалить специально добавленную тестовую запись с соблюдением ссылочной целостности
BEGIN;
DELETE FROM order_items 
WHERE order_id = currval(pg_get_serial_sequence('service_center.orders', 'order_id'));
DELETE FROM orders 
WHERE order_id = currval(pg_get_serial_sequence('service_center.orders', 'order_id'));
COMMIT;

SELECT (SELECT COUNT(*) FROM orders) AS orders_total, (SELECT COUNT(*) FROM order_items) AS items_total;

-- D04: Выполнить изменение в транзакции с ROLLBACK и подтвердить, что исходные данные сохранены
BEGIN;
UPDATE clients SET full_name = 'ТЕСТОВОЕ ИМЯ' WHERE client_id = 1;
SELECT client_id, full_name FROM clients WHERE client_id = 1;
ROLLBACK;
SELECT client_id, full_name FROM clients WHERE client_id = 1;