# GUI-проверки выполнены — 08.12.2026

Рузиева Карина Андреевна, ПИ 4-2. Обязательных оставшихся GUI-действий по №1/2/7 нет. [Подробный журнал, SQL, снимки и дамп](verification/GUI_COMPLETION.md).

Для повторной проверки откройте DBeaver: собственное подключение PostgreSQL@localhost (4) ведёт на localhost:55432 под postgres; (5) — localhost:6432/eshop под app_backend. Оба используют локальный PostgreSQL PgPass; пароль в чат не нужен. Существующий пользовательский сервер 5432 не выбирайте.

1. Через (4) откройте reports/lab_01/gui_server_version.sql, назначьте подключение (4) и выполните Ctrl+Enter: PostgreSQL 18.7, postgres, 55432.
2. Для (4) выберите активную базу chinook через Ctrl+0; выполните reports/lab_01/gui_verification.sql. Получаются 11 строк с количествами и MD5, совпадающими с evidence/gui_13_restored_fingerprints.json.
3. Полные PNG ERD уже экспортированы: reports/lab_01/erd_dbeaver.png, reports/lab_02/erd_dbeaver_initial.png, reports/lab_10/erd_dbeaver_final.png. Исходная eshop взята из сохранённой eshop_restore_test; основная eshop уже после V008. Эти этапы не смешиваются.
4. В (5) выполните reports/lab_07/gui_pool_verification.sql: app_backend, 9833 заказа по RLS, backend_port=55432, backend_tls=true, TLSv1.3. Клиентский порт (5) —6432; inet_server_port() показывает PostgreSQL за пулером.

GUI-дамп chinook_gui_backup.sql и полный цикл Backup → DROP → CREATE → Execute script через psql уже реально выполнены. Local Client PostgreSQL 18 подтверждён настоящим путём D:/PostgreSQL/18/bin/pg_dump.exe в журнале. Повторять удаление базы для обычной проверки не требуется. При будущем отдельном учебном повторе сначала получите проверенную копию, переключитесь на служебную postgres именно на 55432 и проверяйте целевой объект chinook.

Прежние сбои управления интерфейсом были реальными, но в новом проходе преодолены. Четыре Mermaid синтаксически проверены; отдельный SVG-рендер не подтверждён. PNG ERD экспортированы из DBeaver и просмотрены.

LMS, публикация, согласование критериев и устная защита — внешние статусы. Во время устной защиты ИИ запрещён источником.
