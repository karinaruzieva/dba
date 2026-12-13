# Итоговый отчёт: проект eshop

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата:** 07.12.2026 (Europe/Moscow)

Работы выполнены на отдельном локальном учебном экземпляре PostgreSQL 18.7 x64, `127.0.0.1:55432`; PgBouncer — `127.0.0.1:6432`. Бинарные программы найдены установленными; существующий сервер 5432 и найденные прежние комплекты не перезаписывались. Отчёт отражает фактические запуски 07–08.12.2026. Обязательные GUI-пункты DBeaver завершены и подтверждены. Устная защита и внешняя сдача не выполнены; комплект не объявлен сданным преподавателю.

[Статус десяти работ и инструкция](README.md), [матрица требований](requirements_matrix.md), [реестр 157 исходных файлов](source_registry.md), [журнал расхождений](discrepancies.md), [места тяжёлых копий](BACKUPS_MANIFEST.md).

## 1. Описание базы данных

eshop хранит покупателей, товары, заказы и позиции. После миграций добавлены категории, промокоды и баллы лояльности, full_name и обязательные поля заказа. Цена/остаток/количество ограничены CHECK, email и коды уникальны; orders.total_amount — учебная денормализация, автоматическая синхронизация с позициями не реализована заданием. region остаётся текстовым кодом, нормализация в отдельный справочник не внедрялась.

| Таблица | Фактических строк |
|---|---:|
| customers |20000|
| products |1000|
| orders |200000|
| order_items |600000|
| categories |3|
| promo_codes |2|
| audit_log |0|
| price_history |0|

audit_log/price_history — таблицы демонстрации default privileges; flyway_schema_history — служебные метаданные, отдельно от предметной модели. Источник точных типов/nullable — [каталог](reports/lab_10/catalog.json) и [настоящий schema-only дамп](reports/lab_10/eshop_final_schema.sql).

```mermaid
erDiagram
    audit_log {
        bigint id PK "bigint; NOT NULL"
        text action "text; NULL"
        timestamptz created_at "timestamp with time zone; NULL"
    }
    categories {
        integer id PK "integer; NOT NULL"
        text name UK "text; NOT NULL"
    }
    customers {
        bigint id PK "bigint; NOT NULL"
        text email UK "text; NOT NULL"
        text phone "text; NULL"
        text region "text; NOT NULL"
        timestamptz created_at "timestamp with time zone; NULL"
        bytea phone_encrypted "bytea; NULL"
        integer loyalty_points "integer; NULL"
        text full_name "text; NOT NULL"
    }
    order_items {
        bigint id PK "bigint; NOT NULL"
        bigint order_id FK "bigint; NOT NULL"
        bigint product_id FK "bigint; NOT NULL"
        integer quantity "integer; NOT NULL"
        numeric unit_price "numeric(10,2); NOT NULL"
    }
    orders {
        bigint id PK "bigint; NOT NULL"
        bigint customer_id FK "bigint; NOT NULL"
        text status "text; NOT NULL"
        numeric total_amount "numeric(12,2); NOT NULL"
        timestamptz created_at "timestamp with time zone; NULL"
        integer promo_code_id FK "integer; NULL"
        integer manager_id "integer; NOT NULL"
        timestamptz confirmed_at "timestamp with time zone; NOT NULL"
    }
    price_history {
        bigint id PK "bigint; NOT NULL"
        bigint product_id "bigint; NULL"
        numeric old_price "numeric(10,2); NULL"
        timestamptz changed_at "timestamp with time zone; NULL"
    }
    products {
        bigint id PK "bigint; NOT NULL"
        text name "text; NOT NULL"
        text description "text; NULL"
        numeric price "numeric(10,2); NOT NULL"
        integer stock_qty "integer; NOT NULL"
        timestamptz created_at "timestamp with time zone; NULL"
        integer category_id FK "integer; NULL"
    }
    promo_codes {
        integer id PK "integer; NOT NULL"
        text code UK "text; NOT NULL"
        numeric discount_pct "numeric(5,2); NOT NULL"
        date valid_until "date; NULL"
        boolean is_active "boolean; NOT NULL"
    }
    orders ||--o{ order_items : "order_items_order_id_fkey"
    products ||--o{ order_items : "order_items_product_id_fkey"
    customers ||--o{ orders : "orders_customer_id_fkey"
    promo_codes |o--o{ orders : "orders_promo_code_id_fkey"
    categories |o--o{ products : "products_category_id_fkey"
```

