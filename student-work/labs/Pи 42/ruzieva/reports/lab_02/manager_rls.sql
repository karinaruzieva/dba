CREATE POLICY manager_customers_select ON customers FOR SELECT TO eshop_manager USING(true);
CREATE POLICY manager_customers_insert ON customers FOR INSERT TO eshop_manager WITH CHECK(true);
CREATE POLICY manager_customers_update ON customers FOR UPDATE TO eshop_manager USING(true) WITH CHECK(true);
CREATE POLICY manager_orders_select ON orders FOR SELECT TO eshop_manager USING(true);
CREATE POLICY manager_orders_insert ON orders FOR INSERT TO eshop_manager WITH CHECK(true);
CREATE POLICY manager_orders_update ON orders FOR UPDATE TO eshop_manager USING(true) WITH CHECK(true);

-- Correction F01, verified 2026-12-09 on eshop:55432.
GRANT SELECT, INSERT, UPDATE ON public.price_history TO eshop_manager;
GRANT USAGE ON SEQUENCE public.price_history_id_seq TO eshop_manager;
