# Migration Plan: V003 — Промокоды

**Студент:** Рузиева Карина Андреевна, **группа:** ПИ 4-2.  
Исходный локальный опыт: 07.12.2026; техническое уточнение и проверка цели: **09.12.2026, Europe/Moscow (UTC+03:00)**.

## Среда, статус и организационные поля

| Поле | Фактическое значение |
|---|---|
| Host / PostgreSQL port | 127.0.0.1 / 55432 |
| Целевая БД / схема | review_v003_ruzieva_20261209 / public |
| Роль запуска в учебной среде | postgres; пароль из локального защищённого источника |
| Состояние цели | Success BASELINE 1/V002; V003 Pending, promo_codes и promo_code_id отсутствуют |
| Будущие дата и окно | **не предоставлены; запуск не запланирован**, пояс для согласования Europe/Moscow |
| Ответственный за запуск и остановку | **не предоставлен**, автор автоматически ответственным не назначается |
| Согласование / DBA-review | не предоставлено |
| Итог F03 | техническая часть проверена; организационные поля **открыты** |

Пользователь попросил не использовать отсутствующие сведения. Это не исключение преподавателя из ТЗ. Будущий migrate ниже **не запускался**. В основной eshop V003 уже Success и версия 008: план не предназначен повторному применению поверх неё.

Цель создана из реальной pre_v003.dump. Историческая копия содержит только BASELINE 1; V002 отдельно применена только к новой целевой БД. [Подготовка V002](verification/review_fix/F03_setup_V002.txt), [состояние и копия цели](verification/review_fix/F03_verified.json), [итоговый info](verification/review_fix/F03_info_after_logging_restart.txt), [SQL предусловий](verification/review_fix/F03_preconditions_actual.txt).

## Состав выпуска и цель изменения

[V003](reports/lab_09/release_V003/V003__create_promo_codes.sql) создаёт promo_codes и nullable orders.promo_code_id с FK. Добавляет WELCOME10/SALE20, CHECK discount_pct от 1 до 99. Расчёт скидки и приложение не входят в объём. Учебные valid_until 2025-12-31 / 2024-10-01 сохранены: на 09.12.2026 оба кода истекли, is_active=true не делает их действующими.

[Замороженный выпуск](reports/lab_09/release_V003/) содержит только побайтные V002/V003. [Конфигурация](reports/lab_09/flyway_V003_plan.toml) задаёт locations этого выпуска и target=003. Полный текущий migrations/ содержит V004–V008 и R__ с customers.full_name, появляющимся в V008. Его использование для цели после V002 вызвало бы несовместимый repeatable либо лишние миграции. Текущий R__ в этот выпуск не включён, на целевой БД его истории нет. Успешные V-файлы не редактировались.

## Предусловия и резервная копия

Проверить [SQL-ограничитель](reports/lab_09/preconditions_V003.sql), наличие orders, успешные BASELINE 1/V002, отсутствие Failed/V003 и объектов V003, права DDL, проверенный backup и отсутствие изменений после его создания. На проверенном этапе orders=200000; это учебный объём, не SLA.

Новая копия цели после V002: **D:\dba-work\Ruzieva_DBA_20261207\storage\review_20261209\pre_target_V003_FIXED.dump**, **12352600 байт**, SHA-256 **5c6f50a49021240718fa322bfcc9be00136a4f230c68346fc1d78bf5c5a1bd1b**. [TOC](verification/review_fix/F03_target_backup_toc.txt) и [весь архив](verification/review_fix/F03_target_backup_read.txt) прочитаны pg_restore без подключения к БД. Не путать её с ранней pre_v003.dump до V002. Если цель менялась после этого снимка, перед выпуском нужна свежая копия и проверка её восстановления.

## Риски и проверенные лимиты

ALTER TABLE orders требует блокировку. Выбраны lock_timeout=5s и statement_timeout=60s на **каждом JDBC-соединении Flyway** через percent-encoded свойство options URL. initSql проверяет current_setting и завершает подключение ошибкой при несовпадении; пишет фактические значения в серверный журнал.

В установленном Flyway OSS 10.22.0 schemas/defaultSchema/connectRetries/initSql находятся в environments.default; locations/target/cleanDisabled — в flyway. Ранний несовместимый TOML отклонён, [лог сохранён](verification/review_fix/F03_setup_V002_config_error.txt). Проверены реальные 5s/1min: [серверный журнал](verification/review_fix/F03_JDBC_actual_limits.txt). Отдельные краткие отрицательные конфиги дали statement timeout 57014 при 300ms/pg_sleep(0.6) и lock timeout 55P03 при 100ms/контролируемой блокировке только целевой БД: [statement](verification/review_fix/F03_negative_statement_timeout.txt), [lock](verification/review_fix/F03_negative_lock_timeout.txt), [ROLLBACK блокировщика](verification/review_fix/F03_blocker.txt). Постоянные параметры основной БД этими тестами не менялись.

