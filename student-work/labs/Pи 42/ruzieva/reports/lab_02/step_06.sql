-- Кто имеет права на таблицу orders
SELECT grantee, privilege_type, is_grantable
FROM   information_schema.table_privileges
WHERE  table_name = 'orders'
ORDER  BY grantee;
