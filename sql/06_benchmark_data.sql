-- 06_benchmark_data.sql — нагрузочный набор для проверки индексов
SET search_path TO service_center;

-- Генерация 10 000 заказов
INSERT INTO orders (device_id, employee_id, receive_date, planned_completion_date, actual_completion_date, status)
SELECT 
    (i % 30) + 1, 
    (i % 5) + 1, 
    CURRENT_DATE - (i % 365), 
    CURRENT_DATE - (i % 365) + 3, 
    CASE 
        WHEN i % 4 = 0 THEN CURRENT_DATE - (i % 365) + 2
        ELSE NULL
    END,
    CASE 
        WHEN i % 4 = 0 THEN 'completed' 
        ELSE 'in_progress' 
    END
FROM generate_series(1, 10000) AS i;

-- Позиции для новых заказов
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
SELECT 
    o.order_id,
    (o.order_id % 10) + 1,
    1,
    (SELECT current_price FROM services WHERE service_id = (o.order_id % 10) + 1)
FROM orders o
WHERE o.order_id > 50;