$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'Local-Environment.ps1')
$Sql=@'
SELECT version(),current_database(),current_user,inet_server_port();
SELECT (SELECT count(*) FROM customers) customers,(SELECT count(*) FROM products) products,(SELECT count(*) FROM orders) orders,(SELECT count(*) FROM order_items) order_items;
SELECT extname,extversion FROM pg_extension ORDER BY extname;
SELECT column_name,data_type,is_nullable,column_default FROM information_schema.columns WHERE table_name='customers' AND column_name IN('name','full_name','loyalty_points');
SELECT column_name,data_type,is_nullable,column_default FROM information_schema.columns WHERE table_name='orders' AND column_name IN('manager_id','confirmed_at');
SELECT indexrelid::regclass,indisvalid FROM pg_index WHERE indrelid IN('orders'::regclass,'order_items'::regclass) ORDER BY 1;
SELECT tablename,policyname,roles,cmd,qual,with_check FROM pg_policies ORDER BY tablename,policyname;
SELECT pg_get_viewdef('orders_summary'::regclass,true);
SELECT version,type,script,success FROM flyway_schema_history ORDER BY installed_rank;
SELECT name,setting,pending_restart FROM pg_settings WHERE name IN('ssl','shared_preload_libraries','log_min_duration_statement','archive_mode');
SELECT last_archived_wal,failed_count FROM pg_stat_archiver;
'@
& psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop -c $Sql
if($LASTEXITCODE -ne 0){throw 'SQL checks failed'}
Push-Location $PSScriptRoot
try {
    & flyway.cmd '-configFiles=flyway.toml' validate
    if($LASTEXITCODE -ne 0){throw 'Flyway validate failed'}
    & flyway.cmd '-configFiles=flyway.toml' info
    if($LASTEXITCODE -ne 0){throw 'Flyway info failed'}
} finally { Pop-Location }
. (Join-Path $PSScriptRoot 'Local-Environment.ps1') -User app_backend
& psql.exe -X -w 'host=127.0.0.1 port=55432 dbname=eshop user=app_backend sslmode=require' -c 'SELECT current_user,count(*) FROM orders; SELECT ssl FROM pg_stat_ssl WHERE pid=pg_backend_pid();'
if($LASTEXITCODE -ne 0){throw 'Direct app check failed'}
& psql.exe -X -w -p 6432 -d eshop -c 'SELECT current_user,count(*) FROM orders; SELECT ssl FROM pg_stat_ssl WHERE pid=pg_backend_pid();'
if($LASTEXITCODE -ne 0){throw 'Pooled app check failed'}
& psql.exe -X -w 'host=127.0.0.1 port=55432 dbname=eshop user=app_backend sslmode=disable' -c 'SELECT 1;'
if($LASTEXITCODE -eq 0){throw 'Expected no-TLS rejection did not occur'}
. (Join-Path $PSScriptRoot 'Local-Environment.ps1') -User pgbouncer_admin
& psql.exe -X -w -d pgbouncer -c 'SHOW POOLS;'
& psql.exe -X -w -d pgbouncer -c 'SHOW CONFIG;'
Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
Remove-Item Env:FLYWAY_PASSWORD -ErrorAction SilentlyContinue
Write-Output 'Read-only verification completed; the sslmode=disable rejection above is expected.'
