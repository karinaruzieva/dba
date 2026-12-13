# Лабораторная работа №3 — Логические и физические копии, WAL

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_03/lab_03.md).

## Выполнено

Созданы реальные plain/custom, schema-only/data-only/orders-only и directory `-j 4` копии. `pg_restore --list` прочитал custom TOC. Plain содержит CREATE TABLE и COPY; это дамп, а не комментарии из шаблона. Созданы глобальные роли: полный приватный дамп содержит SCRAM-данные, опубликованная копия [globals.sql](globals.sql) получена отдельным pg_dumpall --no-role-passwords. Копии и их назначение перечислены в [манифесте](../../BACKUPS_MANIFEST.md).

repl_user имеет LOGIN/REPLICATION, проверена соответствующая SCRAM-запись HBA. pg_basebackup создал настоящий PGDATA с base/, pg_wal/ и backup_manifest; `pg_verifybackup` подтвердил целостность. Параметры wal_level=replica/archive_mode=on заданы при старте нового экземпляра, archive_command затем применён через reload. Переключён WAL, обнаружен архивный сегмент, сохранены pg_stat_archiver и failed_count. Неудачный pg_ctl start в Windows с restricted token обойдён прямым запуском postgres.exe в скрытом процессе; это не перезапуск существующей службы.

[Регламент и письменные ответы](backup_policy.md), [PowerShell-скрипт](backup_eshop.ps1). Сроки взяты из явной таблицы части 5, хотя начальная схема №3 показывает ежедневную физическую копию. Согласование различий — в [журнале](../../discrepancies.md).


## Чек-лист первичного задания

- [x] `eshop_plain.sql` — plain-дамп создан, файл открывается в VS Code.
- [x] `eshop_YYYYMMDD.dump` — custom-дамп создан; `pg_restore --list` выводит объекты.
- [x] `globals.sql` — содержит роли `analyst_ivanova` и `app_backend`.
- [x] `basebackup/` — папка создана, содержит подкаталог `base/` и файлы WAL.
- [x] `pg_stat_archiver.failed_count = 0` — **только ранний этап №3**, [снимок](evidence/09_wal.txt). После отдельного инцидента накопленные ошибки сохранены; актуальная датированная проверка приведена ниже, счётчик не обнулялся.
- [x] `backup_policy.md` — регламент заполнен.

## Доказательства запуска

- [01_backups.log](evidence/01_backups.log)
- [02_custom_list.txt](evidence/02_custom_list.txt)
- [03_globals.log](evidence/03_globals.log)
- [04_replication_role.log](evidence/04_replication_role.log)
- [05_hba.txt](evidence/05_hba.txt)
- [06_archive_config.log](evidence/06_archive_config.log)
- [07_basebackup.log](evidence/07_basebackup.log)
- [08_verifybackup.log](evidence/08_verifybackup.log)
- [09_wal.txt](evidence/09_wal.txt)
- [10_final_archiver.txt](evidence/10_final_archiver.txt)
- [11_final_wal.txt](evidence/11_final_wal.txt)
- [backup_script_run.txt](evidence/backup_script_run.txt)


## Поздняя проверка хранения

Финальная копия полностью восстановлена после устранения нехватки места. Копии/WAL физически перенесены на D с SHA256-проверкой; исходные пути сохранены junction. Исторические 39 ошибок архивирования сохранены, новая проверка прошла без их прироста. [Манифест](../../BACKUPS_MANIFEST.md), [подробности](../../verification/storage_incident.md).

### Актуальная проверка F07 — 09.12.2026

На 2026-12-09 20:46:34.866515+03: archived_count=127, **failed_count=39**; последнее неуспешное событие 2026-12-07T22:48:41.183713+03:00, последняя успешная архивация 2026-12-09T20:46:34.575264+03:00 (00000001000000000000007E). Новый сегмент 00000001000000000000007E (16777216 байт) появился в архиве D; failed_count за тест не вырос, счётчик не сбрасывался. [Новый WAL](../../verification/review_fix/F07_new_WAL.txt), [снимки до/после](../../verification/review_fix/F07_archiver_current.json). Ранний ноль №3 и поздние накопленные ошибки — разные датированные состояния.
