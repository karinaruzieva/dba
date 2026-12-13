-- Q1. Выручка по клиентам
SELECT c.name, COUNT(o.id) AS order_count, SUM(o.total_amount) AS revenue
FROM   customers c
LEFT   JOIN orders o ON o.customer_id = c.id
GROUP  BY c.id, c.name
ORDER  BY revenue DESC NULLS LAST;
 
-- Q2. Заказы в статусе pending
SELECT * FROM orders WHERE status = 'pending' ORDER BY created_at;
 
-- Q3. Продажи по товарам
SELECT p.name, SUM(oi.quantity) AS total_sold
FROM   products p
JOIN   order_items oi ON oi.product_id = p.id
GROUP  BY p.id, p.name
ORDER  BY total_sold DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT o.id, o.status, c.email, c.region,
       SUM(oi.unit_price * oi.quantity) AS total
FROM   orders o
JOIN   customers c ON c.id = o.customer_id
JOIN   order_items oi ON oi.order_id = o.id
WHERE  c.region = 'MSK'
  AND  o.created_at > now() - interval '30 days'
GROUP  BY o.id, o.status, c.email, c.region
ORDER  BY total DESC;

CREATE INDEX IF NOT EXISTS idx_customers_region   ON customers(region);
CREATE INDEX IF NOT EXISTS idx_orders_created_at  ON orders(created_at);
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_order_items_order  ON order_items(order_id);

   SELECT c.conrelid::regclass AS tbl,
          a.attname            AS fk_column
   FROM   pg_constraint c
   JOIN   pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1]
   WHERE  c.contype = 'f'
     AND  NOT EXISTS (
            SELECT 1 FROM pg_index i
            WHERE  i.indrelid = c.conrelid
              AND  i.indkey[0] = c.conkey[1]);
