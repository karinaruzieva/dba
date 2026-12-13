-- Execute with psql. All test rows and updates are rolled back.
BEGIN;
SET LOCAL ROLE eshop_manager;
SELECT session_user,current_user,clock_timestamp();
SELECT current_user,'customers' AS table_name,count(*) AS visible_rows FROM public.customers;
SELECT current_user,'products' AS table_name,count(*) AS visible_rows FROM public.products;
SELECT current_user,'orders' AS table_name,count(*) AS visible_rows FROM public.orders;
SELECT current_user,'order_items' AS table_name,count(*) AS visible_rows FROM public.order_items;
SELECT current_user,'audit_log' AS table_name,count(*) AS visible_rows FROM public.audit_log;
SELECT current_user,'price_history' AS table_name,count(*) AS visible_rows FROM public.price_history;

INSERT INTO public.customers(id,full_name,email,phone,region) VALUES(-209122026,'Проверка manager F01','review_f01_ruzieva@example.invalid','***','MSK');
UPDATE public.customers SET full_name='Проверка UPDATE F01' WHERE id=-209122026;
SELECT id,full_name FROM public.customers WHERE id=-209122026;
INSERT INTO public.products(id,name,price,stock_qty,category_id) VALUES(-209122026,'F01 product',12.34,1,1);
UPDATE public.products SET stock_qty=2 WHERE id=-209122026;
SELECT id,stock_qty FROM public.products WHERE id=-209122026;
INSERT INTO public.orders(id,customer_id,status,total_amount,manager_id,confirmed_at) VALUES(-209122026,-209122026,'pending',12.34,0,now());
UPDATE public.orders SET total_amount=24.68 WHERE id=-209122026;
SELECT id,total_amount FROM public.orders WHERE id=-209122026;
INSERT INTO public.order_items(id,order_id,product_id,quantity,unit_price) VALUES(-209122026,-209122026,-209122026,1,12.34);
UPDATE public.order_items SET quantity=2 WHERE id=-209122026;
SELECT id,quantity FROM public.order_items WHERE id=-209122026;
INSERT INTO public.audit_log(id,action) VALUES(-209122026,'F01 insert');
UPDATE public.audit_log SET action='F01 update' WHERE id=-209122026;
SELECT id,action FROM public.audit_log WHERE id=-209122026;
-- Default SERIAL id exercises the sequence USAGE that was missing.
INSERT INTO public.price_history(product_id,old_price) VALUES(-209122026,12.34);
UPDATE public.price_history SET old_price=24.68 WHERE product_id=-209122026;
SELECT id,product_id,old_price FROM public.price_history WHERE product_id=-209122026;
ROLLBACK;
