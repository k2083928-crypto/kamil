# УП 11.01 — База данных сервисного центра

Учебная практика УП 11.01 «Разработка, администрирование и защита баз данных». Студент: Вердиев, группа ИС 24/9-2. Период: 08.12–14.12.2026. Репозиторий: https://github.com/k2083928-crypto/kamil

## Предметная область

База данных ведёт учёт заказов на ремонт техники в сервисном центре:

- клиенты и принадлежащие им устройства (у клиента может быть несколько устройств);
- заказы на ремонт: каждый заказ относится к одному устройству, по устройству может быть несколько заказов в разные даты; у заказа есть дата приёма, плановая дата завершения (если известна), фактическая дата завершения, статус и ответственный сотрудник;
- каталог услуг с текущей ценой;
- позиции заказа — связь «многие ко многим» между заказами и услугами с количеством и ценой на момент оформления.

Статусы заказа: `accepted` (принят), `in_progress` (выполняется), `completed` (завершён), `cancelled` (отменён). Завершённый заказ обязан иметь фактическую дату завершения, остальные — нет (ограничение `chk_orders_completed`).

### Основные параметры базы

| Параметр | Значение |
|---|---|
| СУБД | PostgreSQL 16 (все скрипты проверены на 16.15) |
| База данных | `verdiev_service_center` (кодировка UTF8) |
| Схема | `service_center` |
| Таблицы | `clients`, `devices`, `employees`, `services`, `orders`, `order_items` |
| Связи | 1:N clients→devices, devices→orders, employees→orders; M:N orders↔services через order_items |
| Нормализация | 3НФ |
| Клиент | psql (команды ниже); pgAdmin/DBeaver — для просмотра |

## Структура репозитория

