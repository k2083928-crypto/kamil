# Словарь данных

### Таблица `clients` (Клиенты)
| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `client_id` | SERIAL | PRIMARY KEY | Уникальный идентификатор клиента |
| `full_name` | VARCHAR(150) | NOT NULL | ФИО клиента |
| `phone` | VARCHAR(20) | UNIQUE, NOT NULL | Телефон |
| `email` | VARCHAR(100) | UNIQUE | Электронная почта |

### Таблица `employees` (Сотрудники)
| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `employee_id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `full_name` | VARCHAR(150) | NOT NULL | ФИО |
| `position` | VARCHAR(100) | NOT NULL, DEFAULT 'Мастер' | Должность |

### Таблица `devices` (Устройства)
| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `device_id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `client_id` | INT | NOT NULL, FOREIGN KEY -> clients (ON DELETE CASCADE) | Владелец устройства |
| `model` | VARCHAR(100) | NOT NULL | Модель устройства |
| `serial_number` | VARCHAR(100) | UNIQUE, NOT NULL | Серийный номер |

### Таблица `services` (Услуги)
| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `service_id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `service_name` | VARCHAR(150) | UNIQUE, NOT NULL | Название услуги |
| `current_price` | NUMERIC(10,2) | NOT NULL, CHECK >= 0 | Текущая цена |

### Таблица `orders` (Заказы)
| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `order_id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `device_id` | INT | NOT NULL, FOREIGN KEY -> devices (ON DELETE RESTRICT) | Устройство в ремонте |
| `employee_id` | INT | NOT NULL, FOREIGN KEY -> employees (ON DELETE RESTRICT) | Ответственный сотрудник |
| `receive_date` | DATE | NOT NULL, DEFAULT CURRENT_DATE | Дата приема |
| `planned_completion_date` | DATE | CHECK IS NULL OR >= receive_date | Плановая дата завершения (если известна) |
| `actual_completion_date` | DATE | CHECK IS NULL OR >= receive_date | Фактическая дата завершения |
| `status` | VARCHAR(20) | NOT NULL, DEFAULT 'accepted', CHECK (accepted, in_progress, completed, cancelled) | Статус заказа |

> Ограничение `chk_orders_completed`: завершённый заказ (`status = 'completed'`) обязан иметь `actual_completion_date`, а незавершённые — не могут её иметь.

### Таблица `order_items` (Позиции заказов)
| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `order_item_id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `order_id` | INT | NOT NULL, FOREIGN KEY -> orders (ON DELETE CASCADE) | Заказ |
| `service_id` | INT | NOT NULL, FOREIGN KEY -> services (ON DELETE RESTRICT) | Услуга |
| `quantity` | INT | NOT NULL, DEFAULT 1, CHECK > 0 | Количество |
| `price_at_order` | NUMERIC(10,2) | NOT NULL, CHECK >= 0 | Цена на момент оформления |