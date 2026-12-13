# Лабораторная работа №1 — PostgreSQL, Chinook и первый цикл восстановления

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07–08.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_01/lab_01.md).

## Результат

Использован PostgreSQL 18.7 x64, отдельный сервер `127.0.0.1:55432`. Порт 5432 занят существующим сервером с работами, которые не перезаписывались. Это адаптация порта и пути к фактической среде; установка второй копии бинарных программ не требовалась.

Запущен именно приложенный `chiknook.sql`. После создания выполнены plain `pg_dump`, проверка существования непустой копии, DROP только учебной Chinook на 55432, CREATE пустой Chinook, восстановление через `psql` и сверка количества строк. Каталог и ограничения после восстановления использованы для ERD. [Настоящий SQL-бэкап](chinook_backup.sql), [DDL pg_dump](chinook_ddl.sql), [ERD](erd.md), [точный каталог](catalog.json).

По состоянию таблиц до/после см. `02_before.txt` и `07_after.txt`. Plain SQL исполняет psql; pg_restore для него не использовался. Перед DROP проверены отдельный PGDATA, порт и непустой дамп.

## Самостоятельная часть и сравнение ERD

ERD построена по фактическим PK/FK и nullable. `playlist_track` имеет составной PK, `invoice_line` — собственный PK; включены playlist/playlist_track. Nullable FK обозначен необязательным родителем; наличие родительской строки не требует хотя бы одной дочерней. По этому критерию заготовка `student-work/templates/lab_01_erd.mermaid` отвергнута. Типы SQL, NOT NULL и UNIQUE записаны в catalog.json и комментариях Mermaid. Встроенный в задание упрощённый рисунок не использовался как схема.

Mermaid проверена синтаксически; её таблицы, ключи и связи сопоставлены с экспортированной [ERD DBeaver](erd_dbeaver.png). Рассказ о личном опыте студента не придуман.

## GUI-проверка завершена 08.12.2026

Полный цикл DBeaver выполнен: PgPass-подключение, SELECT version(), Local Client PostgreSQL 18, Plain Backup, проверка копии, DROP и CREATE только chinook, Execute script через psql, сверка всех 11 таблиц и экспорт ERD. [Подробный журнал и доказательства](../../verification/GUI_COMPLETION.md). Прежние ошибки автоматизации не используются как текущий статус.

## Чек-лист первичного задания

- [x] PostgreSQL установлен, экземпляр запущен.
- [x] DBeaver установлен, соединение с локальным сервером работает. — GUI подтверждён; см. журнал завершения.
- [x] База `chinook` создана скриптом, таблицы и данные на месте.
- [x] Создан файл резервной копии (`.sql`).
- [x] База `chinook` удалена. — GUI подтверждён; см. журнал завершения.
- [x] База `chinook` восстановлена из копии; данные совпадают с исходными. — GUI подтверждён; см. журнал завершения.
- [x] ERD схемы `chinook` построена (Mermaid или DBeaver). — Mermaid по каталогу; синтаксис проверен. Дополнительно экспортирована и сопоставлена полная ERD DBeaver.

## Доказательства запуска

- [01_create.log](evidence/01_create.log)
- [02_before.txt](evidence/02_before.txt)
- [03_dump.log](evidence/03_dump.log)
- [04_drop.log](evidence/04_drop.log)
- [05_empty.log](evidence/05_empty.log)
- [06_restore.log](evidence/06_restore.log)
- [07_after.txt](evidence/07_after.txt)
- [08_ddl.log](evidence/08_ddl.log)


## Дополнительная сверка всего содержимого

Настоящий plain-дамп восстановлен в отдельную chinook_dump_verify. Для всех 11 таблиц сопоставлены количества и MD5 упорядоченного JSON всего содержимого, совпали все 11. Это дополняет исходную сверку количеств; 08.12.2026 дополнительно выполнен полный GUI-цикл, с отдельным GUI-дампом и повторной сверкой всех 11 таблиц. [Отпечатки](evidence/10_all_tables_fingerprints.json), [лог restore](evidence/09_full_content_check.txt).

## Дополнительные GUI-артефакты

[GUI-дамп](chinook_gui_backup.sql), [полный журнал pg_dump](evidence/gui_04_dump_log.txt), [полный журнал psql](evidence/gui_12_restore_log.txt), [после восстановления](evidence/gui_13_restored_fingerprints.json), [GUI количества и MD5](evidence/gui_14_live_counts_and_hashes.png), [SELECT version()](evidence/gui_15_SELECT_version.png), [ERD PNG](erd_dbeaver.png).
