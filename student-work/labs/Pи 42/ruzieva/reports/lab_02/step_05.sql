-- Переключиться на роль аналитика и проверить
SET ROLE analyst_ivanova;
SELECT COUNT(*) FROM customers;              -- должно работать
INSERT INTO customers (name, email, region)
    VALUES ('Тест', 'test@test.com', 'MSK'); -- должно выдать ошибку
RESET ROLE;

-- Проверить текущего пользователя
SELECT current_user, session_user;
