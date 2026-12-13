# Завершение GUI-проверок — 08.12.2026

Студент: Рузиева Карина Андреевна, ПИ 4-2. DBeaver Community 26.2.5; PostgreSQL 18.7. Ранее зафиксированные сбои управления интерфейсом преодолены; следующие действия теперь выполнены и подтверждены.

## Лабораторная №1

1. Создано подключение PostgreSQL@localhost (4), localhost:55432, сначала chinook, затем служебная postgres с отображением всех баз. Аутентификация — локальный PgPass. [Тест соединения](../reports/lab_01/evidence/gui_01_connection.png).
2. В SQL-редакторе выполнен SELECT version() вместе с базой, ролью и портом: PostgreSQL 18.7, postgres, postgres, 55432. [SQL](../reports/lab_01/gui_server_version.sql), [результат](../reports/lab_01/evidence/gui_15_SELECT_version.png).
3. В мастере Backup выбран Local Client PostgreSQL 18. Реальный журнал подтверждает D:/PostgreSQL/18/bin/pg_dump.exe, localhost:55432, формат p, файл chinook_gui_backup.sql. [Local Client](../reports/lab_01/evidence/gui_02_local_client.png), [настройки](../reports/lab_01/evidence/gui_03_dump_settings.png), [полный журнал из DBeaver](../reports/lab_01/evidence/gui_04_dump_log.txt), [завершение](../reports/lab_01/evidence/gui_04_dump_completed.png), [сам дамп](../reports/lab_01/chinook_gui_backup.sql).
4. До удаления этот новый GUI-дамп отдельно восстановлен в chinook_gui_verify. Совпали количества и MD5 упорядоченного JSON всего содержимого всех 11 таблиц. [Лог](../reports/lab_01/evidence/gui_05_backup_verification.txt), [отпечатки до](../reports/lab_01/evidence/gui_06_before_fingerprints.json).
5. Через DBeaver, подключённый к служебной postgres на 55432, удалена только chinook. Предварительно просмотрен конкретный DROP DATABASE chinook. [Объект](../reports/lab_01/evidence/gui_07_drop_target.png), [SQL](../reports/lab_01/evidence/gui_08_drop_sql.png), [отсутствие в дереве](../reports/lab_01/evidence/gui_09_database_absent.png), [живая проверка каталога](../reports/lab_01/evidence/gui_09_database_absent.txt).
6. Через Create New Database создана пустая chinook. Через Tools → Execute script выполнен проверенный Plain-файл: DBeaver вызвал psql.exe для chinook на 55432. pg_restore для Plain не применялся. [Создание](../reports/lab_01/evidence/gui_10_create_database.png), [настройки restore](../reports/lab_01/evidence/gui_11_restore_settings.png), [журнал](../reports/lab_01/evidence/gui_12_restore_log.txt), [завершение](../reports/lab_01/evidence/gui_12_restore_completed.png).
7. После GUI-восстановления вновь совпали все 11 отпечатков; тот же контрольный SELECT выполнен в SQL-редакторе DBeaver. [SQL](../reports/lab_01/gui_verification.sql), [JSON](../reports/lab_01/evidence/gui_13_restored_fingerprints.json), [живой результат GUI](../reports/lab_01/evidence/gui_14_live_counts_and_hashes.png).
8. Полная ERD public экспортирована из DBeaver и просмотрена. [PNG](../reports/lab_01/erd_dbeaver.png). Она содержит 11 таблиц, playlist/playlist_track, составной PK playlist_track(playlist_id,track_id), отдельный PK invoice_line_id и самоссылку employee.reports_to. Набор таблиц и FK совпадает с созданной из каталога Mermaid. Внешний вид обозначений DBeaver отличается; точные типы, NULL/NOT NULL и кардинальности явно заданы в [каталожной Mermaid](../reports/lab_01/erd.md), а не выводятся из толщины линий PNG.

Локализованные служебные сообщения pg_dump/psql сам DBeaver местами отобразил с символами замены. Журналы сохранены как наблюдались, без реконструкции текста. SQL-команды, имена объектов, COPY, завершение задач, UTF-8 дампа и содержимое восстановленных таблиц проверены отдельно.

## Лабораторная №2 и финальная ERD

ERD исходного этапа построена через DBeaver по сохранённой ранней копии eshop_restore_test. Это четыре основные таблицы customers/products/orders/order_items и две таблицы audit_log/price_history, созданные при упражнениях №2. Поле customers.name ещё исходное; поздние миграции в эту копию не применялись. [Скриншот с именем базы](../reports/lab_02/evidence/gui_01_initial_schema.png), [полный PNG](../reports/lab_02/erd_dbeaver_initial.png).

Дополнительно построена актуальная диаграмма основной eshop после V008: full_name, phone_encrypted, loyalty_points, category_id, promo_code_id, manager_id, confirmed_at. Полный экспорт содержит 12 объектов (9 таблиц и 3 представления, включая объекты расширения pg_stat_statements). Это каталог реальной БД, без добавления вымышленных employees/managers. [GUI](../reports/lab_02/evidence/gui_02_final_schema.png), [полная финальная ERD](../reports/lab_10/erd_dbeaver_final.png).

## Лабораторная №7

Создано отдельное подключение PostgreSQL@localhost (5), localhost:6432/eshop, app_backend, PostgreSQL PgPass. [Параметры](../reports/lab_07/evidence/gui_01_pool_settings.png), [успешный тест](../reports/lab_07/evidence/gui_02_pool_connection.png).

В SQL-редакторе именно этого подключения выполнен [контрольный запрос](../reports/lab_07/gui_pool_verification.sql): database=eshop, role=app_backend, visible_orders=9833, backend_port=55432, backend_tls=true, tls_version=TLSv1.3. [Снимок реального результата](../reports/lab_07/evidence/gui_03_pool_RLS_TLS_result.png). 6432 — клиентский порт подключения DBeaver, а inet_server_port() показывает порт PostgreSQL за пулером: 55432. RLS сохранена; 9833 — pending/processing, а не все 200000 заказов.

## Внешние статусы

Обязательных незавершённых GUI-действий по №1/2/7 не осталось. Контакты runbook не предоставлены; организационные пункты ИБ не выданы за подтверждённые. Трактовка BASELINE 1 / отозванной V005 и COUNT приложения при RLS требует согласования критериев. Публикация, LMS, отзыв преподавателя и устная защита не выполнены. Четыре Mermaid синтаксически проверены; отдельный SVG-рендер не подтверждён, экспортированные PNG ERD просмотрены.
