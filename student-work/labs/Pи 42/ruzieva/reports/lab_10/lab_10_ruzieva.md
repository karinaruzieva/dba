# Лабораторная работа №10 — Rollback, изменения схемы и итоговое обслуживание

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_10/lab_10.md).

## Миграционный инцидент

V005 с ADD manager_id INTEGER NOT NULL реально завершилась SQLSTATE 23502 на непустой orders. Из-за транзакционного rollback колонки и failed-записи в истории нет, info показал Pending. Файл отозван как .sql.bak; repair выполнен после отзыва, затем успешно применена V006: nullable колонка → backfill 0 → NOT NULL. Успех V005 не подделывался. Undo описан как альтернатива до forward fix; DROP manager_id поверх успешной V006 не запускался.

## V007/V008 и совместимость

V007 выполнена в точной последовательности задания. Фактически DEFAULT now() заполнил все 200000 старых строк одной временной меткой; `WHERE confirmed_at IS NULL` не выбрал строки (UPDATE 0). Совпадений confirmed_at=created_at — 0. После NOT NULL и DROP DEFAULT новые INSERT обязаны указывать confirmed_at; после V006 также нужен manager_id. Это не автоматически совместимо со старыми учебными вставками.

V008 создала full_name, перенесла name, добавила NOT NULL, переключила зависимое orders_summary до удаления name. Действующий R__ синхронно обновлён на c.full_name и повторно выполнен Flyway. Итог: full_name NOT NULL, name отсутствует. Один учебный файл с backfill/DROP не доказывает zero downtime при production-трафике: там нужны отдельные релизы, совместимость клиентов, лимиты ожидания и проверка блокировок. Формулировка «быстрое SET NOT NULL» не отменяет возможного сканирования и блокировки.

## Обслуживание и артефакты

idx_orders_total_amount создан CONCURRENTLY отдельной командой вне транзакции; indisvalid=true. Выполнены vacuumdb --full --analyze и reindexdb --concurrently, сохранён реальный вывод. [Настоящий статус Flyway](final_flyway_status.txt), [schema-only pg_dump](eshop_final_schema.sql), [актуальная ERD](erd.md), [итоговый отчёт с девятью разделами](../../eshop_project_report.md).

Таблица опасных/поэтапных способов и ответы к защите находятся в итоговом отчёте и [defense_answers.md](../../defense_answers.md). Устная защита и фиксация преподавателем в LMS не пройдены автоматически. Сдача/публикация внешним системам не выполнялась.


## Чек-лист первичного задания

- [x] V006–V008 (исправление, ADD NOT NULL, RENAME COLUMN) — applied, Success; V005 отозвана.
- [x] `idx_orders_total_amount` создан CONCURRENTLY; `indisvalid = true`.
- [x] `vacuumdb --full` выполнен; `reindexdb --concurrently` выполнен.
- [x] `flyway info` — все актуальные миграции Applied/Success; failed-записей нет.
- [x] `eshop_project_report.md` — все разделы заполнены.
- [ ] Устная защита: ответы на 3 вопроса преподавателя. — требуется внешнее действие.

## Доказательства запуска

- [01_v005_failure.txt](evidence/01_v005_failure.txt)
- [02_v005_actual_info.txt](evidence/02_v005_actual_info.txt)
- [03_v005_schema_history.txt](evidence/03_v005_schema_history.txt)
- [04_repair_after_withdrawal.txt](evidence/04_repair_after_withdrawal.txt)
- [05_v006.txt](evidence/05_v006.txt)
- [06_v007.txt](evidence/06_v007.txt)
- [07_actual_default_now.txt](evidence/07_actual_default_now.txt)
- [08_v008_and_repeatable.txt](evidence/08_v008_and_repeatable.txt)
- [09_concurrent_index.txt](evidence/09_concurrent_index.txt)
- [10_vacuumdb_full.txt](evidence/10_vacuumdb_full.txt)
- [11_reindexdb.txt](evidence/11_reindexdb.txt)
- [12_final_validate.txt](evidence/12_final_validate.txt)
- [13_schema_dump.log](evidence/13_schema_dump.log)
- [14_final_checks.txt](evidence/14_final_checks.txt)
- [15_final_data_backup.log](evidence/15_final_data_backup.log)
- [16_functional_constraints.txt](evidence/16_functional_constraints.txt)
- [17_final_environment.txt](evidence/17_final_environment.txt)
- [18_final_direct_app.txt](evidence/18_final_direct_app.txt)
- [19_final_pool_app.txt](evidence/19_final_pool_app.txt)


## Поздняя проверка хранения

Финальная копия полностью восстановлена после устранения нехватки места. Копии/WAL физически перенесены на D с SHA256-проверкой; исходные пути сохранены junction. Исторические 39 ошибок архивирования сохранены, новая проверка прошла без их прироста. [Манифест](../../BACKUPS_MANIFEST.md), [подробности](../../verification/storage_incident.md).


## Обновление финального снимка — 09.12.2026

После F01 обновлены schema-only SQL, каталог и снимок Flyway. Новая eshop_final_FIXED_20261209.dump полностью восстановлена в отдельную review_final_ruzieva_20261209; совпали данные всех 9 таблиц, ACL и смысловые определения схемы/ограничений. [Проверка](../../verification/review_fix/final_restore_verified.json), [пути/размеры/хэши/передача](../../BACKUPS_MANIFEST.md). Старые дампы и логи оставлены историческими. [Проверка десяти работ и 8 тематических блоков](../../verification/review_fix/ALL_LABS_REVIEW.md). Контакты F02 и окно/ответственный F03 остаются открытыми.
