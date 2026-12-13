# Итоговая проверка исправленного комплекта — 09.12.2026

Рузиева Карина Андреевна, ПИ 4-2. Исходное выполнение 07.12, GUI-дополнение 08.12 сохранены отдельно от новых проверок.

**Все доступные технические исправления выполнены. Полное соответствие ТЗ не заявлено:** обязательные контакты F02 и будущие окно/ответственный F03 не предоставлены. Пользователь попросил не использовать отсутствующие сведения; они не выдуманы.

| Проверка | Реальный результат | Доказательство |
|---|---|---|
| Все 10 лабораторных / 8 тем экзамена / 9 разделов №10 | Основные отчёты и специальные файлы на месте; содержание и открытые поля сопоставлены с заданиями | [Подробная проверка](review_fix/ALL_LABS_REVIEW.md) |
| Исходники и матрица | 157 файлов равны преподавательскому ZIP; 304 exact_requirement равны исходным диапазонам; 21 статус исправлен адресно | [Исходники/статика](review_fix/static_review.json), [304 строки](review_fix/matrix_row_audit.json), [изменения](review_fix/matrix_changes.json) |
| Manager | Реальные S/I/U и sequence USAGE на всех 6 таблицах, 6 запретов DELETE 42501, откат тестовых строк, RLS/SUPERUSER/BYPASSRLS сохранены | [F01](review_fix/F01_verification.json), [последовательности](review_fix/final_manager_sequences.txt) |
| Данные/схема | eshop 20000/1000/200000/600000, содержимое шести ранних таблиц неизменно; каталог колонок/ограничений равен предыдущему финальному, индексы valid/ready, view использует full_name | [Данные](review_fix/final_data_unchanged.json), [каталог](review_fix/final_live_catalog.txt), [сравнение](review_fix/catalog_comparison.json) |
| Chinook / GUI | 11 текущих количеств/MD5 равны GUI-снимку; все 20 исходных PNG сохранены побайтно и читаются | [11 таблиц](review_fix/final_chinook_verified.json), [GUI-журнал](GUI_COMPLETION.md) |
| Flyway | Основная eshop:008, validate/info успешны; 7 активных SQL и отозванная V005 побайтно сохранены, V001 не выдумана | [Validate](review_fix/final_flyway_validate.txt), [info](review_fix/final_flyway_info.txt), [статика](review_fix/static_review.json) |
| Прямое/пулерное подключение | app_backend видит 9833 с RLS, backend TLSv1.3; noSSL отклонён HBA; пул transaction 200/10+5 | [Прямое](review_fix/final_direct_TLS_RLS.txt), [пул](review_fix/final_pool_TLS_RLS.txt), [noSSL](review_fix/final_noSSL_expected.txt), [конфигурация пула](review_fix/final_pool_config.txt) |
| Штатные сценарии | Start-Lab.ps1 и Verify.ps1 реально завершились успешно | [Start](review_fix/Start_Lab_actual.txt), [Verify](review_fix/Verify_actual.txt) |
| V003-план | Конкретная изолированная БД после V002, V003 Pending; реальные JDBC 5s/60s и ожидаемые 57014/55P03; новый backup цели полностью восстановлен в отдельную БД | [Цель](review_fix/F03_verified.json), [лимиты](review_fix/F03_JDBC_actual_limits.txt), [restore цели](review_fix/F03_backup_restore_verified.json) |
| Slow log / расчёты №7 | Отдельный снимок 09.12: 25 записей SQL ≥500 ms, eshop=10; исторические 7 индексов и idle=0; размеры 15,91 / B-tree 15,95 / autovacuum 0/1→1000/1→0/2 | [Slow-count и полнота](review_fix/F04_slow_count.json), [расчёты и наблюдения того же прогона](review_fix/F05_calculations.json) |
| Новая финальная копия | Custom-дамп с F01 ACL полностью прочитан и восстановлен в review_final_ruzieva_20261209, все 9 таблиц/ACL/смысловая схема совпали | [Полный restore](review_fix/final_restore_fixed.txt), [сверка](review_fix/final_restore_verified.json) |
| Все копии | Все 17 объектов доступны, custom/directory полностью прочитаны, basebackup прошёл pg_verifybackup; пути/размеры/SHA обновлены | [Манифест](../BACKUPS_MANIFEST.md), [машинные записи](backup_files.json), [чтение](review_fix/backups_full_read.txt), [basebackup](review_fix/basebackup_verify.txt) |
| PGDATA / WAL / настройки | PGDATA перенесён на D только после clean stop и побайтовой сверки; старый путь junction; max_wal_size возвращён на 1GB. Новый WAL архивирован без роста накопленного failed_count=39, без сброса | [Квитанция](review_fix/PGDATA_relocation.json), [настройка](review_fix/storage_restore_setting.txt), [WAL](review_fix/F07_archiver_current.json), [история и устранённый пробел лога](storage_incident.md) |
| Кодировки/форматы/скрипты/ссылки | UTF-8/JSON/TOML/Python разобраны; 6 PowerShell без синтаксических ошибок; Markdown разобран marked; сломанных авторских локальных ссылок/незакрытых ограждений нет | [Статика](review_fix/static_review.json), [PowerShell](review_fix/powershell_syntax.txt), [Markdown](review_fix/markdown_parse.json) |
| Mermaid / отображение | 3 графа побайтно равны ранее проверенным Mermaid 11.12.2; в roles изменён только безопасный текст в кавычках, синтаксис вручную проверен. Нового парсерного/SVG-прогона не заявлено; реальные DBeaver PNG сохранены | [Точная граница проверки](review_fix/mermaid_review.json), [исторический parser](mermaid_syntax.json) |
| Настоящие секреты | Совпадений с текущими паролями и SCRAM всех ролей, закрытых PEM-ключей в выдаваемом комплекте нет. Учебные строки источника не выданы за настоящие секреты | [Сканирование](review_fix/static_review.json), [доступ к приватному ключу](review_fix/TLS_key_access.json) |