Связи N:M customers–products реализуются через orders/order_items, а не прямым FK. Nullable category_id/promo_code_id допускают отсутствие родителя; обязательность дочерней коллекции из FK не следует. `full_name` NOT NULL, `name` отсутствует; `loyalty_points` INTEGER DEFAULT 0 допускает NULL. `confirmed_at` TIMESTAMPTZ NOT NULL без DEFAULT; manager_id INTEGER NOT NULL без DEFAULT, 0 — служебное учебное значение без фиктивной managers/employees.

[Финальная ERD, экспортированная из DBeaver](reports/lab_10/erd_dbeaver_final.png). Она включает также технические таблицы/представления; предметная Mermaid выше основана на каталоге.

## 2. Ролевая модель и RLS

eshop_readonly — NOLOGIN-профиль чтения, analyst_ivanova — LOGIN-член; eshop_app — SELECT customers/products, SELECT/INSERT/UPDATE orders/order_items и USAGE последовательностей, app_backend — LOGIN-член. DELETE приложению не выдан, readonly не наследуется приложением. Дополнительные роли: eshop_report/analyst_petrov для default privileges, eshop_manager для S/I/U всех шести таблиц на шаге №2, repl_user для физической копии, eshop_auditor для объектного аудита. postgres — суперпользователь DBA учебного стенда.

[Фактическая матрица](reports/lab_02/access_matrix.md), [политики](reports/lab_02/policies.json), [ролевая диаграмма](reports/lab_02/roles.mermaid). CONNECT/USAGE и последовательности проверены отдельно. Default privileges относятся к будущим объектам создателя postgres и не заменяют GRANT уже существующим.

```sql
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
CREATE POLICY customers_by_region ON customers FOR SELECT TO eshop_readonly
USING (region=current_setting('app.current_region',true));
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY app_active_orders ON orders FOR SELECT TO eshop_app
USING(status IN ('pending','processing'));
```

Полный набор INSERT/UPDATE и manager_* — в каталоге/дампе. RBAC задаёт разрешённые действия, RLS — предикат строк как элемент ABAC. Нет применимой политики — default-deny; суперпользователь обходит RLS. На исходных данных MSK=2, SPB=1, postgres=3, INSERT аналитика отклонён. После №7 app_backend видит **9833** активных заказа, postgres — **200000**, pending=3922. На customers у приложения нет применимой политики; аналитик без политики orders также видит там 0. Привилегия S сама по себе не отменяет этот фильтр. BYPASSRLS/FORCE RLS ради изменения эталона не добавлялись.

### Исправление ACL — 09.12.2026

F01 закрыт двумя GRANT для price_history/sequence. На всех шести таблицах реально проверены S/I/U и шесть запретов DELETE с откатом; роли и RLS сохранены. [Результат](verification/review_fix/F01_verification.json), [актуальная матрица](reports/lab_02/access_matrix.md). Успешные V-файлы не изменены.

## 3. Резервное копирование и восстановление

Реально созданы plain/custom/schema/data/orders-only/directory -j4, глобальные роли и физический basebackup. pg_restore --list и pg_verifybackup выполнены. archive_mode=on, wal_level=replica, archive_timeout=60, WAL переключён и архивирован; pg_stat_archiver.failed_count=0 подтверждён **ранним снимком №3**, а не современным состоянием. Полные globals и физическая копия с хэшами/секретами оставлены приватно; публичный globals получен --no-role-passwords.

| Уровень | Частота регламента | Хранение |
|---|---|---|
| Логический custom | ежедневно |14 дней|
| Физический basebackup |еженедельно|4 недели|
| WAL |непрерывно|7 дней|
| Глобальные роли |еженедельно|4 недели|

[Полный регламент и разбор скрипта](reports/lab_03/backup_policy.md), [фактический запуск backup_eshop.ps1](reports/lab_03/evidence/backup_script_run.txt). Время ежедневного старта/ответственный не придуманы. Это регламент, а не доказательство уже прошедших недель расписания.

Выбранные учебные цели: логический RPO до 24 h, WAL-сценарий до 1 min при исправной цепочке/архиваторе; RTO малого логического восстановления 30 min. Это целевые показатели, не SLA и не измеренный RTO PITR. Расхождение хранения 4 недель basebackup/7 дней WAL требует проверки покрытой цепочки перед удалением сегментов.

