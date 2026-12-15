-- 02_schema.sql — схема, таблицы, ключи и ограничения (в одной транзакции)
BEGIN;

CREATE SCHEMA service_center;
SET search_path TO service_center;

CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position VARCHAR(100) NOT NULL DEFAULT 'Мастер'
);

CREATE TABLE devices (
    device_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE services (
    service_id SERIAL PRIMARY KEY,
    service_name VARCHAR(150) NOT NULL UNIQUE,
    current_price NUMERIC(10, 2) NOT NULL CHECK (current_price >= 0)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    device_id INT NOT NULL REFERENCES devices(device_id) ON DELETE RESTRICT,
    employee_id INT NOT NULL REFERENCES employees(employee_id) ON DELETE RESTRICT,
    receive_date DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_completion_date DATE,
    actual_completion_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'accepted' 
        CHECK (status IN ('accepted', 'in_progress', 'completed', 'cancelled')),
    CHECK (planned_completion_date IS NULL OR planned_completion_date >= receive_date),
    CHECK (actual_completion_date IS NULL OR actual_completion_date >= receive_date),
    CONSTRAINT chk_orders_completed
        CHECK ((status = 'completed') = (actual_completion_date IS NOT NULL))
);

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    service_id INT NOT NULL REFERENCES services(service_id) ON DELETE RESTRICT,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    price_at_order NUMERIC(10, 2) NOT NULL CHECK (price_at_order >= 0)
);

COMMIT;
