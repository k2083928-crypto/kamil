
SET search_path TO service_center;

CREATE INDEX idx_order_items_order_id ON order_items(order_id);


CREATE INDEX idx_orders_receive_date ON orders(receive_date);

CREATE INDEX idx_orders_status_date ON orders(status, receive_date);

ANALYZE orders, order_items;