В №4 выполнены DROP order_items/выборочный restore COUNT=4, полный restore в eshop_restore_test и восстановление основной eshop с PK/FK и 3/3/3/4. Ранний restore -t не восстанавливает все зависимости автоматически. Реальные safe_point/disaster_time сохранены; выполненное восстановление — на момент логического дампа, а не replay WAL. Настоящий PITR описан на отдельном экземпляре с recovery.signal/другим портом/archive_mode=off/target_action=pause. Дополнительный drill восстановил только удалённые pending-заказы и каскадные позиции из staging custom-дампа; ordered MD5 совпали. [Runbook и четыре письменных ответа](reports/lab_04/failover_runbook.md). Контакты не предоставлены, это явно отмечено по ответу пользователя.

### Актуальная проверка F07 — 09.12.2026

На 2026-12-09 20:46:34.866515+03: archived_count=127, **failed_count=39**; последнее неуспешное событие 2026-12-07T22:48:41.183713+03:00, последняя успешная архивация 2026-12-09T20:46:34.575264+03:00 (00000001000000000000007E). Новый сегмент 00000001000000000000007E (16777216 байт) появился в архиве D; failed_count за тест не вырос, счётчик не сбрасывался. [Новый WAL](verification/review_fix/F07_new_WAL.txt), [снимки до/после](verification/review_fix/F07_archiver_current.json). Ранний ноль №3 и поздние накопленные ошибки — разные датированные состояния.


Актуальная финальная копия с исправленными ACL: [полный restore и сверка](verification/review_fix/final_restore_verified.json), [пути/хэши/передача](BACKUPS_MANIFEST.md). Контактный блок №4 остаётся **открытым F02**, исключение преподавателя отсутствует.

## 4. Мониторинг

[Снимок здоровья №5](reports/lab_05/db_health_report.md): 21:18:29+03, client connections=1/210, active=1 (мониторинг), idle in transaction=0 после опытов, cache hit=99.97%. В products dead versions 0→60→0, dead_pct 0→95.24%→0, heap всё время 8192 B: таблице хватало страницы, FULL не обязан уменьшать файл. Накопительные счётчики не подменяют текущие точные количества.

Реально воспроизведены idle-блокировщик, ожидающий UPDATE, pg_blocking_pids, неэффективный cancel idle и освобождение ROLLBACK. Отдельно cancel активного оператора привёл к aborted-транзакции. Логи содержат still waiting for и медленный pg_sleep(0.7). logging_collector=on, log_min_duration_statement=500 ms, log_lock_waits=on.

Предложенные учебные пороги: cache hit<99% — расследовать нагрузку; устойчивый dead_pct>10% — проверить vacuum/длинные снимки; idle transaction>60 s — расследование, >5 min — эскалация; использование >80% max_connections — предупреждение. Внешние алерты не устанавливались, пороги не скопированы как доказанные production-нормы.

### Дополнение мониторинга — 09.12.2026

Текущий лог: **25 медленных выполнений SQL ≥500 ms** (10 в eshop), замер 2026-12-09 20:48:06.427544+03. [Полные границы, метод и ограничение журналирования](reports/lab_05/db_health_report.md), [JSON подсчёта](verification/review_fix/F04_slow_count.json). Это отдельный современный замер. Исторический снимок №5: idx_scan=0 у 7 индексов; максимальная idle-транзакция неприменима, таких транзакций 0.

## 5. Производительность

[Полный №6](reports/lab_06/lab06_report.md) содержит топ Q1–Q3 с calls/mean/stddev/pages-per-call, все текстовые EXPLAIN и обязательные самостоятельные опыты. Запрос JOIN до/после четырёх индексов выполнен по три раза, взяты последние планы. После нового сбора самым медленным оказался Q1 (mean 460.597 ms); предварительная агрегация orders перед LEFT JOIN дала в отдельном сравнении 627.276→271.666 ms. Это локальные замеры, а не обещание эффекта в другой среде. DML-EXPLAIN откатан.

Созданы индексы region, created_at, customer_id и order_items.order_id; затем partial orders(status) для активных, composite(status,created_at), CONCURRENTLY order_items.product_id, lower(customers.email), lower(products.name), CONCURRENTLY orders.total_amount DESC. Промежуточный полный status-индекс удалён. [Планы/размеры №7](reports/lab_07/index_comparison.md).

Autovacuum: после 1000 обновлений и 2 min при threshold=40050 счётчик остался 1; после настройки vacuum_scale_factor=0.01/analyze_scale_factor=0.005 и ещё 4000 обновлений счётчик вырос до 2, n_dead_tup=0. Ручной vacuum/vacuumdb выполнены и не выдаются за автоочистку.

