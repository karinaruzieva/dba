# Лабораторная работа №2 — Схема eshop, роли и RLS

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_02/lab_02.md).

## Исходная схема и данные

Созданы четыре основные таблицы строго по DDL №2. Исходные количества: customers=3, products=3, orders=3, order_items=4; зафиксированы до изменения объёмов. [schema_data.sql](schema_data.sql) содержит именно исходные DDL/DML, [ERD](erd.md) построена по восстановленной копии этого состояния.

## Ролевая модель и проверки

[roles.sql](roles.sql) задаёт роли и GRANT из задания. Локальные пароли после проверки заменены уникальными значениями, которые берутся из приватного файла/переменных окружения, а не публикуются. Приложение не наследует readonly и не получает DELETE. Аналитик прочитал customers и получил ожидаемый `permission denied` при INSERT. Тесты `SET ROLE` сохраняют `session_user=postgres`, что отличает их от отдельного входа; самостоятельные логины также проверены отдельно.

Применена политика customers_by_region с `app.current_region`: MSK — 2, SPB — 1, postgres — 3 в исходном наборе. RLS оставлена включённой; суперпользователь обходит её. У обычной роли без подходящей политики действует default-deny.

Выполнены обе демонстрации default privileges: audit_log доступна аналитику, а новая price_history сначала недоступна analyst_petrov, затем доступна после явного GRANT и назначения default privileges. GRANT ON ALL TABLES покрывает уже существующие объекты; default privileges привязаны к создателю postgres и относятся к будущим объектам.

## Самостоятельная часть

eshop_manager получил CONNECT, USAGE public, SELECT/INSERT/UPDATE на все шесть существовавших таблиц, USAGE последовательностей. Дополнительные политики manager_* обеспечивают эти разрешённые действия при включённой RLS customers/orders; DELETE проверен отрицательно и не выдан. Будущие таблицы миграций не наследуют права менеджера без нового GRANT.

RLS orders ограничивает app_backend статусами pending/processing, без BYPASSRLS. INSERT/UPDATE приложения допускают только эти статусы. Включение RLS orders также приводит к нулевой видимости заказов аналитиком, для которого политика заказов не задана; это не ошибка GRANT. На customers у приложения тоже нет применимой политики, поэтому его SELECT возвращает 0 строк. Эти ограничения сохранены при нагрузочных тестах.

[Фактическая матрица](access_matrix.md), [SQL дополнительных политик менеджера](manager_rls.sql), [JSON всех политик](policies.json), [ролевая диаграмма Mermaid](roles.mermaid). Стрелки ролей отражают членство; пунктир postgres обозначает администрирование, а не наследование роли суперпользователя.

## Что остаётся

08.12.2026 ERD построена через DBeaver из ранней сохранённой eshop_restore_test: четыре основные и две технические таблицы. [Полный PNG](erd_dbeaver_initial.png), [GUI с именем базы](evidence/gui_01_initial_schema.png). Дополнительно экспортирована [финальная схема после V008](../lab_10/erd_dbeaver_final.png). [Описание проверки](../../verification/GUI_COMPLETION.md).


## Чек-лист первичного задания

- [x] База `eshop` создана, 4 таблицы с данными.
- [x] Роли `eshop_readonly`, `eshop_app`, `analyst_ivanova`, `app_backend` созданы.
- [x] `analyst_ivanova` может выполнять SELECT, но не INSERT на `customers`.
- [x] RLS включён: `analyst_ivanova` с `app.current_region='MSK'` видит 2 клиента из 3.
- [x] ERD схемы сгенерирована в DBeaver. — исходный и финальный этапы различены; PNG сохранены.

## Доказательства запуска

- [01_database.log](evidence/01_database.log)
- [02_schema_data.log](evidence/02_schema_data.log)
- [03_initial_counts.txt](evidence/03_initial_counts.txt)
- [04_roles.log](evidence/04_roles.log)
- [12_independent.log](evidence/12_independent.log)
- [13_role_results.txt](evidence/13_role_results.txt)
- [14_manager_rls.txt](evidence/14_manager_rls.txt)
- [15_manager_allowed.txt](evidence/15_manager_allowed.txt)
- [16_manager_no_delete.txt](evidence/16_manager_no_delete.txt)
- [17_analyst_denied.txt](evidence/17_analyst_denied.txt)
- [final_privileges.json](evidence/final_privileges.json)
- [step_04.log](evidence/step_04.log)
- [step_05.log](evidence/step_05.log)
- [step_06.log](evidence/step_06.log)
- [step_07.log](evidence/step_07.log)
- [step_08.log](evidence/step_08.log)
- [step_09.log](evidence/step_09.log)
- [step_10.log](evidence/step_10.log)
- [step_11.log](evidence/step_11.log)
- [step_12.log](evidence/step_12.log)

## Исправление F01 — 09.12.2026

Ранняя проверка менеджера не охватила price_history: сохранённый ACL подтверждает пробел. Выполнены ровно два недостающих GRANT. Теперь SELECT/INSERT/UPDATE проверены под SET LOCAL ROLE eshop_manager на **всех шести таблицах** с ROLLBACK; INSERT price_history использовал настоящий default SERIAL и USAGE последовательности. DELETE на каждой таблице отклонён с 42501, SUPERUSER/BYPASSRLS не добавлялись, RLS сохранена. Данные до/после совпали по количествам и двум независимым от порядка суммам хэшей строк. Одно значение sequence израсходовано, строк не осталось.

[SQL исправления](fix_F01_manager_price_history.sql), [тест](test_F01_manager_six_tables.sql), [доказательство](../../verification/review_fix/F01_verification.json), [актуальная матрица](access_matrix.md). Успешные Flyway V-миграции сохранены побайтно. Финальные схема и новая custom-копия включают исправленные ACL.
