# Измеренные планы индексов

| Опыт | Execution Time, ms | Верхний hit+read, страниц | Узлы/индексы |
|---|---:|---:|---|
|03_pending_no_status_index.txt|157.847|3717|Parallel Seq Scan on orders|
|05_pending_full_index.txt|9.894|1650|Bitmap Heap Scan on orders; Bitmap Index Scan on idx_orders_status|
|08_pending_partial.txt|14.813|1649|Bitmap Heap Scan on orders; Bitmap Index Scan on idx_orders_active|
|09_delivered.txt|67.852|3717|Seq Scan on orders|
|10_compound_before.txt|4.392|194|Bitmap Heap Scan on orders; Bitmap Index Scan on idx_orders_active; Bitmap Index Scan on idx_orders_created_at|
|12_compound_after.txt|1.075|151|Index Scan using idx_orders_status_created on orders|
|13_product_before.txt|191.399|5000|Parallel Seq Scan on order_items|
|15_product_after.txt|7.246|572|Bitmap Heap Scan on order_items; Bitmap Index Scan on idx_order_items_product|
|16_lower_before.txt|21.239|217|Seq Scan on customers|
|18_lower_after.txt|1.208|3|Index Scan using idx_customers_email_lower on customers|
|19_plain_email.txt|0.362|2|Index Scan using customers_email_key on customers|

Полные планы лежат в evidence/. Размеры полного и частичного status-индексов: [06_index_sizes.txt](evidence/06_index_sizes.txt).

## Расчёты и размеры — уточнение 09.12.2026

Исходный опыт 07.12.2026 на 200000 orders, роль postgres, запрос pending; последовательные одиночные планы, не статистический benchmark.

| Показатель | Значение | Источник |
|---|---:|---|
| Без status B-tree, Execution Time | 157,847 ms | [план 03](evidence/03_pending_no_status_index.txt) |
| Полный status B-tree, Execution Time | 9,894 ms | [план 05](evidence/05_pending_full_index.txt) |
| Ускорение этого опыта | 157,847 / 9,894 = **15,95 раза** | отношение двух измерений выше |
| Полный idx_orders_status | **1 433 600 байт** | [размеры](evidence/06_index_sizes.txt) |
| Частичный idx_orders_active | **90 112 байт** | [размеры](evidence/06_index_sizes.txt) |
| Полный / частичный размер | 1 433 600 / 90 112 = **15,91 раза** | тот же исторический этап |

Полный индекс затем заменён частичным: это размеры двух последовательных состояний, а не двух одновременно существующих финальных объектов. Кэш/планировщик влияют на время; ускорение не переносится на другой стенд и не означает, что частичный индекс всегда быстрее полного.

## Трёхстрочная таблица autovacuum

| Момент | n_dead_tup | autovacuum_count | Порог / условия | Источник |
|---|---:|---:|---|---|
| До обновлений | 0 | 1 | исходный порог 50 + 0,2 × 200000 = 40050 | [22_autovacuum_before](evidence/22_autovacuum_before.txt) |
| После 1000 обновлений | 1000 | 1 | старый порог; ожидание 2 минуты | [24_default_after_2min](evidence/24_default_after_2min.txt) |
| После ещё 4000 обновлений | 0 | 2 | новый порог 50 + 0,01 × 200000 = 2050; scale_factor=0.01 / analyze=0.005 | [27_tuned_after](evidence/27_tuned_after.txt) |

Рост 1→2 относится именно к autovacuum_count. Последующий ручной VACUUM/vacuumdb проверен отдельно, его vacuum_count не подставлялся в эту таблицу. [Машинный пересчёт по сохранённым логам](../../verification/review_fix/F05_calculations.json).