PgBouncer **transaction** на 6432, 200 клиентов, pool 10+reserve5, SCRAM и TLS к серверу. Сессионный режим исследован и возвращён в transaction. Все измерения используют одну роль app_backend, RLS и select.sql; вход через psql работает. GUI-подключение DBeaver к пулеру проверено 08.12.2026: app_backend, 9833 заказа, backend TLS=true/TLSv1.3; [результат](reports/lab_07/evidence/gui_03_pool_RLS_TLS_result.png).

| Подключение | Клиенты / потоки / длительность | TPS | Средняя latency, ms | Лог |
|---|---|---:|---:|---|
|PgBouncer transaction :6432|50 / 4 / 30 s|871.725387|57.358|[recheck_transaction_pgbench.txt](reports/lab_07/evidence/recheck_transaction_pgbench.txt)|
|Прямое :55432|50 / 4 / 30 s|873.409179|57.247|[recheck_direct_pgbench.txt](reports/lab_07/evidence/recheck_direct_pgbench.txt)|
|PgBouncer session :6432|50 / 4 / 30 s|679.222341|73.614|[recheck_session_pgbench.txt](reports/lab_07/evidence/recheck_session_pgbench.txt)|

Повторные замеры сделаны после №8/№10, с TLS и объектным аудитом чтения orders; это объясняет более низкую пропускную способность относительно раннего №7 без этих затрат. Дискретные первые замеры оказались неполными, поэтому сохранены непрерывные наблюдения раз в секунду. В прямом прогоне 60 total_app_backends включают 10 уже простаивающих пулерных и 50 прямых; backend application_name может сохранять pgbench и в пуле, поэтому это имя само по себе их не различает. SHOW POOLS и состояния сопоставляются по времени. [Полное обоснование](reports/lab_07/pgbouncer_justification.md) содержит числа, ограничения SET/PREPARE и оценку памяти, отдельно помеченную оценкой.

### Итоговые расчёты №7 — уточнение 09.12.2026

Полный/частичный status-индекс: **1 433 600 / 90 112 байт = 15,91 раза**. B-tree: **157,847 / 9,894 ms = 15,95 раза** на данном историческом опыте. [Таблица размеров и три строки autovacuum](reports/lab_07/index_comparison.md): dead/count = 0/1 → 1000/1 → 0/2.

[Нагрузка с наблюдаемыми backend](reports/lab_07/pgbouncer_justification.md): transaction 10; прямое 60 всего = 50 прямых + 10 простаивающих пулерных; повторный session 13 зарегистрированных backend / 37 ожидающих, ещё sv_login=1. Это фактические точки из логов того же прогона, не конфигурационный максимум 15. Ранний опыт 15 backend не объединяется с поздним TPS.

## 6. Информационная безопасность

[Достоверный ИБ-чек-лист](reports/lab_08/ib_checklist.md). pgAudit 18.0: неофициальная сборка курса, разрешение преподавателя сообщено пользователем; установленная DLL совпала по SHA256, перед preload сделан backup, сервер и extension реально запустились. Сессионный write/ddl/role и OBJECT SELECT customers/orders подтверждены [реальными AUDIT](reports/lab_08/evidence/20_audit_excerpt.txt), включая analyst_ivanova. Объектный аудит не выключает SESSION DDL.

TLS реально включён; app_backend с sslmode=require получает ssl=true, с disable — отказ HBA. Правила стоят до общих host, PgBouncer использует server_tls_sslmode=require. Ключ сертификата доступен фактической учётной записи скрытого процесса. pg_settings показывает sighup для SSL-параметров — фактический способ применения отличается от комментария методички об обязательном postmaster restart.

pgcrypto зашифровал 20000 синтетических телефонов в BYTEA; до маскирования проверены 20000 совпадений, после phone='***' аналитик MSK видит маску/байты. Открытый учебный ключ из задания не является настоящим секретом и не имитирует Vault/HSM. Локальные настоящие пароли, закрытый TLS-ключ, SCRAM и полный globals не включены в публичную папку.

По материалам курса это общие ПДн; учебная формулировка УЗ-3/УЗ-4 отмечена как упрощение материалов, без юридического заключения. РФ-размещение, согласия, ответственный, год хранения/неизменяемость аудита, шифрование backup at rest не подтверждены или не настроены. Эти поля не отмечены выполненными по одному наличию PostgreSQL.

## 7. Управление миграциями

