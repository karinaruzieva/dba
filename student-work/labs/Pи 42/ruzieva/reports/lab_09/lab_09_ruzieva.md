# Лабораторная работа №9 — Flyway, baseline, Migration Plan и runbook

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_09/lab_09.md).

## Выполнено

Применён настоящий TOML с [environments.default]/[flyway], cleanDisabled=true, validateOnMigrate=true, outOfOrder=false. Пароль передаётся только FLYWAY_PASSWORD. На установленном Flyway 10.22 locations в environments.default не обнаруживал файлы: это выявлено info/SQL, параметр перенесён в [flyway] и повторно проверен. Сохранены как диагностические первоначальные логи без применения, так и успешное фактическое применение. Сам Flyway предупреждает, что PG18 новее официально проверенной им PG17; все требуемые операции на 18.7 реально прошли, предупреждение не скрыто.

Перед baseline создан custom-дамп. Исходная eshop уже содержала схему, BASELINE 1 зарегистрирован явно; фиктивной V001 нет. V002/V003 и R__ взяты из первичного задания. Категории назначены всем товарам по цене, nullable category_id не подменён шаблонным NOT NULL. Промокоды имеют discount_pct, valid_until/is_active и ровно две учебные строки; даты сохранены и истекли к дате проверки.

После изменения байтов V002 validate получил checksum mismatch; файл восстановлен побайтно и validate прошёл. repair для скрытия checksum не использован.

## Документы и самостоятельная часть

[Migration Plan V003](../../migration_plan_V003.md) расположен рядом с flyway.toml; [runbook](deploy_runbook.md) согласует транзакционный rollback, forward fix и восстановление, не выдавая repair за undo.

V004 добавляет INTEGER DEFAULT 0 с разрешённым NULL; [отдельный план](migration_plan_V004.md). В eshop_v004_error реально получена синтаксическая ошибка ещё не применённой V004 (ALTERX), проверены история и отсутствие столбца. Обычная транзакция откатила изменения и историю, info показывал Pending; failed-записи не было, repair не требовался. После восстановления правильного SQL V004 успешно применена на тестовой и основной БД.

Имя V004_add_customer.sql ошибочно: стандартный разделитель версии и описания — двойное подчёркивание. Неверное имя может игнорироваться или вызвать проверочную ошибку в зависимости от validateMigrationNaming; наличие файла не доказывает его обнаружение.

Действующие миграции хранятся только в ../../migrations; snapshot №9 и экспериментальные ошибочные файлы находятся вне Flyway locations. После №10 действующий R__ обновлён на full_name.


## Чек-лист первичного задания

- [x] `flyway.toml` создан с `cleanDisabled = true`.
- [x] `flyway baseline` выполнен; `flyway_schema_history` содержит запись.
- [x] V002 и V003 применены; `flyway info` показывает Success для обоих.
- [x] `R__orders_summary_view` создан; view `orders_summary` существует.
- [x] `flyway validate` выявляет изменённый файл (checksum mismatch).
- [ ] `migration_plan_V003.md` и runbook заполнены. Техническая часть плана и runbook подготовлена; согласованные окно деплоя и ответственный не предоставлены.

## Доказательства запуска

- [01_prebaseline_dump.log](evidence/01_prebaseline_dump.log)
- [02_preconditions.txt](evidence/02_preconditions.txt)
- [03_baseline.txt](evidence/03_baseline.txt)
- [04_locations_corrected_pending.txt](evidence/04_locations_corrected_pending.txt)
- [04_v2_pending.txt](evidence/04_v2_pending.txt)
- [05_v2_migrate.txt](evidence/05_v2_migrate.txt)
- [06_pre_v003_backup.log](evidence/06_pre_v003_backup.log)
- [07_v3_pending.txt](evidence/07_v3_pending.txt)
- [08_validate_before.txt](evidence/08_validate_before.txt)
- [09_v3_migrate.txt](evidence/09_v3_migrate.txt)
- [10_locations_corrected_migrate.txt](evidence/10_locations_corrected_migrate.txt)
- [10_repeatable_migrate.txt](evidence/10_repeatable_migrate.txt)
- [11_sql_verification.txt](evidence/11_sql_verification.txt)
- [12_checksum_mismatch.txt](evidence/12_checksum_mismatch.txt)
- [13_checksum_restored.txt](evidence/13_checksum_restored.txt)
- [14_v2_bytes.txt](evidence/14_v2_bytes.txt)
- [15_v004_backup.log](evidence/15_v004_backup.log)
- [16_error_db.log](evidence/16_error_db.log)
- [17_v004_error.txt](evidence/17_v004_error.txt)
- [18_v004_error_info.txt](evidence/18_v004_error_info.txt)
- [19_error_history_schema.txt](evidence/19_error_history_schema.txt)
- [21_v004_fixed.txt](evidence/21_v004_fixed.txt)
- [22_v004_fixed_validate.txt](evidence/22_v004_fixed_validate.txt)
- [23_v004_main.txt](evidence/23_v004_main.txt)
- [24_v004_main_check.txt](evidence/24_v004_main_check.txt)


## Уточнение F03 — 09.12.2026

[План рядом с корневым flyway.toml](../../migration_plan_V003.md) привязан к review_v003_ruzieva_20261209/public, 127.0.0.1:55432 после BASELINE 1/V002. Совместимый выпуск V002/V003 с target=003 и реальные JDBC-лимиты 5s/60s проверены; отрицательные тесты дали 57014/55P03. [Состояние и копия цели](../../verification/review_fix/F03_verified.json). V003 на новой цели не применялась, основная eshop остаётся V008. Окно и ответственный не предоставлены по ответу пользователя: эти обязательные организационные поля F03 остаются открытыми.
