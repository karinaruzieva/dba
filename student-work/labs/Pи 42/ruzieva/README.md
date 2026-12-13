# Комплект лабораторных работ DBA — Рузиева Карина Андреевна

## Всё собрано на D — обновление 10.12.2026

**Единая рабочая папка: D:/dba-work/Ruzieva_DBA_20261207.**

- outputs/Ruzieva_DBA — актуальные отчёты и SQL; outputs/DBA_Ruzieva_PI4-2_FIXED.zip — архив для передачи.
- materials — исходный архив преподавателя, обзор проверки, запросы, установщики и сохранённые версии до переноса.
- work — служебные скрипты, отдельный workspace DBeaver и приватные данные.
- storage — действующий PGDATA, tablespace, все резервные копии и WAL.
- tools — собственные PostgreSQL18, Flyway, PgBouncer, DBeaver и кэш.
- transfer_log — проверочные квитанции переноса.

Старые C:/.../work и outputs — только junction-ссылки на D. Старые пути в датированных логах являются историческими. Для текущего запуска используйте:

~~~powershell
Set-Location 'D:\dba-work\Ruzieva_DBA_20261207\outputs\Ruzieva_DBA'
& .\Start-Lab.ps1
& .\Verify.ps1
~~~

[Проверка переноса и новых путей](verification/move_to_D/TRANSFER.md). Общая служба PostgreSQL на 5432 и общая установленная копия DBeaver не переносились; внутри папки находятся отдельные программы учебного стенда. Служебные исходные вложения Codex сохранены приложением, их полные копии помещены в materials/requests.

Для передачи файлов пользователю используйте отчётный ZIP; work/storage содержат приватные данные и не входят в него. F02/F03 организационные поля остаются в ранее зафиксированном состоянии.


**Группа:** ПИ 4-2. **Период исходного выполнения:** 07–08.12.2026; **исправления и повторная проверка:** 09.12.2026. **Фамилия для файлов:** ruzieva.

Практические SQL/CLI-эксперименты и обязательные GUI-действия десяти работ выполнены на отдельном PostgreSQL 18.7. GUI-пункты №1/2/7 завершены 08.12.2026: [доказательства](verification/GUI_COMPLETION.md). Локальный технический комплект подготовлен; внешние согласования, устная защита и LMS не выполнены. Рабочее окружение сохранено локально; work с PGDATA/приватными файлами удалять нельзя.

[Итоговый отчёт: девять разделов](eshop_project_report.md), [матрица 304 требований](requirements_matrix.md), [реестр 157 файлов](source_registry.md), [расхождения/вопросы](discrepancies.md), [ответы к защите](defense_answers.md), [тяжёлые копии](BACKUPS_MANIFEST.md).

## Состояние десяти работ

|№|Фактически выполнено|Основные файлы|Доказательства запуска|Что осталось|
|---|---|---|---|---|
|01|Chinook создана, plain dump → DROP → CREATE → restore, DDL/ERD|[основной отчёт](reports/lab_01/lab_01_ruzieva.md); chinook_backup.sql, chinook_ddl.sql, erd.md|[evidence](reports/lab_01/evidence/): 01_create/03_dump/04_drop/06_restore, before/after|Обязательных технических пунктов не осталось; GUI-цикл, Local Client и ERD подтверждены|
|02|Схема/данные, роли/ACL/RLS, default privileges, manager, матрица|[основной отчёт](reports/lab_02/lab_02_ruzieva.md); schema_data.sql, roles.sql, access_matrix.md, roles.mermaid|[evidence](reports/lab_02/evidence/): step_04–12, 13_role_results, 15_manager_allowed, 17_analyst_denied|Обязательных технических пунктов не осталось; ERD DBeaver сохранена|
|03|Все логические форматы, globals, basebackup/WAL, регламент/скрипт|[основной отчёт](reports/lab_03/lab_03_ruzieva.md); backup_policy.md, backup_eshop.ps1, реальные дампы|[evidence](reports/lab_03/evidence/): custom_list, basebackup, verifybackup, final_wal, backup_script_run|Технических обязательных запусков не осталось; расписание — регламент|
|04|Выборочный/полный restore, логическая симуляция, pending-only drill|[основной отчёт](reports/lab_04/lab_04_ruzieva.md); failover_runbook.md, данные/копии по манифесту|[evidence](reports/lab_04/evidence/): selected/full restore, safe/disaster, 17_restore_from_dump, 18_dump_recovery_verified|F02 открыт: обязательные контакты не предоставлены, исключение преподавателя отсутствует|
|05|Блокировки, cancel idle/active, статистика, vacuum/full и журнал|[основной отчёт](reports/lab_05/lab_05_ruzieva.md); db_health_report.md|[evidence](reports/lab_05/evidence/): blocker/waiter, who_blocks, vacuum, server_log_excerpt|Технических обязательных пунктов не осталось|
|06|Генератор, Q1–Q3, статистика/планы/индексы/оптимизация Q1|[основной отчёт](reports/lab_06/lab_06_ruzieva.md); lab06_report.md, generate.sql, queries.sql, optimization.sql|[evidence](reports/lab_06/evidence/): top_before/after, join_before/after, workmem64k, FK trigger|auto_explain/pgBadger пропущены как опциональные|
|07|Индексы, autovacuum, SCRAM-пулер, нагрузка/режимы|[основной отчёт](reports/lab_07/lab_07_ruzieva.md); pgbouncer_justification.md, index_comparison.md, pgbouncer.ini|[evidence](reports/lab_07/evidence/): реальные pgbench, watch activity/POOLS, SET/PREPARE, autovacuum1→2|DBeaver через 6432 проверен; обратный индекс опционален|
|08|pgAudit/AUDIT, TLS/отказ noSSL, pgcrypto/маскирование|[основной отчёт](reports/lab_08/lab_08_ruzieva.md); ib_checklist.md, конфиги|[evidence](reports/lab_08/evidence/): audit_excerpt, TLS positive/rejected, 20000 decryption matches|Организационные пункты честно не подтверждены; учебный ключ не Vault|
|09|BASELINE1, V002/V003/R/V004, checksum/ошибка в отдельной БД|[основной отчёт](reports/lab_09/lab_09_ruzieva.md); flyway.toml, migration_plan_V003.md, plan_V004, deploy_runbook|[evidence](reports/lab_09/evidence/): Flyway migrate/info/validate, checksum mismatch/restored, ALTERX error/fixed|F03 открыт: будущие окно/ответственный отсутствуют; трактовка BASELINE/V005 требует согласования|
|10|V005 ошибка/отзыв, V006–008, concurrent index, vacuum/reindex|[основной отчёт](reports/lab_10/lab_10_ruzieva.md); final_flyway_status.txt, eshop_final_schema.sql, итоговый отчёт|[evidence](reports/lab_10/evidence/): 23502, Pending, applied V6–8, indisvalid, финальный validate|Устная защита, фиксация LMS; публикация не поручена|

