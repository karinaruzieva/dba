# Отчёт о состоянии eshop — лабораторная №5

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Замер:** 07.12.2026 21:18:29+03; PostgreSQL 18.7; роль postgres; исходный малый набор, до генератора №6.

## Соединения и кэш

Клиентских соединений: 1 из max_connections=210; active=1 (сам мониторинг), idle in transaction=0 после завершения опытов. Cache hit ratio=99.97%. В блокировочном опыте отдельно зафиксированы реальные PID, idle in transaction, Lock/transactionid и pg_blocking_pids. pg_cancel_backend на idle-блокировщике не освободил строку; ROLLBACK снял блокировку. При отмене активного pg_sleep транзакция перешла в aborted, блокировки освобождены, затем выполнен ROLLBACK.

## VACUUM products

| Момент | n_live_tup | n_dead_tup | dead_pct | Размер heap, байт |
|---|---:|---:|---:|---:|
| До UPDATE |3|0|0.00%|8192|
| После 20 UPDATE каждой строки |3|60|95.24%|8192|
| После VACUUM ANALYZE |3|0|0.00%|8192|
| После VACUUM FULL |3|0|0.00%|8192|

В таблице хватало одной страницы, поэтому размер не вырос и FULL не уменьшил его. Autovacuum временно отключался только на products и восстановлен RESET. Не следует трактовать n_dead_tup как точный физический bloat в байтах.

## Все таблицы и индексы

Ниже — фактические снимки, включая n_live_tup/n_dead_tup, dead_pct, last_autovacuum, seq_scan/idx_scan, перечень idx_scan=0 и размеры. Нулевой idx_scan на недавно созданной БД не основание удалять PK/UNIQUE.

```text
TIME 2026-12-07T18:18:26.302245+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
    relname    | seq_scan | idx_scan | n_live_tup | n_dead_tup | dead_pct |          last_vacuum          | last_autovacuum | last_autoanalyze 
---------------+----------+----------+------------+------------+----------+-------------------------------+-----------------+------------------
 audit_log     |        1 |        0 |          0 |          0 |          |                               |                 | 
 customers     |        5 |        0 |          3 |          0 |      0.0 |                               |                 | 
 order_items   |        5 |        0 |          4 |          0 |      0.0 |                               |                 | 
 orders        |        8 |        0 |          3 |          3 |     50.0 |                               |                 | 
 price_history |        1 |        0 |          0 |          0 |          |                               |                 | 
 products      |       26 |        0 |          3 |          0 |      0.0 | 2026-12-07 21:18:24.046596+03 |                 | 
(6 rows)


EXIT 0

TIME 2026-12-07T18:18:26.945488+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
  table_name   |     index_name      | idx_scan | index_size 
---------------+---------------------+----------+------------
 order_items   | order_items_pkey    |        0 | 16 kB
 customers     | customers_email_key |        0 | 16 kB
 customers     | customers_pkey      |        0 | 16 kB
 orders        | orders_pkey         |        0 | 16 kB
 products      | products_pkey       |        0 | 16 kB
 audit_log     | audit_log_pkey      |        0 | 8192 bytes
 price_history | price_history_pkey  |        0 | 8192 bytes
(7 rows)


EXIT 0

TIME 2026-12-07T18:18:27.378190+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
 cache_hit_pct 
---------------
         99.97
(1 row)


EXIT 0

TIME 2026-12-07T18:18:27.733793+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
                                              config_file                                              
-------------------------------------------------------------------------------------------------------
 C:/Users/Honor/Documents/Codex/2026-12-07/files-mentioned-by-the-user-dba/work/pgdata/postgresql.conf
(1 row)

                                    data_directory                                     
---------------------------------------------------------------------------------------
 C:/Users/Honor/Documents/Codex/2026-12-07/files-mentioned-by-the-user-dba/work/pgdata
(1 row)

 logging_collector 
-------------------
 on
(1 row)

      pg_current_logfile       
-------------------------------
 log/postgresql-2026-12-07.log
(1 row)


EXIT 0

TIME 2026-12-07T18:18:28.014551+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
                                                 sourcefile                                                 |            name            | setting | applied | error 
------------------------------------------------------------------------------------------------------------+----------------------------+---------+---------+-------
 C:/Users/Honor/Documents/Codex/2026-12-07/files-mentioned-by-the-user-dba/work/pgdata/postgresql.conf      | logging_collector          | on      | t       | 
 C:/Users/Honor/Documents/Codex/2026-12-07/files-mentioned-by-the-user-dba/work/pgdata/postgresql.auto.conf | log_min_duration_statement | 500     | t       | 
 C:/Users/Honor/Documents/Codex/2026-12-07/files-mentioned-by-the-user-dba/work/pgdata/postgresql.auto.conf | log_lock_waits             | on      | t       | 
(3 rows)


EXIT 0
```

