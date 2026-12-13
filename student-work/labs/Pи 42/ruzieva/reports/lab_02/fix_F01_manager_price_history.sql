-- Minimal correction of the confirmed lab-2 ACL gap on eshop:55432.
GRANT SELECT, INSERT, UPDATE ON public.price_history TO eshop_manager;
GRANT USAGE ON SEQUENCE public.price_history_id_seq TO eshop_manager;
