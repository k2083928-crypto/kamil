-- Наполнение базы тестовыми данными
SET search_path TO service_center;

-- 1. Сотрудники (5 записей)
INSERT INTO employees (full_name, position) VALUES
('Иванов Иван Иванович', 'Старший мастер'),
('Петров Петр Петрович', 'Мастер'),
('Сидоров Сидор Сидорович', 'Мастер'),
('Смирнова Анна Викторовна', 'Приемщик'),
('Кузнецов Алексей Олегович', 'Инженер');

-- 2. Клиенты (20 записей)
INSERT INTO clients (full_name, phone, email) 
SELECT 
    'Клиент_' || i, 
    '+7900000' || LPAD(i::text, 4, '0'), 
    'client' || i || '@mail.ru'
FROM generate_series(1, 20) AS i;

-- 3. Услуги (10 записей)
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

-- 4. Устройства (30 записей)
INSERT INTO devices (client_id, model, serial_number)
SELECT 
    (i % 20) + 1, 
    'Модель_' || i, 
    'SN-' || LPAD(i::text, 5, '0')
FROM generate_series(1, 30) AS i;

-- 5. Заказы (50 записей)
INSERT INTO orders (device_id, employee_id, receive_date, planned_completion_date, actual_completion_date, status)
SELECT 
    (i % 30) + 1, 
    CASE WHEN i % 5 = 0 THEN 4 ELSE (i % 4) + 1 END, 
    CURRENT_DATE - (i * 2), 
    CURRENT_DATE - (i * 2) + 3, 
    CASE 
        WHEN i % 4 = 0 THEN CURRENT_DATE - (i * 2) + 2 
        ELSE NULL 
    END,
    CASE 
        WHEN i % 4 = 0 THEN 'completed'
        WHEN i % 4 = 1 THEN 'in_progress'
        WHEN i % 4 = 2 THEN 'accepted'
        ELSE 'cancelled'
    END
FROM generate_series(1, 50) AS i;

-- 6. Позиции заказов (100+ записей)
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
SELECT 
    o.order_id,
    (o.order_id % 10) + 1, 
    1, 
    s.current_price
FROM orders o
JOIN services s ON s.service_id = (o.order_id % 10) + 1;

INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
SELECT 
    o.order_id,
    ((o.order_id + 1) % 10) + 1, 
    2, 
    s.current_price
FROM orders o
JOIN services s ON s.service_id = ((o.order_id + 1) % 10) + 1
WHERE o.order_id % 2 = 0;

-- Добавляем "просроченный" заказ для проверки запросов
INSERT INTO orders (device_id, employee_id, receive_date, planned_completion_date, status)
VALUES (1, 1, CURRENT_DATE - 10, CURRENT_DATE - 5, 'accepted');