```text
UP_11_01_Verdiev/
├── README.md                    — это описание
├── design/
│   ├── erd.png                  — ER-диаграмма (draw.io)
│   └── data_dictionary.md       — словарь данных
├── sql/
│   ├── 01_create_database.sql   — CREATE DATABASE
│   ├── 02_schema.sql            — схема, таблицы, ключи, ограничения
│   ├── 03_seed.sql              — основной демонстрационный набор
│   ├── 04_queries.sql           — запросы Q01–Q10
│   ├── 05_dml_transactions.sql  — транзакции D01–D04
│   ├── 06_benchmark_data.sql    — нагрузочный набор (10 050 заказов)
│   ├── 07_indexes.sql           — индексы I01–I03
│   └── 08_roles.sql             — роли оператора и наблюдателя, права
├── tests/                       — негативные проверки и замеры
│   ├── 01_constraints_check.sql — A03, A04, A07: нарушения ограничений
│   ├── 02_roles_check.sql       — A10, A11: проверка прав под каждой ролью
│   ├── 03_restore_check.sql     — A12: сверка исходной и восстановленной базы
│   └── explain_queries.sql      — A09: EXPLAIN (ANALYZE, BUFFERS) двух запросов
├── evidence/                    — фактические результаты
│   ├── acceptance.md            — протокол проверок A01–A13
│   ├── plans_before.txt         — планы до создания индексов
│   ├── plans_after.txt          — планы после создания индексов
│   ├── deploy_log.txt           — журнал развёртывания 01–03, 06–08
│   ├── queries_output.txt       — результаты Q01–Q10
│   ├── dml_transactions_output.txt — результаты D01–D04
│   ├── constraints_check.txt    — отказы при нарушении ограничений
│   ├── roles_check.txt          — разрешённые и запрещённые операции ролей
│   └── restore_check.txt        — резервное копирование и восстановление
└── backup/
    └── database.dump            — резервная копия (pg_dump, custom-формат) 
Порядок развёртывания:
# 1. База данных — в служебной базе postgres, вне транзакции
psql -h localhost -U <владелец> -d postgres -v ON_ERROR_STOP=1 -f sql/01_create_database.sql

# 2. Схема, таблицы, ограничения
psql -h localhost -U <владелец> -d verdiev_service_center -v ON_ERROR_STOP=1 -f sql/02_schema.sql

# 3. Основной набор данных (20 клиентов, 30 устройств, 5 сотрудников, 10 услуг, 50 заказов, 100 позиций)
psql -h localhost -U <владелец> -d verdiev_service_center -v ON_ERROR_STOP=1 -f sql/03_seed.sql
Запросы и транзакции:
# Q01–Q10
psql -h localhost -U <владелец> -d verdiev_service_center -e -f sql/04_queries.sql

# D01–D04: создание заказа с позициями (COMMIT), завершение заказа,
# удаление тестовой записи, отмена изменения (ROLLBACK).
psql -h localhost -U <владелец> -d verdiev_service_center -e -f sql/05_dml_transactions.sql

# Негативные проверки ограничений
psql -h localhost -U <владелец> -d verdiev_service_center -e -f tests/01_constraints_check.sql

# Нагрузочный набор: +2 000 клиентов, +3 000 устройств, +10 000 заказов, ~15 000 позиций
psql -h localhost -U <владелец> -d verdiev_service_center -v ON_ERROR_STOP=1 -f sql/06_benchmark_data.sql

# Планы ДО индексов
psql -h localhost -U <владелец> -d verdiev_service_center -f tests/explain_queries.sql > evidence/plans_before.txt

# Индексы I01–I03
psql -h localhost -U <владелец> -d verdiev_service_center -v ON_ERROR_STOP=1 -f sql/07_indexes.sql

# Планы ПОСЛЕ индексов
psql -h localhost -U <владелец> -d verdiev_service_center -f tests/explain_queries.sql > evidence/plans_after.txt 

Созданные индексы
Индекс	Поля	Назначение	Запрос
I01 idx_order_items_order_id	order_items(order_id)	внешний ключ, соединение заказов и позиций	Q05, Q07, Q10
I02 idx_orders_receive_date	orders(receive_date)	поиск заказов за период	Q01, Q10
I03 idx_orders_status_date	orders(status, receive_date)	активные заказы за период с сортировкой по дате

Роли и правa:
psql -h localhost -U <владелец> -d verdiev_service_center -v ON_ERROR_STOP=1 -f sql/08_roles.sql

Матрица прав доступа
Роль	Права
владелец	владеет объектами, DDL, управление правами, резервное копирование
verdiev_operator (LOGIN)	CONNECT, USAGE схемы, SELECT всех таблиц, INSERT/UPDATE orders и order_items, USAGE последовательностей; без DELETE, DDL, изменения справочников
verdiev_observer (LOGIN)	CONNECT, USAGE схемы, SELECT всех таблиц; без изменений
У обеих ролей нет SUPERUSER, CREATEDB, CREATEROLE, REPLICATION, BYPASSRLS, они не наследуют права (NOINHERIT) и не владеют объектами. Права PUBLIC на базу, схему, таблицы и последовательности сняты.

Резервное копирование и восстановление:
# Резервная копия структуры и данных (custom-формат)
pg_dump -h localhost -U <владелец> -d verdiev_service_center -Fc -f backup/database.dump

# Восстановление в отдельную тестовую базу
psql -h localhost -U <владелец> -d postgres -c "CREATE DATABASE verdiev_service_center_restore WITH TEMPLATE = template0 ENCODING = 'UTF8'"
pg_restore -h localhost -U <владелец> -d verdiev_service_center_restore --exit-on-error backup/database.dump

# Сверка: вывод в обеих базах должен совпасть
psql -h localhost -U <владелец> -d verdiev_service_center         -f tests/03_restore_check.sql > orig.txt
psql -h localhost -U <владелец> -d verdiev_service_center_restore -f tests/03_restore_check.sql > restored.txt
diff orig.txt restored.txt

Пароли ролей в репозитории не хранятся: владелец задаёт их локально командой psql `\password verdiev_operator` и `\password verdiev_observer`.

Результаты всех проверок A01–A13 — в `evidence/acceptance.md`.
