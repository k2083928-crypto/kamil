SET search_path TO service_center;


INSERT INTO clients (full_name, phone) VALUES (NULL, '+79990000000');

INSERT INTO clients (full_name, phone) VALUES ('Тест', '+790000000001');

INSERT INTO services (service_name, current_price) VALUES ('Брак', -100);

INSERT INTO devices (client_id, model, serial_number) VALUES (9999, 'Тест', 'SN-TEST');