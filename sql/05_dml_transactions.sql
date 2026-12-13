
SET search_path TO service_center;


BEGIN;
INSERT INTO orders (device_id, employee_id, receive_date, status)
VALUES (1, 1, CURRENT_DATE, 'accepted')
RETURNING order_id;

INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
VALUES 
(51, 1, 1, 5000.00),
(51, 2, 1, 2500.00);
COMMIT;


BEGIN;
UPDATE orders 
SET status = 'completed', 
    actual_completion_date = CURRENT_DATE
WHERE order_id = 51;
COMMIT;


BEGIN;
DELETE FROM order_items WHERE order_id = 51;
DELETE FROM orders WHERE order_id = 51;
COMMIT;


BEGIN;
UPDATE clients SET full_name = 'ТЕСТОВОЕ ИМЯ' WHERE client_id = 1;
ROLLBACK;
SELECT client_id, full_name FROM clients WHERE client_id = 1;