## Рабочее окружение

- PostgreSQL18.7: бинарные программы `D:\dba-work\Ruzieva_DBA_20261207\tools\PostgreSQL18\bin`, физический PGDATA — D:\dba-work\Ruzieva_DBA_20261207\storage\review_20261209\pgdata, host127.0.0.1, **port55432**.
- Базы: chinook и основная eshop после V008; сохранены отдельные учебные restore/error/drill базы, а также review_v003_ruzieva_20261209 (до V003) и review_final_ruzieva_20261209 (restore исправленной копии). Существующий пользовательский сервер **5432 не менялся**.
- PgBouncer1.26.1: бинарник `D:\dba-work\Ruzieva_DBA_20261207\tools\PgBouncer\pgbouncer.exe`, собственная конфигурация `work/pgbouncer/pgbouncer.ini`, **port6432**, итоговый transaction, TLS к 55432.
- FlywayOSS10.22.0: `D:\dba-work\Ruzieva_DBA_20261207\tools\Flyway\flyway-10.22.0`. Он предупреждает о непроверенной им PG18 (официально до 17); фактические обязательные операции 18.7 выполнены. TOML locations проверен и расположен в [flyway].
- DBeaver 26.2.5: GUI-цикл и SQL-проверки выполнены в существующем рабочем окне. Добавлены только собственные подключения PostgreSQL@localhost (4) на 55432 и (5) на 6432; прежние подключения (без этих новых номеров) не изменялись. Вход — локальный PgPass; секреты не публикуются. Отдельный work/dbeaver_workspace сохранён как ранее подготовленный резервный workspace, доказательства получены в рабочем окне.
- Настоящие пароли/хэши/закрытый TLS-ключ находятся вне outputs/Ruzieva_DBA. Не копируйте work/ в публичный Git. Открытый secret_key_2024 — только опубликованный учебный пример для синтетических телефонов, не настоящий секрет.

## Повторная проверка

Из этой папки в PowerShell:

```powershell
& .\Start-Lab.ps1
& .\Verify.ps1
```

Verify выполняет read-only SQL, Flyway validate/info, прямое/пулерное подключение приложения и ожидаемый отказ sslmode=disable. [Результат фактического повторного запуска](verification/final_recheck.txt). Ошибку HBA в отрицательном тесте не путать с провалом проверки; она ожидается.

Для отдельных команд без вывода секретов:

```powershell
. .\Local-Environment.ps1
psql -X -w -d eshop -c 'SELECT version();'
flyway '-configFiles=flyway.toml' validate
flyway '-configFiles=flyway.toml' info
```

Настоящие пароли не вводятся в публичный TOML и не печатаются. Эти помощники привязаны к сохранённому окружению этой рабочей папки; перенос на другой компьютер требует установить совместимые бинарники, восстановить приватные роли/данные и настроить пути. Одни V002–V008 не создают исходную схему: BASELINE1 её не создаёт.

## Приёмка и внешние статусы

У преподавателя нужно подтвердить реальный BASELINE1 и отзыв ошибочнойV005 вместо общего «V001–V008 Success», а также COUNT9833 приложения при сохранении RLS вместо 200000. Полный список со ссылками — [discrepancies.md](discrepancies.md). Точные контакты runbook не предоставлены, это разрешено указать пользователем; для реального применения нужны ответственные.

