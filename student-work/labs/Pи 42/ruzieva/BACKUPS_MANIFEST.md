# Манифест локальных резервных копий и окружения

Актуализация 09.12.2026. **Отчётный ZIP не является автономным стендом.** Старые копии сохранены, новая финальная копия выделена явно. Время/назначение копии важнее слова final в старом имени.

| Объект | Физический путь | Размер, байт | Проверка |
|---|---|---:|---|
|basebackup|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\basebackup|77811135|pg_verifybackup passed|
|eshop_100extra.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\eshop_100extra.dump|22178|full pg_restore read without DB connection|
|eshop_20261207.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\eshop_20261207.dump|21796|full pg_restore read without DB connection|
|eshop_20261207_2156.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\eshop_20261207_2156.dump|12653462|full pg_restore read without DB connection|
|eshop_data.sql|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\eshop_data.sql|3289|exists, size and SHA-256; historical SQL restore logs preserved|
|eshop_dir|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\eshop_dir|21540|full pg_restore read without DB connection|
|eshop_final.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\eshop_final.dump|12653462|full pg_restore read without DB connection|
|eshop_plain.sql|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\eshop_plain.sql|16052|exists, size and SHA-256; historical SQL restore logs preserved|
|eshop_schema.sql|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\eshop_schema.sql|13433|exists, size and SHA-256; historical SQL restore logs preserved|
|lab04_independent_full.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\lab04_independent_full.dump|22261|full pg_restore read without DB connection|
|orders_only.sql|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\orders_only.sql|4148|exists, size and SHA-256; historical SQL restore logs preserved|
|pre_baseline.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\pre_baseline.dump|12346530|full pg_restore read without DB connection|
|pre_lab08.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\pre_lab08.dump|10538117|full pg_restore read without DB connection|
|pre_v003.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\pre_v003.dump|12348601|full pg_restore read without DB connection|
|pre_v004.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\backups\pre_v004.dump|12374125|full pg_restore read without DB connection|
|eshop_final_FIXED_20261209.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\review_20261209\eshop_final_FIXED_20261209.dump|12653761|full read; final dump additionally fully restored|
|pre_target_V003_FIXED.dump|D:\dba-work\Ruzieva_DBA_20261207\storage\review_20261209\pre_target_V003_FIXED.dump|12352600|full read and TOC|

Точные SHA-256 файлов — [машинный манифест](verification/backup_files.json); для каталогов указан SHA-256 отсортированного JSON-манифеста (path/bytes/sha256), а [все файловые записи](verification/review_fix/backup_directory_files.json) сохранены отдельно. Это не подмена дампов: все пути существуют и прочитаны. [Полное чтение custom/directory](verification/review_fix/backups_full_read.txt), [pg_verifybackup](verification/review_fix/basebackup_verify.txt).

**Актуальная финальная копия:** D:\dba-work\Ruzieva_DBA_20261207\storage\review_20261209\eshop_final_FIXED_20261209.dump. Она содержит исправленные права price_history/sequence, данные после V008 и фактическое состояние sequence после rollback-теста. Полностью восстановлена без ошибок в review_final_ruzieva_20261209 на 55432 с сохранением основной eshop. Совпали данные всех 9 таблиц, ACL, типы/NULL/default/ограничения/ссылки. [Лог restore](verification/review_fix/final_restore_fixed.txt), [сверка](verification/review_fix/final_restore_verified.json). Сырые attnum после DROP/restore перенумеровались штатно; сравнение ограничений выполнено по именам колонок и определениям, [объяснение](verification/review_fix/restore_catalog_semantic_comparison.json).

**Копия будущей цели V003:** D:\dba-work\Ruzieva_DBA_20261207\storage\review_20261209\pre_target_V003_FIXED.dump, после BASELINE 1/V002, до V003. Не путать с ранней pre_v003.dump, которая фактически содержала только BASELINE 1. [Состояние и SHA-256](verification/review_fix/F03_verified.json).

**WAL:** D:\dba-work\Ruzieva_DBA_20261207\storage\wal_archive; 128 файлов, 2130706770 байт в отдельном снимке. [Пофайловые хэши и время](verification/review_fix/WAL_files_current.json). Архив пополняется. На 2026-12-09 20:46:34.866515+03 archived_count=127, failed_count=39, last_failed_time=2026-12-07T22:48:41.183713+03:00. Новый WAL за проверку архивирован без роста failed_count; статистика не сбрасывалась. [Проверка](verification/review_fix/F07_archiver_current.json). Ранний failed_count=0 №3 относится только к историческому этапу.

**Рабочий PGDATA:** D:\dba-work\Ruzieva_DBA_20261207\storage\review_20261209\pgdata. Старый work/pgdata на C теперь junction. Он перенесён только после clean shutdown и сравнения всех файлов; [квитанция](verification/review_fix/PGDATA_relocation.json). work/backups и work/wal_archive также junction на старые каталоги D. PGDATA не является зафиксированным backup работающего сервера; его не копировать в публичный ZIP и не удалять. Приватные пароли/globals/ключ остались в локальном work/private и PGDATA; полный globals содержит аутентификационные данные и не передаётся публично.

**Передача:** для демонстрации на другом компьютере передать отдельно именно eshop_final_FIXED_20261209.dump по согласованному закрытому каналу (локальный носитель/доступ к папке для конкретного получателя), рядом передать отчётный ZIP и манифест. Сверить SHA-256 до восстановления. Канал/получатель ещё не согласованы, фактической внешней передачи не было. Если преподавателю нужны ранние форматы №3 — выбрать соответствующие файлы этой таблицы и проверить их хэши. Не передавать весь PGDATA/WAL/basebackup/полный приватный globals автоматически.

[Точная инструкция восстановления на другой машине](RESTORE_ELSEWHERE.md), [история инцидента](verification/storage_incident.md). Старые дампы и результаты до F01 сохранены как исторические и не объявляются содержащими новые ACL.


Дополнительная проверка копии цели V003: [полное восстановление и сверка всех 8 таблиц](verification/review_fix/F03_backup_restore_verified.json). История BASELINE 1/V002, V003 не применена.


Обновление 10.12.2026: все перечисленные физические пути находятся внутри единой папки D. Содержимое резервных копий сохранилось по SHA-256; прежние пути записаны в path_before_final_D_move машинного манифеста. [Финальная проверка после переноса](verification/move_to_D/TRANSFER.md).
