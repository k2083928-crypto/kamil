
SET search_path TO service_center;


SELECT order_id, device_id, employee_id, receive_date, status
FROM orders
WHERE status IN ('accepted', 'in_progress')
  AND receive_date BETWEEN '2026-11-01' AND '2026-12-31'
ORDER BY receive_date ASC;

SELECT client_id, full_name, phone
FROM clients
WHERE full_name ILIKE '%Клиент_1%';

SELECT device_id, model, serial_number
FROM devices
WHERE model ILIKE '%Модель%';

SELECT 
    o.order_id, 
    c.full_name AS client_name, 
    d.model AS device_model, 
    e.full_name AS employee_name,
    o.status
FROM orders o
JOIN devices d ON o.device_id = d.device_id
JOIN clients c ON d.client_id = c.client_id
LEFT JOIN employees e ON o.employee_id = e.employee_id;


SELECT 
    c.client_id, 
    c.full_name, 
    COUNT(o.order_id) AS total_orders
FROM clients c
LEFT JOIN devices d ON c.client_id = d.client_id
LEFT JOIN orders o ON d.device_id = o.device_id
GROUP BY c.client_id, c.full_name
ORDER BY total_orders DESC;

SELECT 
    o.order_id,
    SUM(oi.quantity * oi.price_at_order) AS total_cost
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id
ORDER BY total_cost DESC;


SELECT 
    e.employee_id, 
    e.full_name, 
    COUNT(o.order_id) AS completed_orders_count
FROM employees e
JOIN orders o ON e.employee_id = o.employee_id
WHERE o.status = 'completed'
GROUP BY e.employee_id, e.full_name
HAVING COUNT(o.order_id) >= 3;


WITH OrderCosts AS (
    SELECT order_id, SUM(quantity * price_at_order) AS total_cost
    FROM order_items
    GROUP BY order_id
)
SELECT order_id, total_cost
FROM OrderCosts
WHERE total_cost > (SELECT AVG(total_cost) FROM OrderCosts);


SELECT order_id, planned_completion_date, status
FROM orders
WHERE planned_completion_date < CURRENT_DATE
  AND status IN ('accepted', 'in_progress');


SELECT 
    s.service_name, 
    SUM(oi.quantity) AS total_quantity_sold
FROM services s
JOIN order_items oi ON s.service_id = oi.service_id
GROUP BY s.service_name
ORDER BY total_quantity_sold DESC
LIMIT 5;


SELECT 
    status,
    COUNT(order_id) AS orders_count,
    SUM(CASE WHEN status = 'completed' THEN 
        (SELECT SUM(quantity * price_at_order) FROM order_items WHERE order_id = orders.order_id)
    ELSE 0 END) AS completed_total_cost
FROM orders
WHERE receive_date >= '2026-11-01' AND receive_date <= '2026-11-30'
GROUP BY status;