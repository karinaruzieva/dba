# Обоснование PgBouncer для eshop

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

Итоговый выбранный режим — **transaction**, порт 6432; сервер — 55432. max_client_conn=200, default_pool_size=10, min_pool_size=2, reserve_pool_size=5, reserve_pool_timeout=5 s. SCRAM userlist без BOM хранится локально, настоящий хэш не опубликован. Включено max_prepared_statements=200. После №8 server_tls_sslmode=require; подтверждено TLS от пулера к PostgreSQL.

## Измерения

Все варианты используют app_backend, одинаковые политики RLS и один select.sql: COUNT pending. Суперпользователь видит 200000 заказов, app_backend — 9833 активных; COUNT pending — 3922. Запрет RLS не снимался ради ожидаемых 200000. Сравнение TPS относится к доступному набору этой роли.

| Подключение | Клиенты / потоки / длительность | TPS | Средняя latency, ms | Наблюдавшиеся backend PostgreSQL | Момент/условия наблюдения (07.12.2026, MSK) | Источник |
|---|---|---:|---:|---|---|---|
| PgBouncer transaction :6432 | 50 / 4 / 30 s | 871.725387 | 57.358 | 10 app_backend | 21:48:06.408686; нагрузка идёт, active=6; SHOW POOLS: sv_active=10 | [pgbench](evidence/recheck_transaction_pgbench.txt), [activity](evidence/recheck_transaction_activity.txt), [POOLS](evidence/recheck_transaction_pools.txt) |
| Прямое :55432 | 50 / 4 / 30 s | 873.409179 | 57.247 | 60 app_backend = 50 прямых + 10 простаивающих пулерных | 21:48:34.973926; одновременно SHOW POOLS в 21:48:34 даёт sv_idle=10, cl_active=0 | [pgbench](evidence/recheck_direct_pgbench.txt), [activity](evidence/recheck_direct_activity.txt), [POOLS](evidence/recheck_direct_pools.txt) |
| PgBouncer session :6432 | 50 / 4 / 30 s | 679.222341 | 73.614 | 13 зарегистрированных app_backend; в POOLS ещё sv_login=1 | 21:49:32.573281; SHOW POOLS: sv_active=13, cl_waiting=37 в 21:49:32 | [pgbench](evidence/recheck_session_pgbench.txt), [activity](evidence/recheck_session_activity.txt), [POOLS](evidence/recheck_session_pools.txt) |


Ранние прогоны 33/34/35 тоже сохранены. Поскольку дискретный первый замер прямого прогона захватил только часть времени подключения (31 backend, затем уже 10 простаивающих пулерных), сравнение повторено с непрерывными наблюдателями psql `\watch 1`. Канонические новые логи `recheck_*_activity/pools` фиксируют время, состояние и application_name. Это имя может остаться pgbench и у простаивающих пулерных соединений: во время прямого прогона 60 total_app_backends = 50 прямых + 10 sv_idle пулера, подтверждено сопоставлением SHOW POOLS и activity по времени. В transaction наблюдалось 10 серверных соединений, в повторном session-прогоне — 13 зарегистрированных backend и 37 ожидающих (ещё sv_login=1); в начале очередь была ещё больше, пока открывались соединения. Число клиентов из -c само по себе не выдаётся за наблюдение 50 backend. Новые прогоны выполнены после №8/№10, с TLS и объектным аудитом чтения orders; это иной этап конфигурации, чем ранние прогоны без этих затрат.

В transaction число серверных соединений ограничивается пулом 10 (+5 резерв); в session соединение закреплено за клиентом; конфигурационный предел 10+5 не является измерением фактически открытых backend. cl_waiting/backends приведены в непрерывных логах. Пулер в простом локальном тесте не обязан улучшать TPS: дополнительный сетевой переход и диспетчеризация могут увеличить latency. Выбор обоснован ограничением числа процессов и защитой max_connections, а не обещанием ускорения любого SELECT.