[Таблица F01–F07 и дополнительных исправлений](review_fix/CORRECTIONS.md), [инструкция запуска здесь и восстановления на другой машине](../RESTORE_ELSEWHERE.md), [машинный итог](package_checks.json).

Ссылки на исходники с #L указывают номера строк для проверки в исходном тексте; поведение таких фрагментов зависит от Markdown/Git-просмотрщика. Проверены локальные пути, а не публикация в Git/LMS.

Старые отрицательные тесты прав/noSSL/checksum/ALTERX/V005 сохранены; ожидаемая ошибка не переименована в успешный опыт. Данные не перегенерировались, успешные миграции не переписывались. Ограничения DEFAULT now(), локали C и Hash Batches раскрыты. Организационные меры ИБ не выданы за production-факты. Подробные №9/10 сохранены при противоречии общей экзаменационной строке V001–V008.

Архив с отчётами не автономен: тяжёлые копии и приватная среда передаются отдельно по согласованному закрытому каналу. Сам факт внешней передачи, публикации, LMS, отметок преподавателя и устной защиты не заявлен. Проверка нового ZIP, отдельной распаковки и всех хэшей сопровождает архив отдельной квитанцией в outputs.


### Размещение после полного переноса — 10.12.2026

Весь рабочий комплект собран в D:/dba-work/Ruzieva_DBA_20261207; прежние пути C work/outputs — ссылки. [Проверка переноса, данных и запуска](move_to_D/TRANSFER.md). Датированные прежние логи не переписаны.


Уточнение 11.12.2026: Техническая часть плана и runbook подготовлена; согласованные окно деплоя и ответственный не предоставлены. F02: обязательные контакты и согласованное исключение отсутствуют; F03 открыт. F08: ошибочная отметка снята. F09: текущие пути проверены по файловой системе и конфигурации, без запуска БД. [Итог правок](document_final/REVIEW.md).
