SET search_path TO service_center;

-- Q01: Активные заказы за период с сортировкой по дате
SELECT order_id, device_id, employee_id, receive_date, status
FROM orders
WHERE status IN ('accepted', 'in_progress')
  AND receive_date BETWEEN '2026-11-01' AND '2026-12-31'
ORDER BY receive_date ASC;

-- Q02: Поиск клиента или устройства по части имени/наименования
SELECT c.client_id, c.full_name, c.phone,
       d.device_id, d.model, d.serial_number
FROM clients c
LEFT JOIN devices d ON d.client_id = c.client_id
WHERE c.full_name ILIKE '%Клиент_1%'
   OR d.model ILIKE '%Модель%'
ORDER BY c.full_name, d.device_id;

-- Q03: Заказы с данными клиента, устройства и ответственного сотрудника
SELECT o.order_id, c.full_name AS client_name,
       d.model AS device_model, e.full_name AS employee_name, o.status
FROM orders o
JOIN devices d ON o.device_id = d.device_id
JOIN clients c ON d.client_id = c.client_id
LEFT JOIN employees e ON o.employee_id = e.employee_id;

-- Q04: Все клиенты (включая без заказов) с количеством заказов
SELECT c.client_id, c.full_name,
       COUNT(DISTINCT o.order_id) AS total_orders
FROM clients c
LEFT JOIN devices d ON c.client_id = d.client_id
LEFT JOIN orders o ON d.device_id = o.device_id
GROUP BY c.client_id, c.full_name
ORDER BY total_orders DESC;

-- Q05: Стоимость каждого заказа с учётом количества и цены позиций
SELECT o.order_id, SUM(oi.quantity * oi.price_at_order) AS total_cost
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id
ORDER BY total_cost DESC;

-- Q06: Сотрудники, обработавшие не менее 3 завершённых заказов
SELECT e.employee_id, e.full_name,
       COUNT(o.order_id) AS completed_orders_count
FROM employees e
JOIN orders o ON e.employee_id = o.employee_id
WHERE o.status = 'completed'
GROUP BY e.employee_id, e.full_name
HAVING COUNT(o.order_id) >= 3;

-- Q07: Заказы, стоимость которых выше средней стоимости заказов с позициями
WITH OrderCosts AS (
    SELECT order_id, SUM(quantity * price_at_order) AS total_cost
    FROM order_items
    GROUP BY order_id
)
SELECT order_id, total_cost
FROM OrderCosts
WHERE total_cost > (SELECT AVG(total_cost) FROM OrderCosts);

-- Q08: Просроченные незавершённые заказы
SELECT order_id, planned_completion_date, status
FROM orders
WHERE planned_completion_date < CURRENT_DATE
  AND status IN ('accepted', 'in_progress');

-- Q09: Топ-5 наиболее востребованных услуг
SELECT s.service_name, SUM(oi.quantity) AS total_quantity_sold
FROM services s
JOIN order_items oi ON s.service_id = oi.service_id
GROUP BY s.service_name
ORDER BY total_quantity_sold DESC
LIMIT 5;

-- Q10: Сводка по заказам за выбранный месяц (количество по статусам и стоимость завершённых)
WITH month_orders AS (
    SELECT o.order_id, o.status,
           COALESCE(SUM(oi.quantity * oi.price_at_order), 0) AS order_total
    FROM orders o
    LEFT JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.receive_date >= '2026-11-01' AND o.receive_date < '2026-12-01'
    GROUP BY o.order_id, o.status
)
SELECT COUNT(*) AS total_orders,
       COUNT(*) FILTER (WHERE status = 'accepted') AS accepted,
       COUNT(*) FILTER (WHERE status = 'in_progress') AS in_progress,
       COUNT(*) FILTER (WHERE status = 'completed') AS completed,
       COUNT(*) FILTER (WHERE status = 'cancelled') AS cancelled,
       COALESCE(SUM(order_total) FILTER (WHERE status = 'completed'), 0) AS completed_revenue
FROM month_orders;