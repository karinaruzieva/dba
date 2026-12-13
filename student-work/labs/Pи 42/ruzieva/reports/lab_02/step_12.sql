\getenv analyst_petrov_password DBA_ANALYST_PETROV_PASSWORD
CREATE ROLE eshop_report NOLOGIN;
GRANT CONNECT ON DATABASE eshop TO eshop_report;
GRANT USAGE   ON SCHEMA public  TO eshop_report;
GRANT SELECT  ON ALL TABLES IN SCHEMA public TO eshop_report;
-- ^ GRANT ON ALL TABLES выдаёт права только на таблицы, существующие СЕЙЧАС.
-- ALTER DEFAULT PRIVILEGES для eshop_report НЕ выдан.

CREATE ROLE analyst_petrov LOGIN PASSWORD :'analyst_petrov_password';
GRANT eshop_report TO analyst_petrov;

-- Создать новую таблицу
CREATE TABLE price_history (
    id         BIGSERIAL PRIMARY KEY,
    product_id BIGINT,
    old_price  NUMERIC(10,2),
    changed_at TIMESTAMPTZ DEFAULT now()
);

-- Проверить: eshop_report не получил права на price_history
SET ROLE analyst_petrov;
SELECT * FROM price_history;   -- ОШИБКА: permission denied
RESET ROLE;

-- Вариант 1: выдать права явно на уже существующую таблицу
GRANT SELECT ON price_history TO eshop_report;

-- Вариант 2: выдать ALTER DEFAULT PRIVILEGES для будущих таблиц
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT ON TABLES TO eshop_report;
