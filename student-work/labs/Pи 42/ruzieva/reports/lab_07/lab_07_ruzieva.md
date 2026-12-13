# Лабораторная работа №7 — Индексы, autovacuum и PgBouncer

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_07/lab_07.md).

Все SQL-опыты, размеры, планы, фактический autovacuum, SCRAM и нагрузка описаны в [pgbouncer_justification.md](pgbouncer_justification.md). Отдельно доступна [таблица индексов](index_comparison.md).

Распределение совпало: delivered=170033, cancelled=10098, shipped=10036, processing=5911, pending=3922. Ролевая модель №2 сохранена; поэтому приложение читает только 9833 активных заказа, а не 200000. Тесты нагрузки выполнены с одинаковой ролью и RLS; итоговый режим после session-эксперимента возвращён в transaction. Транспорт к серверу после №8 — TLS require.

08.12.2026 подключение DBeaver к 6432 также проверено: app_backend, eshop, 9833 заказа по RLS, backend TLS=true/TLSv1.3. [SQL](gui_pool_verification.sql), [результат GUI](evidence/gui_03_pool_RLS_TLS_result.png), [настройки](evidence/gui_01_pool_settings.png). Все обязательные технические пункты подтверждены; обратный составной индекс опционален и пропущен.


## Чек-лист первичного задания

- [x] Статусы перераспределены, числа совпали с эталоном 0.2, выполнен `VACUUM ANALYZE orders`.
- [x] Частичный индекс `idx_orders_active` создан; его размер сравнён с полным; `EXPLAIN` для `'pending'` показывает `Bitmap Index Scan` или `Index Scan` по `idx_orders_active`.
- [x] `idx_orders_status_created` создан; планы до и после сравнены по Buffers; объяснено правило порядка столбцов.
- [x] `idx_order_items_product` создан через `CONCURRENTLY`, `indisvalid = true`; планы до и после сравнены.
- [x] Показано, что `idx_customers_email_lower` используется только для `LOWER(email) = …`.
- [x] `autovacuum_vacuum_scale_factor = 0.01` выставлен на `orders`; показан рост `autovacuum_count` после превышения нового порога.
- [x] PgBouncer запущен на порту 6432; `SELECT count(*)` через 6432 работает.
- [x] `SHOW POOLS` показывает пул `eshop` с `cl_active > 0`.
- [x] Таблица из 3.6 заполнена; через PgBouncer backend-процессов ≤ 15.
- [x] `pgbouncer_justification.md` создан с измеренными числами.

## Доказательства запуска