## Журналирование и рекомендации

logging_collector=on, log_min_duration_statement=500 ms, log_lock_waits=on, log_temp_files=10240 kB, log_autovacuum_min_duration=250 ms. Значения проверены через pg_file_settings. Запрос pg_sleep(0.7) найден в реальном журнале; ожидание длительнее deadlock_timeout=1 s оставило `still waiting for`. [Строки журнала](evidence/13_server_log_excerpt.txt).

Выбранные учебные пороги: cache hit <99% — исследовать характер нагрузки; dead_pct>10% устойчиво — проверить VACUUM и длинные снимки; idle in transaction>60 s — расследовать, >5 min — эскалировать; использование >80% max_connections — предупреждение. Это предложения, не настроенные внешние алерты. При пустых таблицах dead_pct NULL, деление на ноль предотвращено.

## Дополнительный замер F04 — 09.12.2026

**Медленных выполнений SQL в текущем логе: 25 при пороге ≥500 ms.** Из них eshop — 10; общее число включает все БД выделенного экземпляра, в том числе проверочные. Это число записей выполнения, не количество различных нормализованных запросов.

Подсчитано 2026-12-09 20:48:06.427544+03. Действующий файл: **D:\dba-work\Ruzieva_DBA_20261207\review_20261209\pgdata\log\postgresql-2026-12-09.log** (SQL pg_current_logfile=postgresql-2026-12-09.log). Полный зафиксированный префикс файла: байты **[0, 168060)**, 784 полных строк; от 2026-12-09 20:21:55 MSK до 2026-12-09 20:46:33 MSK. SHA-256 снимка: **ec605d6f6de443ac8a23c188ffde6a39dd0648a8e28d51dbaabd7fdab362f33c**. Журнал продолжает дописываться; число относится к этим границам, не к будущему размеру файла. Не приписывается старому снимку 07.12.

Метод: учитывать только записи LOG с duration: N ms и тегом statement: либо execute …:, где N≥500. Исключить AUDIT, parse/bind, checkpoint/background/vacuum и продолжения CONTEXT/STATEMENT. Многострочный SQL считается один раз по строке длительности. Независимый разбор тела LOG дал те же номера строк. [Воспроизводимый счётчик](../../verification/review_fix/count_slow_queries.py), [границы и итог](../../verification/review_fix/F04_slow_count.json), [CSV без текста потенциально чувствительного SQL](../../verification/review_fix/F04_slow_records.csv). Сырой снимок сохранён приватно по пути из JSON.

Ограничение полноты: 09.12 с 20:38:35 до 20:42:55 MSK после запуска через Node detached сообщения backend не попадали в журнал; штатный перезапуск через Python восстановил запись, [контрольный pg_sleep и RAISE LOG](../../verification/review_fix/storage_logging_probe.txt). Число выше достоверно для **реально присутствующих записей файла**, пропущенные запросы не реконструировались.

Исторический снимок 07.12.2026 21:18:29+03: **самая долгая idle-транзакция — не применимо: 0 таких транзакций**. Индексов с idx_scan=0 — **7**, пересчитано по сохранённой выше таблице, а не по современной статистике: [проверка семи строк](../../verification/review_fix/F04_historical_zero_indexes.json).
