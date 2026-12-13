# Лабораторная работа №6 — pg_stat_statements и EXPLAIN

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_06/lab_06.md).

Полный [lab06_report.md](lab06_report.md) содержит таблицы топ-запросов, размеры, сравнение до/после, письменные ответы и текстовые планы. Генератор, Q1–Q3 и итоговая оптимизация сохранены как исполняемые SQL. DML-опыт выполнен с ROLLBACK; исходные количества перед №7 подтверждены.

Самостоятельные пункты включены в полный отчёт: нестабильность времени, work_mem/Batches, status-индекс и FK/триггерные затраты. Дополнительные auto_explain и pgBadger пропущены как опциональные, а не как незавершённые обязательные пункты.


## Чек-лист первичного задания

- [x] `pg_stat_statements` подключён: `SELECT count(*) FROM pg_stat_statements` выполняется без ошибки.
- [x] Файл отчёта `lab06_report.md` создан; все таблицы и ответы перенесены в него.
- [x] Таблица топ-запросов (п. 1.3) заполнена, включая `страниц / calls`.
- [x] Для запросов Q1–Q3 определено, какие читают таблицы целиком (п. 1.4).
- [x] `EXPLAIN ANALYZE` выполнен до и после создания индексов; таблица сравнения (п. 2.4) заполнена.
- [x] Итоговый анализ проблемного запроса (часть 4) оформлен.
- [x] Значение `log_min_duration_statement` возвращено к исходному (если выполнялась часть 3).

## Доказательства запуска

- [01_generation.log](evidence/01_generation.log)
- [02_counts.txt](evidence/02_counts.txt)
- [03_extension.txt](evidence/03_extension.txt)
- [04_top_before.txt](evidence/04_top_before.txt)
- [05_table_sizes.txt](evidence/05_table_sizes.txt)
- [06_base_explain.txt](evidence/06_base_explain.txt)
- [07_dml_rollback.txt](evidence/07_dml_rollback.txt)
- [08_initial_indexes.txt](evidence/08_initial_indexes.txt)
- [09_fk_without_index.txt](evidence/09_fk_without_index.txt)
- [10_fk_trigger_before.txt](evidence/10_fk_trigger_before.txt)
- [11_join_before.txt](evidence/11_join_before.txt)
- [12_workmem_64k.txt](evidence/12_workmem_64k.txt)
- [13_indexes_created.txt](evidence/13_indexes_created.txt)
- [14_join_after.txt](evidence/14_join_after.txt)
- [15_fk_trigger_after.txt](evidence/15_fk_trigger_after.txt)
- [16_status_index.txt](evidence/16_status_index.txt)
- [17_q2_status_index.txt](evidence/17_q2_status_index.txt)
- [18_top_after.txt](evidence/18_top_after.txt)
- [19_slowest.json](evidence/19_slowest.json)
- [20_slowest_before.txt](evidence/20_slowest_before.txt)
- [21_slowest_after.txt](evidence/21_slowest_after.txt)
- [22_choice.txt](evidence/22_choice.txt)
- [23_variability.txt](evidence/23_variability.txt)
- [24_parameter_cancelled.txt](evidence/24_parameter_cancelled.txt)
- [24_parameter_delivered.txt](evidence/24_parameter_delivered.txt)
- [24_parameter_pending.txt](evidence/24_parameter_pending.txt)
- [25_final_settings.txt](evidence/25_final_settings.txt)
