# Запуск и перенос учебного стенда

Рузиева Карина Андреевна, ПИ 4-2. Актуализация 09.12.2026.

## Текущая машина: готовая рабочая среда

Рабочий каталог:
D:/dba-work/Ruzieva_DBA_20261207/outputs/Ruzieva_DBA.

~~~powershell
Set-Location 'D:\dba-work\Ruzieva_DBA_20261207\outputs\Ruzieva_DBA'
& .\Start-Lab.ps1
& .\Verify.ps1
~~~

Проверяется выделенный PostgreSQL 18.7 на 127.0.0.1:55432 и PgBouncer 1.26.1 на 6432. Пароли подгружаются из локального work/private/credentials.json без печати. Work/pgdata — junction на D:/dba-work/Ruzieva_DBA_20261207/storage/review_20261209/pgdata. Каталог D, исходный work и установки PostgreSQL/Flyway/PgBouncer нужны для работы; их не удалять. Сервер 5432 к этому стенду не относится.

[Новый результат Verify](verification/review_fix/Verify_actual.txt), [полная текущая схема](verification/review_fix/final_live_catalog.txt), [TLS/RLS пула](verification/review_fix/final_pool_TLS_RLS.txt). Отказ sslmode=disable ожидаемый. Start-Lab не восстанавливает утраченную БД; он запускает сохранённую среду.

## Что передать для другой машины

Отчётный ZIP содержит исходники/отчёты/SQL/конфиги и доказательства. Он **не содержит автономный сервер**. Отдельно передать именно **eshop_final_FIXED_20261209.dump** из D:/dba-work/Ruzieva_DBA_20261207/storage/review_20261209. Размер/точный SHA-256 — [манифест](verification/backup_files.json), [проверенный полный restore](verification/review_fix/final_restore_verified.json).

Способ передачи: после выбора получателя — закрытый согласованный канал или локальный носитель, отдельный файл дампа и отчётный ZIP. После копирования сравнить Get-FileHash -Algorithm SHA256 с манифестом. Внешней передачи сейчас не было. При необходимости ранних форматов №3 передать конкретные файлы по [таблице копий](BACKUPS_MANIFEST.md), а не весь work.

**Не передавать публично:** credentials.json, private globals, userlist с настоящими хэшами, server.key, весь PGDATA и WAL/basebackup. Новая машина получает свои новые пароли и сертификат. Файл roles_restore_FIXED.sql экспортирован с --no-role-passwords; он не содержит настоящих паролей/хэшей.

## Восстановление на другом Windows-компьютере

Процедура для **нового изолированного учебного кластера**. На текущей машине эти команды повторно не выполнялись и не нужны. Не подставлять PGDATA существующей службы и не восстанавливать поверх чужой БД.

1. Установить PostgreSQL той же основной версии 18 (в проверенном стенде 18.7), pgcrypto и pg_stat_statements. Для схемы/аудита требуется совместимый с PostgreSQL 18 pgAudit; разрешение преподавателя на Windows-сборку курса сообщено пользователем. На другой ОС нужна совместимая сборка для этой ОС, DLL Windows непереносима. Установить Flyway OSS 10.22.0 для воспроизведения команд и, если нужен пулер, PgBouncer. Текущий Flyway предупреждает о непроверенном им PG18; это предупреждение не скрыто.
2. Распаковать FIXED ZIP. Выбрать **новые** локальные каталоги с достаточным местом и ограниченным доступом текущего пользователя, SYSTEM/Administrators. Пример переменных ниже: пути к бинарникам изменить под реальные установки. Убедиться, что порты 55432/6432 свободны; существующие службы не останавливать.
3. Создать новый кластер с интерактивным вводом нового пароля:

~~~powershell
$PgBin='D:\PostgreSQL\18\bin'
$DemoRoot='D:\Ruzieva_DBA_Demo'
$NewData=Join-Path $DemoRoot 'data'
$Reports='D:\Ruzieva_DBA_Demo\Ruzieva_DBA'
$Dump=Join-Path $DemoRoot 'eshop_final_FIXED_20261209.dump'
& "$PgBin\initdb.exe" -D $NewData -U postgres --encoding=UTF8 --locale=C --auth=scram-sha-256 -W
if($LASTEXITCODE -ne 0){throw 'initdb failed; do not overwrite existing data'}
~~~

