-- 07_indexes.sql — дополнительные индексы I01–I03 (PK и UNIQUE не дублируются)
SET search_path TO service_center;

-- I01: внешний ключ order_items.order_id — соединение заказов и позиций (Q05, Q07, Q10)
CREATE INDEX idx_order_items_order_id ON order_items(order_id);

-- I02: поиск заказов за период по дате приёма (Q10, план №2)
CREATE INDEX idx_orders_receive_date ON orders(receive_date);

-- I03: составной индекс — активные заказы за период с сортировкой по дате (Q01, план №1)
CREATE INDEX idx_orders_status_date ON orders(status, receive_date);

ANALYZE orders, order_items;
