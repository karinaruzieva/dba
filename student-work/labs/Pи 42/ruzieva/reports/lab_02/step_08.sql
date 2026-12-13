-- Установить параметр сеанса и проверить
SET ROLE analyst_ivanova;
SET app.current_region = 'MSK';
SELECT * FROM customers;    -- только MSK: Анна и Мария

SET app.current_region = 'SPB';
SELECT * FROM customers;    -- только SPB: Игорь

RESET ROLE;