Действующие SQL — в [migrations/](migrations/); [TOML](flyway.toml) без пароля и Markdown-ограждений. locations проверен установленным CLI и находится в [flyway]. Миграционные снимки и ошибочные примеры не входят в locations.

| Версия | Реальный результат |
|---|---|
|1|BASELINE initial_eshop_schema; V001 отсутствует по №9|
|002|Success — категории товаров/заполнение по цене|
|003|Success — промокоды и nullable FK|
|004|Success — loyalty_points DEFAULT 0|
|005|Ошибка 23502; транзакционно откатилась; отозвана как .sql.bak|
|006|Success — manager_id nullable/backfill0/NOT NULL|
|007|Success — confirmed_at по точному коду №10|
|008|Success — full_name и обновлённый view|
|R__|Первое выполнение Superseded, актуальное Success после full_name|


```text
TIME 2026-12-07T18:46:00.897157+00:00
COMMAND D:\tools\flyway-dist\flyway-10.22.0\flyway.cmd -configFiles=C:\Users\Honor\Documents\Codex\2026-12-07\files-mentioned-by-the-user-dba\outputs\Ruzieva_DBA\flyway.toml info
A more recent version of Flyway is available. Find out more about Flyway 13.13.0 at https://rd.gt/3rXiSlV

Flyway OSS Edition 10.22.0 by Redgate

See release notes here: https://rd.gt/416ObMi
Database: jdbc:postgresql://127.0.0.1:55432/eshop (PostgreSQL 18.7)
WARNING: Flyway upgrade recommended: PostgreSQL 18.7 is newer than this version of Flyway and support has not been tested. The latest supported version of PostgreSQL is 17.
Schema version: 008

+------------+---------+-----------------------------+----------+---------------------+------------+----------+
| Category   | Version | Description                 | Type     | Installed On        | State      | Undoable |
+------------+---------+-----------------------------+----------+---------------------+------------+----------+
|            | 1       | initial_eshop_schema        | BASELINE | 2026-12-07 21:39:15 | Baseline   | No       |
| Versioned  | 002     | add products category       | SQL      | 2026-12-07 21:41:47 | Success    | No       |
| Versioned  | 003     | create promo codes          | SQL      | 2026-12-07 21:41:48 | Success    | No       |
| Repeatable |         | orders summary view         | SQL      | 2026-12-07 21:41:48 | Superseded |          |
| Versioned  | 004     | add customer loyalty points | SQL      | 2026-12-07 21:43:45 | Success    | No       |
| Versioned  | 006     | fix manager id              | SQL      | 2026-12-07 21:44:34 | Success    | No       |
| Versioned  | 007     | add confirmed at safe       | SQL      | 2026-12-07 21:45:02 | Success    | No       |
| Versioned  | 008     | rename customer name        | SQL      | 2026-12-07 21:45:15 | Success    | No       |
| Repeatable |         | orders summary view         | SQL      | 2026-12-07 21:45:15 | Success    |          |
+------------+---------+-----------------------------+----------+---------------------+------------+----------+


EXIT 0
```

[Финальный validate](reports/lab_10/evidence/12_final_validate.txt) прошёл. В PostgreSQL Failed может отсутствовать после транзакционного отката: реальный V005 показывался Pending. История вручную не редактировалась; успешная фиктивная V005/V001 не создавалась ради общей формулировки exam.md.

Checksum mismatch V002 получен реально, затем восстановлены исходные байты, validate прошёл без repair для сокрытия ошибки. Отдельная eshop_v004_error дала синтаксическую ошибку ALTERX до применения V004, отсутствие изменений/failed-записи и успешный повтор после исправления. [Migration Plan V003](migration_plan_V003.md), [план V004](reports/lab_09/migration_plan_V004.md), [runbook](reports/lab_09/deploy_runbook.md) описывают выбранную цель review_v003_ruzieva_20261209 на 55432; окно и ответственный отсутствуют. DBA-review, production-деплой, уведомления и smoke отсутствующего приложения не заявлены.

### Конкретный будущий план — 09.12.2026

Цель V003: **127.0.0.1:55432 / review_v003_ruzieva_20261209 / public** после BASELINE 1/V002. [План](migration_plan_V003.md) и [runbook](reports/lab_09/deploy_runbook.md) используют замороженные V002/V003, target=003 и проверенные JDBC-лимиты 5s/60s. V003 на этой цели Pending; повторного применения поверх основной Success не было. Окно и ответственный не предоставлены — организационная часть **F03 открыта**.