4. До старта добавить в postgresql.conf нового кластера:

~~~conf
port=55432
listen_addresses='127.0.0.1'
shared_preload_libraries='pg_stat_statements,pgaudit'
logging_collector=on
log_directory='log'
log_filename='postgresql-%Y-%m-%d.log'
log_line_prefix='%m [%p] user=%u db=%d app=%a '
log_min_duration_statement=500
log_lock_waits=on
timezone='Europe/Moscow'
ssl=on
ssl_cert_file='server.crt'
ssl_key_file='server.key'
~~~

Создать **новый** локальный тестовый сертификат в новом PGDATA (OpenSSL должен быть установлен; ключ не выводить и не публиковать):

~~~powershell
openssl req -new -x509 -nodes -days 365 -newkey rsa:2048 -subj '/CN=localhost' -keyout (Join-Path $NewData 'server.key') -out (Join-Path $NewData 'server.crt')
if($LASTEXITCODE -ne 0){throw 'certificate creation failed'}
~~~

Ограничить ACL server.key текущей учётной записью, SYSTEM и Administrators; процесс PostgreSQL должен иметь READ. Самоподписанный сертификат соответствует учебному sslmode=require: проверяется шифрование, не доверенная CA. Для verify-full нужна отдельная доверенная CA и проверка имени.

В новом pg_hba.conf поставить **до общих правил**:

~~~conf
hostnossl eshop app_backend 127.0.0.1/32 reject
hostssl  eshop app_backend 127.0.0.1/32 scram-sha-256
host     all   postgres    127.0.0.1/32 scram-sha-256
~~~

Сохранить остальные локальные правила initdb с SCRAM. Не включать trust. Для восстановления логического дампа не нужны старые archive_command и старый D:/dba-work. Чтобы демонстрировать №3/WAL на новой машине, отдельно создать свой WAL-архив, включить wal_level=replica/archive_mode=on/archive_timeout=60 и настроить archive_command на **свой** каталог; проверить новый WAL. Старый снимок basebackup этим не заменяется.

5. Запустить **новый** postgres скрыто, с корректно наследуемыми потоками (в исходной среде Node detached нарушал журналирование backend; этот способ соответствует проверенному запуску через обычные перенаправленные потоки):

~~~powershell
Start-Process -FilePath "$PgBin\postgres.exe" -ArgumentList @('-D',$NewData) -WindowStyle Hidden -RedirectStandardOutput (Join-Path $DemoRoot 'postgres_stdout.log') -RedirectStandardError (Join-Path $DemoRoot 'postgres_stderr.log') | Out-Null
& "$PgBin\pg_isready.exe" -h 127.0.0.1 -p 55432
~~~

Дождаться accepting connections, при ошибке читать новый log. Пароль postgres вводить через запрос psql -W либо свой приватный PgPass с ограниченными ACL; не записывать в публикуемые TOML/скрипты. Для интерактивных команд ниже используются -W:

~~~powershell
& "$PgBin\psql.exe" -X -W -h 127.0.0.1 -p 55432 -U postgres -d postgres -v ON_ERROR_STOP=1 -f (Join-Path $Reports 'reports\lab_10\roles_restore_FIXED.sql')
if($LASTEXITCODE -ne 0){throw 'role restore failed'}
& "$PgBin\createdb.exe" -W -h 127.0.0.1 -p 55432 -U postgres -T template0 eshop
if($LASTEXITCODE -ne 0){throw 'create a new database; do not overwrite an existing one'}
& "$PgBin\pg_restore.exe" -W -h 127.0.0.1 -p 55432 -U postgres --exit-on-error --no-tablespaces -d eshop $Dump
if($LASTEXITCODE -ne 0){throw 'restore failed'}
~~~

