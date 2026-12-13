# Матрица фактических привилегий

Снимок 09.12.2026 после исправления F01, eshop:55432 после V008. S=SELECT, I=INSERT, U=UPDATE, D=DELETE. ACL и RLS проверяются отдельно.

| Роль | Таблица | CONNECT | USAGE schema | Права | RLS |
|---|---|---|---|---|---|
|analyst_ivanova|audit_log|True|True|S|False|
|analyst_ivanova|categories|True|True|S|False|
|analyst_ivanova|customers|True|True|S|True|
|analyst_ivanova|flyway_schema_history|True|True|S|False|
|analyst_ivanova|order_items|True|True|S|False|
|analyst_ivanova|orders|True|True|S|True|
|analyst_ivanova|price_history|True|True|S|False|
|analyst_ivanova|products|True|True|S|False|
|analyst_ivanova|promo_codes|True|True|S|False|
|analyst_petrov|audit_log|True|True|S|False|
|analyst_petrov|categories|True|True|S|False|
|analyst_petrov|customers|True|True|S|True|
|analyst_petrov|flyway_schema_history|True|True|S|False|
|analyst_petrov|order_items|True|True|S|False|
|analyst_petrov|orders|True|True|S|True|
|analyst_petrov|price_history|True|True|S|False|
|analyst_petrov|products|True|True|S|False|
|analyst_petrov|promo_codes|True|True|S|False|
|app_backend|audit_log|True|True|—|False|
|app_backend|categories|True|True|—|False|
|app_backend|customers|True|True|S|True|
|app_backend|flyway_schema_history|True|True|—|False|
|app_backend|order_items|True|True|SIU|False|
|app_backend|orders|True|True|SIU|True|
|app_backend|price_history|True|True|—|False|
|app_backend|products|True|True|S|False|
|app_backend|promo_codes|True|True|—|False|
|eshop_app|audit_log|True|True|—|False|
|eshop_app|categories|True|True|—|False|
|eshop_app|customers|True|True|S|True|
|eshop_app|flyway_schema_history|True|True|—|False|
|eshop_app|order_items|True|True|SIU|False|
|eshop_app|orders|True|True|SIU|True|
|eshop_app|price_history|True|True|—|False|
|eshop_app|products|True|True|S|False|
|eshop_app|promo_codes|True|True|—|False|
|eshop_manager|audit_log|True|True|SIU|False|
|eshop_manager|categories|True|True|—|False|
|eshop_manager|customers|True|True|SIU|True|
|eshop_manager|flyway_schema_history|True|True|—|False|
|eshop_manager|order_items|True|True|SIU|False|
|eshop_manager|orders|True|True|SIU|True|
|eshop_manager|price_history|True|True|SIU|False|
|eshop_manager|products|True|True|SIU|False|
|eshop_manager|promo_codes|True|True|—|False|
|eshop_readonly|audit_log|True|True|S|False|
|eshop_readonly|categories|True|True|S|False|
|eshop_readonly|customers|True|True|S|True|
|eshop_readonly|flyway_schema_history|True|True|S|False|
|eshop_readonly|order_items|True|True|S|False|
|eshop_readonly|orders|True|True|S|True|
|eshop_readonly|price_history|True|True|S|False|
|eshop_readonly|products|True|True|S|False|
|eshop_readonly|promo_codes|True|True|S|False|
|eshop_report|audit_log|True|True|S|False|
|eshop_report|categories|True|True|S|False|
|eshop_report|customers|True|True|S|True|
|eshop_report|flyway_schema_history|True|True|S|False|
|eshop_report|order_items|True|True|S|False|
|eshop_report|orders|True|True|S|True|
|eshop_report|price_history|True|True|S|False|
|eshop_report|products|True|True|S|False|
|eshop_report|promo_codes|True|True|S|False|
|postgres|audit_log|True|True|SIUD|False|
|postgres|categories|True|True|SIUD|False|
|postgres|customers|True|True|SIUD|True|
|postgres|flyway_schema_history|True|True|SIUD|False|
|postgres|order_items|True|True|SIUD|False|
|postgres|orders|True|True|SIUD|True|
|postgres|price_history|True|True|SIUD|False|
|postgres|products|True|True|SIUD|False|
|postgres|promo_codes|True|True|SIUD|False|

Менеджер теперь имеет S/I/U и USAGE последовательностей на все шесть таблиц этапа №2: customers, products, orders, order_items, audit_log, price_history. DELETE не выдан ни на одну из шести; SUPERUSER/BYPASSRLS отсутствуют. На categories, promo_codes и flyway_schema_history права менеджера не расширялись. Политики manager_* разрешают S/I/U при сохранённой RLS.

eshop_readonly/eshop_report получают будущие SELECT для объектов, создаваемых postgres. Приложение не наследует readonly. У app_backend customers без применимой политики закрыта default-deny; заказы видны только pending/processing. У аналитика на orders нет применимой политики, поэтому GRANT SELECT сохраняется, а видимость равна нулю.

[Корректирующий SQL](fix_F01_manager_price_history.sql), [тест всех шести таблиц](test_F01_manager_six_tables.sql), [положительный результат](../../verification/review_fix/F01_positive_six_tables.txt), [шесть отказов DELETE 42501](../../verification/review_fix/F01_negative_delete_six_tables.txt), [последовательности](../../verification/review_fix/final_manager_sequences.txt), [сводная проверка](../../verification/review_fix/F01_verification.json), [политики](policies.json).

[Исторический снимок до исправления](../../verification/review_fix/history/reports/lab_02/evidence/final_privileges.json) сохранён отдельно: в нём price_history действительно не имела нужных прав. Тестовые строки откатились; default SERIAL-тест израсходовал одно значение последовательности price_history (nextval не транзакционен), сброс не выполнялся.