Оценка памяти, **не замер**: при 5–10 МБ на backend 50 процессов дают 250–500 МБ, 10 — 50–100 МБ, 15 — 75–150 МБ; память самого PgBouncer и shared_buffers в эту оценку не включены.

## SET и SQL PREPARE

В transaction клиент 2 реально увидел work_mem=64MB клиента 1; SQL EXECUTE получил SQLSTATE 26000, prepared statement q does not exist после занятия исходного backend другим клиентом. RESET ALL и закрытие соединений вернули временные изменения. В session параметр другого клиента не переносится, PREPARE/EXECUTE работает на закреплённом соединении. Логи обоих клиентов сохранены. Подготовленные запросы протокола JDBC/Npgsql отличаются от SQL-команд PREPARE и могут поддерживаться при max_prepared_statements>0; этот опыт касается именно SQL.

| Режим | Возврат соединения | Возможности и ограничения | Применение |
|---|---|---|---|
| session | после отключения клиента | Сессионные SET, SQL PREPARE, temp tables, LISTEN сохраняются; долгие клиенты занимают пул | Приложения с сессионным состоянием |
| transaction | после транзакции | SET LOCAL внутри транзакции; нет гарантии сессионного состояния/SQL PREPARE между транзакциями | Короткие независимые транзакции |
| statement | после оператора | Многооператорные транзакции недопустимы | Простые autocommit-запросы |

## Индексы и autovacuum

| Опыт | Execution Time, ms | Верхний hit+read, страниц | Узлы/индексы |
|---|---:|---:|---|
|03_pending_no_status_index.txt|157.847|3717|Parallel Seq Scan on orders|
|05_pending_full_index.txt|9.894|1650|Bitmap Heap Scan on orders; Bitmap Index Scan on idx_orders_status|
|08_pending_partial.txt|14.813|1649|Bitmap Heap Scan on orders; Bitmap Index Scan on idx_orders_active|
|09_delivered.txt|67.852|3717|Seq Scan on orders|
|10_compound_before.txt|4.392|194|Bitmap Heap Scan on orders; Bitmap Index Scan on idx_orders_active; Bitmap Index Scan on idx_orders_created_at|
|12_compound_after.txt|1.075|151|Index Scan using idx_orders_status_created on orders|
|13_product_before.txt|191.399|5000|Parallel Seq Scan on order_items|
|15_product_after.txt|7.246|572|Bitmap Heap Scan on order_items; Bitmap Index Scan on idx_order_items_product|
|16_lower_before.txt|21.239|217|Seq Scan on customers|
|18_lower_after.txt|1.208|3|Index Scan using idx_customers_email_lower on customers|
|19_plain_email.txt|0.362|2|Index Scan using customers_email_key on customers|

Полный status-индекс заменён частичным idx_orders_active для pending/processing. Составной (status,created_at) обслуживает равенство и диапазон. product_id проиндексирован CONCURRENTLY и indisvalid=true. LOWER(email) используется для выражения, а обычный email с другим регистром возвращает 0 строк. LOWER(products.name) проверен с enable_seqscan=off, затем RESET; обычный индекс name не хранит результат LOWER. Неиспользуемые индексы перечислены без автоматического удаления. Обратный порядок составного индекса пропущен как опциональный.

На исходном пороге 40050 после 1000 обновлений autovacuum_count остался 1, n_dead_tup=1000 через 2 минуты. После настройки 0.01/0.005 и ещё 4000 обновлений реальный счётчик вырос до 2, n_dead_tup=0; новый порог 2050. Ручной VACUUM и vacuumdb выполнены отдельно; рост ручного vacuum_count не принимался за autovacuum.

Подключение DBeaver к 6432 выполнено 08.12.2026: app_backend, COUNT=9833, backend TLS=true, TLSv1.3. [Параметры](evidence/gui_01_pool_settings.png), [реальный результат](evidence/gui_03_pool_RLS_TLS_result.png).


