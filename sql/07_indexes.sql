-- 07_indexes.sql
-- Создание индексов для оптимизации
SET search_path TO service_center;

-- I01: Индекс для поля внешнего ключа (ускоряет JOIN заказов и устройств)
CREATE INDEX idx_orders_device_id ON orders(device_id);

-- I02: Индекс для часто используемого условия поиска по дате
CREATE INDEX idx_orders_receive_date ON orders(receive_date);

-- I03: Составной индекс для фильтрации по статусу и сортировки по дате
CREATE INDEX idx_orders_status_date ON orders(status, receive_date);