URL личного публичного репозитория и согласованная ветка группы не предоставлены. Публикация/push/MR/отправка в LMS не поручены и не выполнялись. Для личного репозитория структура root/reports/migrations соответствует exam.md; если позже выбран MR в курс, переносить студенческие файлы только под `student-work/labs/Pи 42/` и уточнить main/master. Source/ — неизменённая копия исходного архива для проверяемых относительных ссылок, а не исправленная версия курса.

Устная защита — личное внешнее действие студента. Во время неё использование ИИ запрещено docs/exam.md. Оценка и факт сдачи не заявлены.


## Финальная проверка хранения и восстановления

После дополнительного инцидента места на C копии и WAL перенесены на D. 09.12.2026 рабочий PGDATA также перенесён на D с побайтовой проверкой; work/pgdata на C теперь junction. Полный контрольный restore финальной копии завершился успешно. История ошибок архивирования не скрыта; новый WAL после исправления доступа архивируется без роста failed_count. [Манифест](BACKUPS_MANIFEST.md), [проверка комплекта](verification/package_checks.json), [инцидент и повторное восстановление](verification/storage_incident.md), [повторная проверка подключений/Flyway](verification/after_storage_recheck.txt).

[Сводная финальная проверка](verification/FINAL_CHECKS.md). Скрипты Relocate-Storage.ps1 и Enable-StorageAccess.ps1 уже выполнены пользователем для устранения инцидента; повторять их не требуется.

[Контрольные суммы файлов](FILE_SHA256.json). Публичный ZIP содержит отчёты/артефакты и неизменённые исходники; PGDATA, приватные файлы и тяжёлые копии остаются локально по манифесту. Чтение TLS-ключа разрешено локальному пользователю Honor для следующего запуска; сам ключ в комплект не входит.

Обновление 08.12.2026: [полный GUI-журнал](verification/GUI_COMPLETION.md), [машинный статус GUI](verification/gui_completion.json), [ERD Chinook](reports/lab_01/erd_dbeaver.png), [исходная eshop](reports/lab_02/erd_dbeaver_initial.png), [финальная eshop](reports/lab_10/erd_dbeaver_final.png). [GUI_STEPS.md](GUI_STEPS.md) теперь описывает выполненные действия и повторную проверку.

## Исправленный комплект — 09.12.2026

Новый архив: **DBA_Ruzieva_PI4-2_FIXED.zip**; исходный ZIP сохранён. [Таблица исправлений](verification/review_fix/CORRECTIONS.md), [проверка десяти работ](verification/review_fix/ALL_LABS_REVIEW.md), [актуальная проверка стенда](verification/review_fix/final_live_catalog.txt).

**Обязательные незаполненные поля:** F02 — реальные контакты runbook; F03 — согласованные будущие окно и ответственный. Пользователь попросил не использовать отсутствующие данные; исключение преподавателя не предоставлено. Полное соответствие ТЗ не заявлено. Остальные доступные исправления выполнены и проверены.

Физический PGDATA теперь **D:/dba-work/Ruzieva_DBA_20261207/storage/review_20261209/pgdata**, старый work/pgdata — junction. В текущей исходной папке запуск: Start-Lab.ps1, затем Verify.ps1, как указано выше. Не переносить только ZIP и не ожидать работающий сервер: это отчётный комплект, а не автономный стенд. [Восстановление на другом компьютере и передача копии](RESTORE_ELSEWHERE.md), [точные пути/размеры/хэши копий](BACKUPS_MANIFEST.md).

Прежние Relocate-Storage.ps1 и Enable-StorageAccess.ps1 — сохранённые утилиты устранённого инцидента; повторять их для нового переноса PGDATA не нужно. Никакой публикации, отправки преподавателю или LMS не выполнено.

## Документальная проверка F02/F03/F08/F09 — 11.12.2026

Техническая часть плана и runbook подготовлена; согласованные окно деплоя и ответственный не предоставлены. F02: контактный блок не заполнен; действительные сведения и исключение преподавателя не предоставлены. F03 остаётся организационно открытым. Ошибочная галочка №9 снята (F08 исправлено).

Пути проверены на существование и сопоставлены с Local-Environment.ps1/Start-Lab.ps1, без нового запуска сервера или миграций:

- PostgreSQL bin: D:\dba-work\Ruzieva_DBA_20261207\tools\PostgreSQL18\bin
- PgBouncer: D:\dba-work\Ruzieva_DBA_20261207\tools\PgBouncer\pgbouncer.exe
- Flyway: D:\dba-work\Ruzieva_DBA_20261207\tools\Flyway\flyway-10.22.0
- Physical PGDATA: D:\dba-work\Ruzieva_DBA_20261207\storage\review_20261209\pgdata

Старые C-пути work/outputs и work/pgdata — совместимые junction-ссылки; физическое размещение указано отдельно. Датированные логи не переписывались. [Проверка правок](verification/document_final/REVIEW.md).