Основания механизма: [PGJDBC options](https://jdbc.postgresql.org/documentation/use/), [Flyway initSql](https://documentation.red-gate.com/fd/environment-init-sql-setting-277578927.html). Проверка выполнена именно установленной версией 10.22, а не только по новой документации. Flyway предупреждает, что PG18 новее протестированной им PG17; фактические validate/info и V002 прошли.

statement_timeout ограничивает отдельный SQL-оператор, не общую длительность выпуска. При превышении/ошибке остановить попытку, проверить rollback и снять оставленную тестовую блокировку; бесконечные повторы исключены. Nullable FK сохраняет старые заказы без промокода; INSERT VALUES без списка полей и SELECT * требуют проверки клиентов. Smoke отсутствующего приложения не заявлен.

## Точные команды

Рабочий каталог — исходный outputs/Ruzieva_DBA. Согласованные окно и ответственный остаются обязательными до будущего migrate. Local-Environment загружает пароль локально без вывода; не переносить его в TOML.

~~~powershell
. .\Local-Environment.ps1
$Fw='D:\dba-work\Ruzieva_DBA_20261207\tools\Flyway\flyway-10.22.0\flyway.cmd'
$Config=(Join-Path $PWD 'reports\lab_09\flyway_V003_plan.toml')
psql.exe -X -w -v ON_ERROR_STOP=1 -d review_v003_ruzieva_20261209 -f .\reports\lab_09\preconditions_V003.sql
if($LASTEXITCODE -ne 0){throw 'Wrong target or preconditions'}
& $Fw "-configFiles=$Config" info
if($LASTEXITCODE -ne 0){throw 'Flyway info failed'}
& $Fw "-configFiles=$Config" '-ignoreMigrationPatterns=*:pending' validate
if($LASTEXITCODE -ne 0){throw 'Flyway validate failed'}
~~~

Следующий блок — **только будущий запуск после согласования**, сейчас не выполнен:

~~~powershell
& $Fw "-configFiles=$Config" '-target=003' migrate
if($LASTEXITCODE -ne 0){throw 'Stop release and inspect transactional rollback'}
& $Fw "-configFiles=$Config" validate
if($LASTEXITCODE -ne 0){throw 'Post-deployment validate failed'}
& $Fw "-configFiles=$Config" info
if($LASTEXITCODE -ne 0){throw 'Post-deployment info failed'}
Remove-Item Env:PGPASSWORD,Env:FLYWAY_PASSWORD -ErrorAction SilentlyContinue
~~~

Перед V003 обычный standalone validate в этой версии отклоняет Pending: [наблюдавшийся отказ](verification/review_fix/F03_validate_pending_expected.txt). Поэтому до migrate явно допускается только категория pending; checksum/failed/missing проверки не отключены. После успешного V003 Pending в замороженном выпуске отсутствует — нужен обычный validate.

## SQL-критерии успеха будущего выпуска

~~~sql
SELECT code,discount_pct,valid_until,is_active FROM public.promo_codes ORDER BY code;
-- SALE20 / 20 / 2024-10-01 / true; WELCOME10 / 10 / 2025-12-31 / true
SELECT column_name,data_type,is_nullable FROM information_schema.columns
WHERE table_schema='public' AND table_name='orders' AND column_name='promo_code_id';
-- integer / YES
SELECT conname,pg_get_constraintdef(oid) FROM pg_constraint
WHERE conrelid='public.orders'::regclass AND contype='f';
-- FK orders.promo_code_id -> promo_codes(id)
SELECT version,script,success FROM public.flyway_schema_history ORDER BY installed_rank;
-- BASELINE 1, V002 Success, V003 Success; no Failed
SELECT count(*) FROM orders; -- исходные 200000 сохранены
~~~

CHECK discount_pct проверяется в отдельной транзакции с откатом, ожидаемая ошибка при 0/100 не является дефектом выпуска. Реальный исходный опыт V003 и SQL сохранён: [migrate](reports/lab_09/evidence/10_locations_corrected_migrate.txt), [SQL](reports/lab_09/evidence/11_sql_verification.txt). Он не подменяет будущую приёмку выбранной среды.

## Сбой, восстановление и остановка

При ошибке не продолжать командный блок. Проверить состояние схемы/истории и завершение транзакции. В PostgreSQL транзакционная ошибка может оставить Pending без Failed; repair по этому поводу автоматически не нужен. repair не делает undo. Успешную миграцию исправляют новой согласованной миграцией.

Если выбран полный возврат, создать **новую пустую** БД на 55432, например review_v003_rollback_ruzieva_20261209 (убедиться, что имя свободно), затем выполнить pg_restore -w --exit-on-error --no-tablespaces -d <новая_БД> <проверенная_копия_цели>. Сверить данные, ACL/RLS, историю BASELINE 1/V002; оценить изменения после backup. Переключение клиентов требует решения ответственного. Основную eshop и успешную V003 не удалять. DROP+repair не использовать как автоматический откат.

## Чек-лист

- [x] Конкретные host/port/БД/схема проверены; V003 на цели Pending.
- [x] Совместимый выпуск, лимиты JDBC и их отрицательные тесты проверены.
- [x] Копия цели после V002 создана и прочитана.
- [x] Риски, команды и SQL-критерии описаны.
- [ ] Согласованы будущие дата/окно и ответственный за запуск/остановку.
- [ ] Получено DBA-review; выполнена проверка реального приложения при его наличии.
- [ ] Будущий migrate V003 и приёмка именно этой цели.

[Runbook с теми же техническими параметрами](reports/lab_09/deploy_runbook.md).


Контроль новой копии цели 09.12.2026: она полностью восстановлена в отдельную review_v003_backupcheck_ruzieva_20261209 на том же изолированном 55432, все 8 таблиц совпали по количествам и двум суммам хэшей; история BASELINE 1/V002, V003 отсутствует. [Результат сверки](verification/review_fix/F03_backup_restore_verified.json). Это проверка восстановления, не будущий migrate V003.

## Статус обязательного заполнения

Техническая часть плана и runbook подготовлена; согласованные окно деплоя и ответственный не предоставлены. F03 открыт; исправление F08 не заменяет отсутствующее согласование.