Роли сначала нужны для восстановления GRANT/политик. postgres уже существует, его CREATE исключён из опубликованного role-экспорта; остальные роли рассчитаны на свежий кластер. В дампе есть ownership/ACL: не применять --no-acl, если проверяется именно ролевая модель. Копия без --no-tablespaces могла бы зависеть от таблицпространств другой машины.

6. Назначить **новые** пароли login-ролям интерактивно: открыть psql как postgres и выполнить отдельно команды ниже. Пользоваться запросами пароля, не вставлять значения в SQL-историю:

~~~text
\password postgres
\password app_backend
\password analyst_ivanova
\password analyst_petrov
\password repl_user
~~~

Назначение NOLOGIN-профилей eshop_app/eshop_readonly/eshop_manager не менять. pg_dump не переносит секреты кластерных ролей.

7. Проверить SQL: количества 20000/1000/200000/600000; customers.full_name без старого name; актуальное orders_summary; valid/ready индексы; политики RLS и права manager на шесть таблиц/sequence. [Контрольные запросы](verification/review_fix/final_live_catalog.txt), [ACL](reports/lab_02/evidence/final_privileges.json), [тест manager с ROLLBACK](reports/lab_02/test_F01_manager_six_tables.sql). Приложение с новым паролем должно видеть 9833 заказа через TLS, а sslmode=disable — отказ HBA. [Эталон прямого результата](verification/review_fix/final_direct_TLS_RLS.txt).

8. Flyway использовать только для validate/info восстановленной версии 008. Перейти в $Reports, создать свой локальный TOML по корневому flyway.toml, выставить фактические host/port/database, без пароля. Пароль передать через приватное окружение FLYWAY_PASSWORD или интерактивный штатный запрос CLI; удалить переменную после работы. **Не запускать baseline/migrate поверх восстановленной истории ради повторения лабораторных.** Одни V002–V008 не создают исходную схему, BASELINE 1 её не создаёт. Для V003-плана нужна отдельная БД до V003, не эта финальная копия.

## PgBouncer на другой машине

Этот блок нужен для демонстрации №7 после восстановления PostgreSQL; одних отчётов недостаточно.

- Взять reports/lab_07/pgbouncer.ini и заменить пути auth_file/logfile/pidfile на **свои приватные локальные** файлы. База eshop должна указывать 127.0.0.1:55432; listen_addr=127.0.0.1, listen_port=6432, transaction, max_client_conn=200, default_pool_size=10, reserve_pool_size=5, reserve_pool_timeout=5, server_tls_sslmode=require.
- Создать приватный userlist для нового пароля app_backend. Под суперпользователем считать rolpassword **в файл с закрытыми ACL**, а не в отчёт/терминал. Формат строки: двойные кавычки вокруг имени и SCRAM-verifier. Для административного доступа создать отдельную локальную роль pgbouncer_admin (NOLOGIN допустим, она используется консолью пула), задать ей новый пароль через \password и аналогично внести verifier; admin_users=pgbouncer_admin. Не использовать старые настоящие хэши с исходной машины.
- Проверить UTF-8 без BOM и private ACL файла; запуск: Start-Process -FilePath '<установленный pgbouncer.exe>' -ArgumentList @('<свой pgbouncer.ini>') -WindowStyle Hidden.
- psql -h 127.0.0.1 -p 6432 -U pgbouncer_admin -d pgbouncer -W -c 'SHOW CONFIG;' и SHOW POOLS должны показать выбранные параметры. Вход app_backend через 6432 должен вернуть COUNT=9833 и backend TLS=true/TLSv1.3. Для прямого теста noSSL использовать **55432**: клиентский TLS до PgBouncer и TLS от него к PostgreSQL — разные соединения.

На другой машине старые Local-Environment.ps1/Start-Lab.ps1/Verify.ps1 не переносимы без изменения привязанных путей. Приведённая процедура отделена от готового запуска на исходной машине. Исторические результаты, GUI-снимки и эксперименты не объявляются повторно выполненными только по факту восстановления.

F02 (контакты) и F03 (будущие окно/ответственный) остаются незаполненными; восстановление технического стенда их не заменяет. Публикация, LMS и устная защита не выполнены.