## Регистр кириллицы и фактическая локаль

В выделенном кластере использована локаль C. Обязательный опыт LOWER(products.name) действительно использовал idx_products_name_lower с enable_seqscan=off, затем RESET, но вернул **0 строк**: на этом стенде lower('Товар 42') осталось 'Товар 42', что не равно указанному в задании 'товар 42'. Индекс корректно хранит именно вычисленное выражение; это не ошибка отсутствия товара 42. Диагностика datctype/исходного/нижнего регистра сохранена в `37_unicode_case_locale.txt` и `38_unicode_diagnostic.txt`. Глобальная локаль/столбцы не менялись ради подстановки ожидаемого результата. Для желаемого Unicode-поиска нужен согласованный Unicode-collation и совпадающее выражение индекса/запроса, либо нормализация данных; дополнительная схема здесь не внедрялась. Email ASCII-опыты дали ожидаемые 1/0 строк.

## Расчёты и размеры — уточнение 09.12.2026

Исходный опыт 07.12.2026 на 200000 orders, роль postgres, запрос pending; последовательные одиночные планы, не статистический benchmark.

| Показатель | Значение | Источник |
|---|---:|---|
| Без status B-tree, Execution Time | 157,847 ms | [план 03](evidence/03_pending_no_status_index.txt) |
| Полный status B-tree, Execution Time | 9,894 ms | [план 05](evidence/05_pending_full_index.txt) |
| Ускорение этого опыта | 157,847 / 9,894 = **15,95 раза** | отношение двух измерений выше |
| Полный idx_orders_status | **1 433 600 байт** | [размеры](evidence/06_index_sizes.txt) |
| Частичный idx_orders_active | **90 112 байт** | [размеры](evidence/06_index_sizes.txt) |
| Полный / частичный размер | 1 433 600 / 90 112 = **15,91 раза** | тот же исторический этап |

Полный индекс затем заменён частичным: это размеры двух последовательных состояний, а не двух одновременно существующих финальных объектов. Кэш/планировщик влияют на время; ускорение не переносится на другой стенд и не означает, что частичный индекс всегда быстрее полного.

## Трёхстрочная таблица autovacuum

| Момент | n_dead_tup | autovacuum_count | Порог / условия | Источник |
|---|---:|---:|---|---|
| До обновлений | 0 | 1 | исходный порог 50 + 0,2 × 200000 = 40050 | [22_autovacuum_before](evidence/22_autovacuum_before.txt) |
| После 1000 обновлений | 1000 | 1 | старый порог; ожидание 2 минуты | [24_default_after_2min](evidence/24_default_after_2min.txt) |
| После ещё 4000 обновлений | 0 | 2 | новый порог 50 + 0,01 × 200000 = 2050; scale_factor=0.01 / analyze=0.005 | [27_tuned_after](evidence/27_tuned_after.txt) |

Рост 1→2 относится именно к autovacuum_count. Последующий ручной VACUUM/vacuumdb проверен отдельно, его vacuum_count не подставлялся в эту таблицу. [Машинный пересчёт по сохранённым логам](../../verification/review_fix/F05_calculations.json).

## Уточнение сопоставимости session-измерений

Значения «15 backend / 35 ожидающих» не подтверждаются как единый снимок повторного прогона с TPS 679,222341. Поэтому в таблице стоят фактические **13 / 37**, ещё одно соединение было в sv_login. В раннем опыте [35_session_backends](evidence/35_session_backends.txt) наблюдались 15 backend в 21:28:34/41, а [35_session_pools](evidence/35_session_pools.txt) тогда уже показывает 15 sv_idle после завершения нагрузки; более ранний снимок 21:28:18 показывает 14 sv_active / 36 cl_waiting / 1 sv_login. Эти разные моменты не объединяются в придуманное измерение 15/35. Старые журналы сохранены.