- [00_counts.txt](evidence/00_counts.txt)
- [01_initial_indexes.txt](evidence/01_initial_indexes.txt)
- [02_distribution.txt](evidence/02_distribution.txt)
- [03_pending_no_status_index.txt](evidence/03_pending_no_status_index.txt)
- [04_full_index.txt](evidence/04_full_index.txt)
- [05_pending_full_index.txt](evidence/05_pending_full_index.txt)
- [06_index_sizes.txt](evidence/06_index_sizes.txt)
- [07_partial_index.txt](evidence/07_partial_index.txt)
- [08_pending_partial.txt](evidence/08_pending_partial.txt)
- [09_delivered.txt](evidence/09_delivered.txt)
- [10_compound_before.txt](evidence/10_compound_before.txt)
- [11_compound.txt](evidence/11_compound.txt)
- [12_compound_after.txt](evidence/12_compound_after.txt)
- [13_product_before.txt](evidence/13_product_before.txt)
- [14_concurrently.txt](evidence/14_concurrently.txt)
- [15_product_after.txt](evidence/15_product_after.txt)
- [16_lower_before.txt](evidence/16_lower_before.txt)
- [17_lower_index.txt](evidence/17_lower_index.txt)
- [18_lower_after.txt](evidence/18_lower_after.txt)
- [19_plain_email.txt](evidence/19_plain_email.txt)
- [20_unused_indexes.txt](evidence/20_unused_indexes.txt)
- [21_independent_lower.txt](evidence/21_independent_lower.txt)
- [22_autovacuum_before.txt](evidence/22_autovacuum_before.txt)
- [23_default_updates.txt](evidence/23_default_updates.txt)
- [24_default_after_2min.txt](evidence/24_default_after_2min.txt)
- [25_tuned_updates.txt](evidence/25_tuned_updates.txt)
- [26_autovacuum_poll.txt](evidence/26_autovacuum_poll.txt)
- [27_tuned_after.txt](evidence/27_tuned_after.txt)
- [28_manual_vacuum.txt](evidence/28_manual_vacuum.txt)
- [29_vacuumdb.log](evidence/29_vacuumdb.log)
- [30_direct_rls.txt](evidence/30_direct_rls.txt)
- [31_pool_connection.txt](evidence/31_pool_connection.txt)
- [32_admin_console.txt](evidence/32_admin_console.txt)
- [33_transaction_backends.txt](evidence/33_transaction_backends.txt)
- [33_transaction_pgbench.txt](evidence/33_transaction_pgbench.txt)
- [33_transaction_pools.txt](evidence/33_transaction_pools.txt)
- [34_direct_backends.txt](evidence/34_direct_backends.txt)
- [34_direct_pgbench.txt](evidence/34_direct_pgbench.txt)
- [34_direct_pools.txt](evidence/34_direct_pools.txt)
- [35_session_backends.txt](evidence/35_session_backends.txt)
- [35_session_pgbench.txt](evidence/35_session_pgbench.txt)
- [35_session_pools.txt](evidence/35_session_pools.txt)
- [36_final_config.txt](evidence/36_final_config.txt)
- [recheck_direct_activity.txt](evidence/recheck_direct_activity.txt)
- [recheck_direct_pgbench.txt](evidence/recheck_direct_pgbench.txt)
- [recheck_direct_pools.txt](evidence/recheck_direct_pools.txt)
- [recheck_session_activity.txt](evidence/recheck_session_activity.txt)
- [recheck_session_config.txt](evidence/recheck_session_config.txt)
- [recheck_session_pgbench.txt](evidence/recheck_session_pgbench.txt)
- [recheck_session_pools.txt](evidence/recheck_session_pools.txt)
- [recheck_transaction_activity.txt](evidence/recheck_transaction_activity.txt)
- [recheck_transaction_config.txt](evidence/recheck_transaction_config.txt)
- [recheck_transaction_pgbench.txt](evidence/recheck_transaction_pgbench.txt)
- [recheck_transaction_pools.txt](evidence/recheck_transaction_pools.txt)
- [session_client1.txt](evidence/session_client1.txt)
- [session_client2.txt](evidence/session_client2.txt)
- [transaction_client1.txt](evidence/transaction_client1.txt)
- [transaction_client2.txt](evidence/transaction_client2.txt)


## Регистр кириллицы и фактическая локаль

В выделенном кластере использована локаль C. Обязательный опыт LOWER(products.name) действительно использовал idx_products_name_lower с enable_seqscan=off, затем RESET, но вернул **0 строк**: на этом стенде lower('Товар 42') осталось 'Товар 42', что не равно указанному в задании 'товар 42'. Индекс корректно хранит именно вычисленное выражение; это не ошибка отсутствия товара 42. Диагностика datctype/исходного/нижнего регистра сохранена в `37_unicode_case_locale.txt` и `38_unicode_diagnostic.txt`. Глобальная локаль/столбцы не менялись ради подстановки ожидаемого результата. Для желаемого Unicode-поиска нужен согласованный Unicode-collation и совпадающее выражение индекса/запроса, либо нормализация данных; дополнительная схема здесь не внедрялась. Email ASCII-опыты дали ожидаемые 1/0 строк.

## Таблицы и расчёты F05 — 09.12.2026

[Таблица нагрузки](pgbouncer_justification.md) теперь содержит реальные backend, условия/время и источники того же прогона: transaction 10; direct 60 всего = 50 прямых + 10 sv_idle; повторный session 13 backend и 37 ожидающих, ещё sv_login=1. Расчётный лимит пула 15 не выдаётся за измерение.

[Размеры, ускорение и autovacuum](index_comparison.md): полный/частичный status-индекс 1 433 600 / 90 112 байт = 15,91; B-tree 157,847 / 9,894 ms = 15,95 раза. Три строки autovacuum: 0/1 → 1000/1 → 0/2 (dead/count), с точными логами и условиями. Повторная тяжёлая нагрузка для оформления таблиц не запускалась.
