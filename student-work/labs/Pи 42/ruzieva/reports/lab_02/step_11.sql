-- Создать таблицу ПОСЛЕ ALTER DEFAULT PRIVILEGES из части 2.1
CREATE TABLE audit_log (
    id         BIGSERIAL PRIMARY KEY,
    action     TEXT,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Проверить под аналитиком: права должны быть
SET ROLE analyst_ivanova;
SELECT * FROM audit_log;    -- работает: ALTER DEFAULT PRIVILEGES сработал
RESET ROLE;
