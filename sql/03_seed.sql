-- 03_seed.sql — основной демонстрационный набор данных
-- Объём: 5 сотрудников, 20 клиентов, 10 услуг, 30 устройств, 50 заказов, 100 позиций.
-- Даты заданы от фиксированной даты 07.12.2026 (не от CURRENT_DATE),
-- поэтому повторный запуск на чистой базе даёт тот же набор.
-- Сценарии: клиент 20 имеет устройство, но не имеет заказов;
-- сотрудник 5 (инженер) не назначен на заказы; есть завершённые,
-- активные, просроченные и отменённые заказы.
BEGIN;

SET search_path TO service_center;

-- 1. Сотрудники (5)
INSERT INTO employees (full_name, position) VALUES
('Иванов Иван Иванович', 'Старший мастер'),
('Петров Петр Петрович', 'Мастер'),
('Сидоров Сидор Сидорович', 'Мастер'),
('Смирнова Анна Викторовна', 'Приемщик'),
('Кузнецов Алексей Олегович', 'Инженер');

-- 2. Клиенты (20)
INSERT INTO clients (full_name, phone, email)
SELECT
    'Клиент_' || i,
    '+7900000' || LPAD(i::text, 4, '0'),
    'client' || i || '@mail.ru'
FROM generate_series(1, 20) AS i;

-- 3. Услуги (10)
INSERT INTO services (service_name, current_price) VALUES
('Замена экрана', 5000.00),
('Замена аккумулятора', 2500.00),
('Чистка от пыли', 1500.00),
('Переустановка ОС', 2000.00),
('Ремонт материнской платы', 8000.00),
('Замена клавиатуры', 3500.00),
('Восстановление данных', 4000.00),
('Замена разъема питания', 1800.00),
('Диагностика', 500.00),
('Замена термопасты', 1200.00);

-- 4. Устройства (30): устройства 1–29 у клиентов 1–19, устройство 30 у клиента 20
INSERT INTO devices (client_id, model, serial_number)
SELECT
    CASE WHEN i = 30 THEN 20 ELSE ((i - 1) % 19) + 1 END,
    'Модель_' || i,
    'SN-' || LPAD(i::text, 5, '0')
FROM generate_series(1, 30) AS i;

-- 5. Заказы (50) на устройства 1–29, сотрудники 1–4
INSERT INTO orders (device_id, employee_id, receive_date, planned_completion_date, actual_completion_date, status)
SELECT
    ((i - 1) % 29) + 1,
    CASE WHEN i % 5 = 0 THEN 4 ELSE (i % 4) + 1 END,
    DATE '2026-12-07' - (i * 2),
    DATE '2026-12-07' - (i * 2) + 3,
    CASE WHEN i % 4 = 0 THEN DATE '2026-12-07' - (i * 2) + 2 END,
    CASE
        WHEN i % 4 = 0 THEN 'completed'
        WHEN i % 4 = 1 THEN 'in_progress'
        WHEN i % 4 = 2 THEN 'accepted'
        ELSE 'cancelled'
    END
FROM generate_series(1, 50) AS i;

-- 6. Позиции заказов (100): по две разные услуги в каждом заказе,
--    цена берётся из прайса на момент оформления
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
SELECT o.order_id, s.service_id, 1, s.current_price
FROM orders o
JOIN services s ON s.service_id = (o.order_id % 10) + 1;

INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
SELECT o.order_id, s.service_id, 1 + (o.order_id % 2), s.current_price
FROM orders o
JOIN services s ON s.service_id = ((o.order_id + 4) % 10) + 1;

COMMIT;
