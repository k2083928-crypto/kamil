-- 08_roles.sql
-- Создание ролей и разграничение прав доступа
SET search_path TO service_center;

-- Создаем роли (пароли лучше не писать в коде, но для учебного задания можно)
CREATE ROLE operator_role WITH LOGIN PASSWORD 'operator_pass';
CREATE ROLE observer_role WITH LOGIN PASSWORD 'observer_pass';

-- Даем права на использование схемы
GRANT USAGE ON SCHEMA service_center TO operator_role;
GRANT USAGE ON SCHEMA service_center TO observer_role;

-- ОПЕРАТОР: чтение, добавление и изменение заказов/позиций
GRANT SELECT, INSERT, UPDATE ON orders TO operator_role;
GRANT SELECT, INSERT, UPDATE ON order_items TO operator_role;
GRANT SELECT ON clients, devices, services, employees TO operator_role;
GRANT USAGE, SELECT ON SEQUENCE orders_order_id_seq TO operator_role;
GRANT USAGE, SELECT ON SEQUENCE order_items_order_item_id_seq TO operator_role;

-- НАБЛЮДАТЕЛЬ: только чтение
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO observer_role;