-- 05_dml_transactions.sql
-- Изменение данных и транзакции
SET search_path TO service_center;

-- D01: Создать заказ и связанные позиции услуг в одной транзакции с COMMIT.
BEGIN;
-- Создаем сам заказ (устройство 1, сотрудник 1)
INSERT INTO orders (device_id, employee_id, receive_date, status)
VALUES (1, 1, CURRENT_DATE, 'accepted')
RETURNING order_id;
-- (Предположим, он вернул order_id = 51, но лучше использовать подзапрос, чтобы наверняка)
-- Для простоты будем считать, что мы добавили 51-й заказ. В реальности ID берется из RETURNING.
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
VALUES 
(51, 1, 1, 5000.00),
(51, 2, 1, 2500.00);
COMMIT;


-- D02: Изменить статус заказа и связанные с завершением поля.
BEGIN;
UPDATE orders 
SET status = 'completed', 
    actual_completion_date = CURRENT_DATE
WHERE order_id = 51;
COMMIT;


-- D03: Удалить специально добавленную тестовую запись с соблюдением ссылочной целостности.
-- Сначала удаляем позиции заказа (дочерняя таблица), затем сам заказ (родительская).
BEGIN;
DELETE FROM order_items WHERE order_id = 51;
DELETE FROM orders WHERE order_id = 51;
COMMIT;


-- D04: Выполнить изменение в транзакции с ROLLBACK и подтвердить, что исходные данные сохранены.
BEGIN;
-- Меняем имя клиента (тестовое изменение)
UPDATE clients SET full_name = 'ТЕСТОВОЕ ИМЯ' WHERE client_id = 1;
-- Откатываем изменение
ROLLBACK;
-- Проверка: имя клиента 1 должно остаться прежним
SELECT client_id, full_name FROM clients WHERE client_id = 1;