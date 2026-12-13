ALTER TABLE customers ENABLE ROW LEVEL SECURITY;

-- Политика: каждый аналитик видит клиентов своего региона
-- (для демонстрации используем параметр current_setting)
CREATE POLICY customers_by_region ON customers
    FOR SELECT
    TO eshop_readonly
    USING (region = current_setting('app.current_region', true));
