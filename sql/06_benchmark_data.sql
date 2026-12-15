-- 06_benchmark_data.sql — нагрузочный набор для проверки индексов
-- Добавляет 2 000 клиентов, 3 000 устройств, 10 000 заказов (итого 10 050)
-- и около 15 000 позиций. Значения вычисляются детерминированными формулами
-- (без random() и CURRENT_DATE), повторный запуск на чистой базе даёт тот же набор.
BEGIN;

SET search_path TO service_center;

-- Нагрузочные клиенты (телефоны +7999…, не пересекаются с основным набором)
INSERT INTO clients (full_name, phone, email)
SELECT 'Нагрузочный клиент ' || i,
       '+7999' || LPAD(i::text, 7, '0'),
       'load' || i || '@mail.ru'
FROM generate_series(1, 2000) AS i;

-- Нагрузочные устройства: у половины клиентов по два устройства
INSERT INTO devices (client_id, model, serial_number)
SELECT c.client_id,
       (ARRAY['Samsung', 'Apple', 'Xiaomi', 'Lenovo', 'ASUS', 'HP', 'Huawei', 'Acer'])[1 + i % 8] || ' ' || (100 + i % 900),
       'LD-' || LPAD(i::text, 6, '0')
FROM generate_series(1, 3000) AS i
JOIN clients c ON c.phone = '+7999' || LPAD((1 + (i - 1) % 2000)::text, 7, '0');

-- Нагрузочные заказы: даты с 01.01.2024 по 30.11.2026; заказы старше
-- 01.10.2026 закрыты (завершены или отменены), более поздние — во всех статусах
INSERT INTO orders (device_id, employee_id, receive_date, planned_completion_date, actual_completion_date, status)
SELECT d.device_id,
       1 + i % 4,
       x.rd,
       x.rd + (3 + i % 10),
       CASE WHEN x.st = 'completed' THEN x.rd + (1 + i % 12) END,
       x.st
FROM generate_series(1, 10000) AS i
CROSS JOIN LATERAL (
    SELECT rd,
           CASE WHEN rd < DATE '2026-10-01'
                THEN CASE WHEN i % 20 = 0 THEN 'cancelled' ELSE 'completed' END
                ELSE (ARRAY['accepted', 'in_progress', 'completed', 'cancelled'])[1 + i % 4]
           END AS st
    FROM (SELECT DATE '2024-01-01' + (i * 97) % 1065 AS rd) AS a
) AS x
JOIN devices d ON d.serial_number = 'LD-' || LPAD((1 + (i * 37) % 3000)::text, 6, '0');

-- Позиции нагрузочных заказов: 1–2 разные услуги по цене прайса
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
SELECT o.order_id, s.service_id, 1, s.current_price
FROM orders o
JOIN devices d ON d.device_id = o.device_id AND d.serial_number LIKE 'LD-%'
CROSS JOIN LATERAL generate_series(1, 1 + o.order_id % 2) AS n
JOIN services s ON s.service_id = 1 + (o.order_id * 3 + n * 7) % 10;

COMMIT;

ANALYZE clients, devices, employees, services, orders, order_items;

SELECT 'clients' AS table_name, COUNT(*) AS rows FROM clients
UNION ALL SELECT 'devices', COUNT(*) FROM devices
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;
