# Лабораторная работа №5 — Мониторинг, блокировки, VACUUM и логи

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_05/lab_05.md).

[Числовой db_health_report.md](db_health_report.md) содержит все показатели и исходные снимки.

Выполнены отдельные соединения blocker/waiter/monitor с BEGIN/ROLLBACK, наблюдение фоновых процессов и ожидающего UPDATE. Сохранены реальные PID и состояния до/после cancel idle-блокировщика и ROLLBACK. Отдельно проверена отмена активного запроса. После опытов открытые транзакции закрыты.

## Самостоятельные ответы

1. Топ-5 dead_pct выполнен и сохранён в `12_health.txt`: orders на этом этапе — 3 мёртвые версии, 50%; products/order_items/customers — 0%; у пустых таблиц процент NULL. Формула: 100*n_dead_tup/NULLIF(n_live_tup+n_dead_tup,0).
2. При log_lock_waits=on воспроизведено ожидание свыше 2 секунд; реальная строка `still waiting for` сохранена.
3. Lock — ожидание тяжёлой блокировки транзакции/таблицы/строки; LWLock — внутренний краткоживущий механизм синхронизации структур PostgreSQL; IO — ожидание ввода-вывода. Одинаковая длительность ожидания не делает эти причины взаимозаменяемыми.
4. pg_cancel_backend отменяет текущий активный оператор. Ошибка прерывает транзакцию, поэтому блокировки активного блокировщика освобождаются, а соединение ждёт ROLLBACK. Для idle in transaction текущего оператора нет: cancel вернул true, но блокировка сохранилась, что реально проверено.


## Чек-лист первичного задания

- [x] Блокировка смоделирована: запрос из 1.3 показал `blocker_pid` в состоянии `idle in transaction`.
- [x] Показано, что `pg_cancel_backend` на блокировщике **не** снимает блокировку, и объяснено почему.
- [x] Блокировка снята через `ROLLBACK` или `pg_terminate_backend`.
- [x] Мёртвые строки созданы и убраны `VACUUM ANALYZE products`; размеры до и после `VACUUM` и `VACUUM FULL` записаны и объяснены.
- [x] `log_min_duration_statement = 500ms` применён; медленный запрос найден в логе.
- [x] `db_health_report.md` заполнен числами.

## Доказательства запуска

- [00_counts.txt](evidence/00_counts.txt)
- [01_logging.log](evidence/01_logging.log)
- [02_blocker.log](evidence/02_blocker.log)
- [03_waiter.log](evidence/03_waiter.log)
- [04_activity.txt](evidence/04_activity.txt)
- [05_who_blocks.txt](evidence/05_who_blocks.txt)
- [06_cancel_idle.txt](evidence/06_cancel_idle.txt)
- [07_after_rollback.txt](evidence/07_after_rollback.txt)
- [08_active_cancel.log](evidence/08_active_cancel.log)
- [09_active_cancel.txt](evidence/09_active_cancel.txt)
- [10_vacuum.txt](evidence/10_vacuum.txt)
- [11_statistics.txt](evidence/11_statistics.txt)
- [12_health.txt](evidence/12_health.txt)
- [13_server_log_excerpt.txt](evidence/13_server_log_excerpt.txt)

## Уточнение F04 — 09.12.2026

В [db_health_report.md](db_health_report.md) добавлено общее число медленных выполнений SQL текущего журнала: **25 записей ≥500 ms** (eshop: 10) по отдельно датированному снимку 2026-12-09 20:48:06.427544+03. Границы байтов, SHA-256, метод и ограничение полноты журналирования указаны явно. Для старого снимка: idle-транзакций 0, максимальная длительность неприменима; индексов с idx_scan=0 — 7. Старые логи не переписаны.