## 8. Поэтапные изменения и rollback

| Операция | Опасный/неподготовленный путь | Применённый или описанный подход и ограничение |
|---|---|---|
| ADD NOT NULL без DEFAULT | На непустой таблице ошибка 23502 | V006: nullable → UPDATE 0 → NOT NULL; backfill/проверка могут блокировать |
| confirmed_at | Не учитывать старые строки/клиентов | V007 точной последовательностью №10; DEFAULT now() уже заполнил старые строки; после DROP DEFAULT клиент обязан передавать значение |
| name → full_name | Мгновенно сломать view/старых клиентов | V008 ADD/FILL/NOT NULL/переключить view/DROP; в production разнести релизы и поддержать обе версии клиента |
| Индекс на большой таблице | Обычный CREATE INDEX блокирует запись | CREATE INDEX CONCURRENTLY вне транзакции; проверен indisvalid; ожидания всё равно возможны |
| DROP TABLE | Потерять данные и зависимости | Только описательно: прекратить использование, проверить зависимости и сохранить данные, удалять отдельным согласованным релизом |
| Изменение типа | Переписать таблицу под длительной блокировкой | Только описательно: новый столбец, backfill, совместимость и контролируемое переключение |

Инцидент V005 решён отзывом ошибочного файла и V006; undo — отдельная альтернативная стратегия до forward fix, не DROP поверх успешной V006. repair правит историю, не отменяет SQL и не делает успешно применённую V003 снова Pending после ручного DROP. Возврат из backup должен сохранять согласованность схемы/данных/истории и учитывать потери после копии. VACUUM FULL/ANALYZE и REINDEX CONCURRENTLY реально выполнены; их логи приложены. Учебные последовательности в одном файле не доказывают отсутствие блокировок при реальном трафике.

## 9. Выводы и фактические ограничения

Практические опыты показали различие ACL и RLS, логического и физического восстановления, cancel idle/active, очистки версий и уменьшения файла, plan/cost/actual, транзакционных и сессионных пулов, истории миграций и фактической схемы. Для повторного применения полезны доказательные логи, отдельная тестовая БД и проверка catalog/info/validate вместе.

Сохранён работающий отдельный экземпляр и локальные тяжёлые копии, подготовлены десять отчётов и специальные документы. Обязательные GUI-действия DBeaver завершены 08.12.2026: [подробный журнал](verification/GUI_COMPLETION.md). Контакты runbook отсутствуют по ответу пользователя; для реального использования нужно их заполнить. Публикация репозитория и LMS не поручены; устная защита не пройдена. Технические ответы для подготовки — [defense_answers.md](defense_answers.md); ИИ во время устной защиты запрещён источником.


### Историческая финальная проверка хранения и восстановления (07–08.12)

После дополнительного инцидента места на C копии и архив WAL перенесены на D, на этом историческом этапе PGDATA ещё находился на C; 09.12 он перенесён на D, логический путь оставлен junction. Полный контрольный restore финальной копии завершился успешно. История ошибок архивирования не скрыта; новый WAL после исправления доступа архивируется без роста failed_count. [Манифест](BACKUPS_MANIFEST.md), [проверка комплекта](verification/package_checks.json), [инцидент и повторное восстановление](verification/storage_incident.md), [повторная проверка подключений/Flyway](verification/after_storage_recheck.txt).

### Повторная проверка исправленного комплекта — 09.12.2026

[Таблица F01–F07 и дополнительных исправлений](verification/review_fix/CORRECTIONS.md), [проверка всех десяти работ и восьми блоков экзамена](verification/review_fix/ALL_LABS_REVIEW.md), [финальные проверки](verification/FINAL_CHECKS.md). F02 и организационные поля F03 остаются открытыми по факту отсутствия сведений. Полное соответствие и зачёт не заявляются.


### Размещение после полного переноса — 10.12.2026

Весь рабочий комплект собран в D:/dba-work/Ruzieva_DBA_20261207; прежние пути C work/outputs — ссылки. [Проверка переноса, данных и запуска](verification/move_to_D/TRANSFER.md). Датированные прежние логи не переписаны.


Уточнение 11.12.2026: Техническая часть плана и runbook подготовлена; согласованные окно деплоя и ответственный не предоставлены. F02: обязательные контакты и согласованное исключение отсутствуют; F03 открыт. F08: ошибочная отметка снята. F09: текущие пути проверены по файловой системе и конфигурации, без запуска БД. [Итог правок](verification/document_final/REVIEW.md).
