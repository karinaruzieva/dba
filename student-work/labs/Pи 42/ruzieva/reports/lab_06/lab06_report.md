# Анализ запросов eshop — lab06_report

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

Сервер PostgreSQL 18.7. Генератор выполнен целиком в одном psql-сеансе с setseed(0.42), после очистки и RESTART IDENTITY. Данные: customers=20000, products=1000, orders=200000, order_items=600000; затем ANALYZE. [Генератор](generate.sql), [Q1–Q3 и индексы](queries.sql).

## pg_stat_statements и полное чтение

Библиотека загружена при запуске выделенного экземпляра; CREATE EXTENSION и SELECT count(*) выполнены. Статистика сброшена, каждый Q1–Q3 выполнен по 5 раз с полным получением результата. Топ ниже содержит calls, mean/stddev, hits/reads и pages_per_call=(hit+read)/calls. Снимки относятся к последовательным этапам, а не к текущим накопительным значениям после всех лабораторных.

```text
TIME 2026-12-07T18:19:36.630965+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
       queryid        |                                   query                                   | calls |   mean_exec_time   |  stddev_exec_time  |    pages_per_call     | shared_blks_hit | shared_blks_read |     variability     
----------------------+---------------------------------------------------------------------------+-------+--------------------+--------------------+-----------------------+-----------------+------------------+---------------------
 -7711743011873830844 | SELECT c.name, COUNT(o.id) AS order_count, SUM(o.total_amount) AS revenue+|     5 | 451.28926000000007 |  103.8466999544733 | 2008.0000000000000000 |           10040 |                0 | 0.23011117072556364
                      | FROM   customers c                                                       +|       |                    |                    |                       |                 |                  | 
                      | LEFT   JOIN orders o ON o.customer_id = c.id                             +|       |                    |                    |                       |                 |                  | 
                      | GROUP  BY c.id, c.name                                                   +|       |                    |                    |                       |                 |                  | 
                      | ORDER  BY revenue DESC NULLS LAST                                         |       |                    |                    |                       |                 |                  | 
 -2407642049303486760 | SELECT p.name, SUM(oi.quantity) AS total_sold                            +|     5 | 267.69735999999995 |   40.5179926281942 | 5046.0000000000000000 |           25230 |                0 | 0.15135746063462938
                      | FROM   products p                                                        +|       |                    |                    |                       |                 |                  | 
                      | JOIN   order_items oi ON oi.product_id = p.id                            +|       |                    |                    |                       |                 |                  | 
                      | GROUP  BY p.id, p.name                                                   +|       |                    |                    |                       |                 |                  | 
                      | ORDER  BY total_sold DESC                                                 |       |                    |                    |                       |                 |                  | 
  6504210875899767185 | SELECT * FROM orders WHERE status = $1 ORDER BY created_at                |     5 |          120.88956 | 22.436420173690806 | 1791.0000000000000000 |            8955 |                0 | 0.18559435714457728
(3 rows)


EXIT 0
```

```text
TIME 2026-12-07T18:19:37.074205+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
   relname   | pages |  size   
-------------+-------+---------
 order_items |  5000 | 39 MB
 orders      |  1788 | 14 MB
 products    |    10 | 80 kB
 customers   |   217 | 1736 kB
(4 rows)


EXIT 0
```

По исходным планам Q1 читает все customers/orders для LEFT JOIN и агрегирования, Q2 сканирует orders ради pending и сортировки, Q3 читает order_items/products целиком для суммы всех продаж. Число hit+read сравнивается с размером heap; read отдельно не характеризует всю работу. Кольцевой буфер большой order_items и кэш ОС не означают физический диск при каждом read.

## Сравнение JOIN по последнему из трёх запусков

| Метрика | Без четырёх индексов | С индексами |
|---|---|---|
| Узлы сканирования |Parallel Seq Scan on order_items; Parallel Seq Scan on orders; Seq Scan on customers|Bitmap Heap Scan on orders; Bitmap Index Scan on idx_orders_created_at; Bitmap Heap Scan on customers; Bitmap Index Scan on idx_customers_region; Index Scan using idx_order_items_order on order_items|
| JOIN |Hash Join, Parallel Hash Join|Nested Loop, Hash Join|
| Execution Time, ms |305.661|43.138|
| Верхний Buffers hit+read, страниц |7551|4487|

Созданы idx_customers_region, idx_orders_created_at, idx_orders_customer_id, idx_order_items_order. Планировщик выбирает путь по стоимости; само наличие индекса не гарантирует его использование. Оценочные rows относятся к одному циклу узла, фактический объём — actual rows×loops. Для Parallel Seq Scan распределение по работникам нельзя сравнивать с полным размером таблицы без учёта loops/участия ведущего.

## Итоговый проблемный запрос

После нового сбора статистики самым медленным оказался Q1 (mean=460.597 ms, stddev=84.082 ms, pages/call=2085). Это установленный результат, а не назначение Q3 по примеру. Решение — агрегировать orders по customer_id до LEFT JOIN с customers. COALESCE(order_count,0) сохраняет смысл COUNT(o.id), а revenue для клиента без заказов остаётся NULL. [Исполняемый вариант](optimization.sql).

| Запрос | Причина | Решение | Последний из трёх запусков, ms |
|---|---|---|---|
| Q1 | JOIN 200000 заказов до агрегирования | Предварительная агрегация orders |627.276 → 271.666|

Эффект этого локального опыта не является гарантией для другого объёма/конкуренции; учитываются план и hit+read, а не только время.

## Самостоятельная часть

1. Отношения stddev/mean всех запросов сохранены в `23_variability.txt`; наибольшее определяется по фактическому столбцу variability. Отдельные повторные планы и разные status сохранены в `24_parameter_*`. Первый запуск и последующие различаются прогревом, планы — селективностью. Конкуренция других процессов ОС возможна (DBeaver и служебные процессы), но как доказанная причина не объявлена; конкурентная SQL-нагрузка в этом опыте специально не создавалась.
2. work_mem=64kB проверен до четырёх индексов. Batches>1 означает разбиение хеш-таблицы на партии с временным I/O, а не ошибку результата. План `12_workmem_64k.txt` сравнивается с `11_join_before.txt`; RESET/новый сеанс вернули обычный work_mem.
3. Индекс status для Q2 на примерно 20% таблицы реально создан, результат в `17_q2_status_index.txt`. Выбор Seq/Bitmap/Index определяется стоимостью и сортировкой; утверждение методички о неизбежном Seq Scan не подставлялось вместо реального плана. В №7 status-индекс удалён перед сравнением.
4. До индексов обнаружены FK orders.customer_id, order_items.order_id, order_items.product_id без индекса. DELETE заказа выполнен внутри BEGIN/ROLLBACK с удалением позиций перед ним; сохранены строки Trigger for constraint до/после idx_order_items_order. При ON DELETE CASCADE комментарий методички о безусловном запрете FK неточен: каскад разрешён, а отсутствие индекса заставляет искать позиции полным сканированием. Итоговые данные не изменены опытом.

auto_explain и pgBadger — опциональные пункты, пропущены; чужие иллюстрации pgBadger/CloudWatch не используются как результаты. Порог журнала остаётся 500 ms.

## Текстовые планы всех обязательных опытов

### 06_base_explain.txt

```text
TIME 2026-12-07T18:19:37.780414+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
                                                             QUERY PLAN                                                              
-------------------------------------------------------------------------------------------------------------------------------------
 HashAggregate  (cost=5980.11..6180.11 rows=20000 width=34) (actual time=269.846..277.224 rows=20000.00 loops=1)
   Group Key: c.id
   Batches: 1  Memory Usage: 1817kB
   Buffers: shared hit=2005
   ->  Hash Right Join  (cost=667.00..4980.11 rows=200000 width=34) (actual time=13.824..167.998 rows=200002.00 loops=1)
         Hash Cond: (o.customer_id = c.id)
         Buffers: shared hit=2005
         ->  Seq Scan on orders o  (cost=0.00..3788.00 rows=200000 width=16) (actual time=0.052..28.330 rows=200000.00 loops=1)
               Buffers: shared hit=1788
         ->  Hash  (cost=417.00..417.00 rows=20000 width=26) (actual time=13.565..13.574 rows=20000.00 loops=1)
               Buckets: 32768  Batches: 1  Memory Usage: 1506kB
               Buffers: shared hit=217
               ->  Seq Scan on customers c  (cost=0.00..417.00 rows=20000 width=26) (actual time=0.046..5.851 rows=20000.00 loops=1)
                     Buffers: shared hit=217
 Planning:
   Buffers: shared hit=151
 Planning Time: 8.725 ms
 Execution Time: 280.328 ms
(18 rows)


EXIT 0
```

### 07_dml_rollback.txt

```text
TIME 2026-12-07T18:19:38.779665+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
   status   | count 
------------+-------
 cancelled  | 40209
 delivered  | 40227
 pending    | 39978
 processing | 39803
 shipped    | 39783
(5 rows)

BEGIN
                                                     QUERY PLAN                                                      
---------------------------------------------------------------------------------------------------------------------
 Update on orders  (cost=0.00..5288.00 rows=0 width=0) (actual time=277.548..277.549 rows=0.00 loops=1)
   Buffers: shared hit=69629 dirtied=77 written=77
   ->  Seq Scan on orders  (cost=0.00..5288.00 rows=8042 width=38) (actual time=0.102..129.102 rows=8237.00 loops=1)
         Filter: (created_at < (now() - '700 days'::interval))
         Rows Removed by Filter: 191763
         Buffers: shared hit=1788
 Planning:
   Buffers: shared hit=6
 Planning Time: 0.340 ms
 Execution Time: 277.933 ms
(10 rows)

ROLLBACK
   status   | count 
------------+-------
 cancelled  | 40209
 delivered  | 40227
 pending    | 39978
 processing | 39803
 shipped    | 39783
(5 rows)


EXIT 0
```

### 10_fk_trigger_before.txt

```text
TIME 2026-12-07T18:19:40.095487+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
BEGIN
DELETE 3
                                                         QUERY PLAN                                                          
-----------------------------------------------------------------------------------------------------------------------------
 Delete on orders  (cost=0.42..8.44 rows=0 width=0) (actual time=0.182..0.183 rows=0.00 loops=1)
   Buffers: shared hit=12
   ->  Index Scan using orders_pkey on orders  (cost=0.42..8.44 rows=1 width=6) (actual time=0.080..0.081 rows=1.00 loops=1)
         Index Cond: (id = 1)
         Index Searches: 1
         Buffers: shared hit=7
 Planning:
   Buffers: shared hit=23
 Planning Time: 3.097 ms
 Trigger for constraint order_items_order_id_fkey: time=94.916 calls=1
 Execution Time: 95.341 ms
(11 rows)

ROLLBACK

EXIT 0
```

### 11_join_before.txt

```text
QUERY PLAN                                                                               
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=14004.85..14007.99 rows=1254 width=71) (actual time=296.251..305.234 rows=412.00 loops=1)
   Sort Key: (sum((oi.unit_price * (oi.quantity)::numeric))) DESC
   Sort Method: quicksort  Memory: 52kB
   Buffers: shared hit=7551
   ->  GroupAggregate  (cost=13762.92..13940.32 rows=1254 width=71) (actual time=294.483..304.865 rows=412.00 loops=1)
         Group Key: o.id, c.email
         Buffers: shared hit=7548
         ->  Gather Merge  (cost=13762.92..13908.97 rows=1254 width=49) (actual time=294.442..303.842 rows=1236.00 loops=1)
               Workers Planned: 2
               Workers Launched: 2
               Buffers: shared hit=7548
               ->  Sort  (cost=12762.90..12764.20 rows=522 width=49) (actual time=165.225..165.254 rows=412.00 loops=3)
                     Sort Key: o.id, c.email
                     Sort Method: quicksort  Memory: 57kB
                     Buffers: shared hit=7548
                     Worker 0:  Sort Method: quicksort  Memory: 52kB
                     Worker 1:  Sort Method: quicksort  Memory: 52kB
                     ->  Hash Join  (cost=4555.80..12739.33 rows=522 width=49) (actual time=81.290..164.590 rows=412.00 loops=3)
                           Hash Cond: (o.customer_id = c.id)
                           Buffers: shared hit=7516
                           ->  Parallel Hash Join  (cost=4076.21..12232.47 rows=10386 width=35) (actual time=71.931..152.760 rows=8124.00 loops=3)
                                 Hash Cond: (oi.order_id = o.id)
                                 Buffers: shared hit=6865
                                 ->  Parallel Seq Scan on order_items oi  (cost=0.00..7500.00 rows=250000 width=18) (actual time=0.041..31.355 rows=200000.00 loops=3)
                                       Buffers: shared hit=5000
                                 ->  Parallel Hash  (cost=4012.49..4012.49 rows=5098 width=25) (actual time=71.722..71.723 rows=2708.00 loops=3)
                                       Buckets: 16384  Batches: 1  Memory Usage: 640kB
                                       Buffers: shared hit=1865
                                       ->  Parallel Seq Scan on orders o  (cost=0.00..4012.49 rows=5098 width=25) (actual time=0.028..102.692 rows=4062.00 loops=2)
                                             Filter: (created_at > (now() - '30 days'::interval))
                                             Rows Removed by Filter: 95938
                                             Buffers: shared hit=1865
                           ->  Hash  (cost=467.00..467.00 rows=1007 width=30) (actual time=8.989..8.990 rows=1007.00 loops=3)
                                 Buckets: 1024  Batches: 1  Memory Usage: 71kB
                                 Buffers: shared hit=651
                                 ->  Seq Scan on customers c  (cost=0.00..467.00 rows=1007 width=30) (actual time=1.077..8.295 rows=1007.00 loops=3)
                                       Filter: (region = 'MSK'::text)
                                       Rows Removed by Filter: 18993
                                       Buffers: shared hit=651
 Planning:
   Buffers: shared hit=245
 Planning Time: 17.295 ms
 Execution Time: 305.661 ms
(43 rows)
```

### 12_workmem_64k.txt

```text
SET
                                                                            QUERY PLAN                                                                             
-------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=14267.24..14270.38 rows=1254 width=71) (actual time=243.432..264.757 rows=412.00 loops=1)
   Sort Key: (sum((oi.unit_price * (oi.quantity)::numeric))) DESC
   Sort Method: quicksort  Memory: 52kB
   Buffers: shared hit=7334, temp read=12 written=12
   ->  GroupAggregate  (cost=13972.81..14150.21 rows=1254 width=71) (actual time=241.944..264.463 rows=412.00 loops=1)
         Group Key: o.id, c.email
         Buffers: shared hit=7331, temp read=12 written=12
         ->  Gather Merge  (cost=13972.81..14118.86 rows=1254 width=49) (actual time=241.907..263.644 rows=1236.00 loops=1)
               Workers Planned: 2
               Workers Launched: 2
               Buffers: shared hit=7331, temp read=12 written=12
               ->  Sort  (cost=12972.79..12974.09 rows=522 width=49) (actual time=116.361..116.434 rows=412.00 loops=3)
                     Sort Key: o.id, c.email
                     Sort Method: external merge  Disk: 48kB
                     Buffers: shared hit=7331, temp read=12 written=12
                     Worker 0:  Sort Method: external merge  Disk: 48kB
                     Worker 1:  Sort Method: quicksort  Memory: 30kB
                     ->  Parallel Hash Join  (cost=4508.66..12949.23 rows=522 width=49) (actual time=55.889..113.832 rows=412.00 loops=3)
                           Hash Cond: (oi.order_id = o.id)
                           Buffers: shared hit=7299
                           ->  Parallel Seq Scan on order_items oi  (cost=0.00..7500.00 rows=250000 width=18) (actual time=0.023..25.548 rows=200000.00 loops=3)
                                 Buffers: shared hit=5000
                           ->  Parallel Hash  (cost=4505.46..4505.46 rows=256 width=39) (actual time=55.603..55.605 rows=137.33 loops=3)
                                 Buckets: 1024  Batches: 1  Memory Usage: 72kB
                                 Buffers: shared hit=2299
                                 ->  Hash Join  (cost=479.59..4505.46 rows=256 width=39) (actual time=6.344..82.878 rows=206.00 loops=2)
                                       Hash Cond: (o.customer_id = c.id)
                                       Buffers: shared hit=2299
                                       ->  Parallel Seq Scan on orders o  (cost=0.00..4012.49 rows=5098 width=25) (actual time=0.044..74.275 rows=4062.00 loops=2)
                                             Filter: (created_at > (now() - '30 days'::interval))
                                             Rows Removed by Filter: 95938
                                             Buffers: shared hit=1865
                                       ->  Hash  (cost=467.00..467.00 rows=1007 width=30) (actual time=6.208..6.209 rows=1007.00 loops=2)
                                             Buckets: 1024  Batches: 1  Memory Usage: 71kB
                                             Buffers: shared hit=434
                                             ->  Seq Scan on customers c  (cost=0.00..467.00 rows=1007 width=30) (actual time=0.944..5.750 rows=1007.00 loops=2)
                                                   Filter: (region = 'MSK'::text)
                                                   Rows Removed by Filter: 18993
                                                   Buffers: shared hit=434
 Planning:
   Buffers: shared hit=245
 Planning Time: 16.408 ms
 Execution Time: 281.566 ms
(43 rows)
```

### 14_join_after.txt

```text
QUERY PLAN                                                                              
---------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=3989.64..3992.78 rows=1254 width=71) (actual time=42.364..42.470 rows=412.00 loops=1)
   Sort Key: (sum((oi.unit_price * (oi.quantity)::numeric))) DESC
   Sort Method: quicksort  Memory: 52kB
   Buffers: shared hit=4487
   ->  HashAggregate  (cost=3909.43..3925.11 rows=1254 width=71) (actual time=41.326..41.810 rows=412.00 loops=1)
         Group Key: o.id, c.email
         Batches: 1  Memory Usage: 209kB
         Buffers: shared hit=4484
         ->  Nested Loop  (cost=411.51..3893.76 rows=1254 width=49) (actual time=4.125..38.302 rows=1236.00 loops=1)
               Buffers: shared hit=4484
               ->  Hash Join  (cost=411.09..2443.31 rows=418 width=39) (actual time=4.096..23.849 rows=412.00 loops=1)
                     Hash Cond: (o.customer_id = c.id)
                     Buffers: shared hit=2012
                     ->  Bitmap Heap Scan on orders o  (cost=156.82..2167.23 rows=8309 width=25) (actual time=1.964..18.350 rows=8124.00 loops=1)
                           Recheck Cond: (created_at > (now() - '30 days'::interval))
                           Heap Blocks: exact=1769
                           Buffers: shared hit=1794
                           ->  Bitmap Index Scan on idx_orders_created_at  (cost=0.00..154.74 rows=8309 width=0) (actual time=1.486..1.486 rows=8124.00 loops=1)
                                 Index Cond: (created_at > (now() - '30 days'::interval))
                                 Index Searches: 1
                                 Buffers: shared hit=25
                     ->  Hash  (cost=241.68..241.68 rows=1007 width=30) (actual time=2.111..2.115 rows=1007.00 loops=1)
                           Buckets: 1024  Batches: 1  Memory Usage: 71kB
                           Buffers: shared hit=218
                           ->  Bitmap Heap Scan on customers c  (cost=12.09..241.68 rows=1007 width=30) (actual time=0.171..1.781 rows=1007.00 loops=1)
                                 Recheck Cond: (region = 'MSK'::text)
                                 Heap Blocks: exact=216
                                 Buffers: shared hit=218
                                 ->  Bitmap Index Scan on idx_customers_region  (cost=0.00..11.84 rows=1007 width=0) (actual time=0.107..0.107 rows=1007.00 loops=1)
                                       Index Cond: (region = 'MSK'::text)
                                       Index Searches: 1
                                       Buffers: shared hit=2
               ->  Index Scan using idx_order_items_order on order_items oi  (cost=0.42..3.44 rows=3 width=18) (actual time=0.018..0.032 rows=3.00 loops=412)
                     Index Cond: (order_id = o.id)
                     Index Searches: 412
                     Buffers: shared hit=2472
 Planning:
   Buffers: shared hit=328
 Planning Time: 21.850 ms
 Execution Time: 43.138 ms
(40 rows)
```

### 15_fk_trigger_after.txt

```text
TIME 2026-12-07T18:19:47.806774+00:00
COMMAND D:\PostgreSQL\18\bin\psql.exe -X -w -v ON_ERROR_STOP=1 -d eshop
BEGIN
DELETE 3
                                                         QUERY PLAN                                                          
-----------------------------------------------------------------------------------------------------------------------------
 Delete on orders  (cost=0.42..8.44 rows=0 width=0) (actual time=0.295..0.296 rows=0.00 loops=1)
   Buffers: shared hit=9
   ->  Index Scan using orders_pkey on orders  (cost=0.42..8.44 rows=1 width=6) (actual time=0.086..0.089 rows=1.00 loops=1)
         Index Cond: (id = 1)
         Index Searches: 1
         Buffers: shared hit=4
 Planning:
   Buffers: shared hit=48
 Planning Time: 11.966 ms
 Trigger for constraint order_items_order_id_fkey: time=0.723 calls=1
 Execution Time: 1.302 ms
(11 rows)

ROLLBACK

EXIT 0
```

### 17_q2_status_index.txt

```text
QUERY PLAN                                                                  
---------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=5870.76..5970.71 rows=39980 width=39) (actual time=34.845..40.560 rows=39978.00 loops=1)
   Sort Key: created_at
   Sort Method: quicksort  Memory: 3416kB
   Buffers: shared hit=1827
   ->  Bitmap Heap Scan on orders  (cost=450.14..2814.89 rows=39980 width=39) (actual time=2.381..17.946 rows=39978.00 loops=1)
         Recheck Cond: (status = 'pending'::text)
         Heap Blocks: exact=1788
         Buffers: shared hit=1824
         ->  Bitmap Index Scan on idx_orders_status  (cost=0.00..440.14 rows=39980 width=0) (actual time=2.023..2.023 rows=39978.00 loops=1)
               Index Cond: (status = 'pending'::text)
               Index Searches: 1
               Buffers: shared hit=36
 Planning:
   Buffers: shared hit=151
 Planning Time: 8.234 ms
 Execution Time: 43.064 ms
(16 rows)
```

### 20_slowest_before.txt

```text
QUERY PLAN                                                                 
-------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=8235.88..8285.88 rows=20000 width=66) (actual time=600.658..604.414 rows=20000.00 loops=1)
   Sort Key: (sum(o.total_amount)) DESC NULLS LAST
   Sort Method: quicksort  Memory: 2172kB
   Buffers: shared hit=2085, temp read=40 written=107
   ->  HashAggregate  (cost=6557.11..6807.11 rows=20000 width=66) (actual time=557.605..582.335 rows=20000.00 loops=1)
         Group Key: c.id
         Batches: 5  Memory Usage: 8241kB  Disk Usage: 656kB
         Buffers: shared hit=2082, temp read=40 written=107
         ->  Hash Right Join  (cost=667.00..5057.11 rows=200000 width=40) (actual time=19.945..284.118 rows=200002.00 loops=1)
               Hash Cond: (o.customer_id = c.id)
               Buffers: shared hit=2082
               ->  Seq Scan on orders o  (cost=0.00..3865.00 rows=200000 width=22) (actual time=0.067..60.831 rows=200000.00 loops=1)
                     Buffers: shared hit=1865
               ->  Hash  (cost=417.00..417.00 rows=20000 width=26) (actual time=19.535..19.539 rows=20000.00 loops=1)
                     Buckets: 32768  Batches: 1  Memory Usage: 1506kB
                     Buffers: shared hit=217
                     ->  Seq Scan on customers c  (cost=0.00..417.00 rows=20000 width=26) (actual time=0.072..8.472 rows=20000.00 loops=1)
                           Buffers: shared hit=217
 Planning:
   Buffers: shared hit=247
 Planning Time: 32.537 ms
 Execution Time: 627.276 ms
(22 rows)
```

### 21_slowest_after.txt

```text
QUERY PLAN                                                                   
------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=7935.91..7985.91 rows=20000 width=58) (actual time=263.745..266.982 rows=20000.00 loops=1)
   Sort Key: o.revenue DESC NULLS LAST
   Sort Method: quicksort  Memory: 2016kB
   Buffers: shared hit=2085
   ->  Hash Left Join  (cost=6037.63..6507.14 rows=20000 width=58) (actual time=229.690..246.580 rows=20000.00 loops=1)
         Hash Cond: (c.id = o.customer_id)
         Buffers: shared hit=2082
         ->  Seq Scan on customers c  (cost=0.00..417.00 rows=20000 width=26) (actual time=0.047..2.970 rows=20000.00 loops=1)
               Buffers: shared hit=217
         ->  Hash  (cost=5797.41..5797.41 rows=19218 width=48) (actual time=229.423..229.427 rows=19998.00 loops=1)
               Buckets: 32768  Batches: 1  Memory Usage: 1504kB
               Buffers: shared hit=1865
               ->  Subquery Scan on o  (cost=5365.00..5797.41 rows=19218 width=48) (actual time=206.745..222.829 rows=19998.00 loops=1)
                     Buffers: shared hit=1865
                     ->  HashAggregate  (cost=5365.00..5605.23 rows=19218 width=48) (actual time=206.742..219.926 rows=19998.00 loops=1)
                           Group Key: orders.customer_id
                           Batches: 1  Memory Usage: 7953kB
                           Buffers: shared hit=1865
                           ->  Seq Scan on orders  (cost=0.00..3865.00 rows=200000 width=14) (actual time=0.028..37.484 rows=200000.00 loops=1)
                                 Buffers: shared hit=1865
 Planning:
   Buffers: shared hit=239
 Planning Time: 18.904 ms
 Execution Time: 271.666 ms
(24 rows)
```

### 24_parameter_pending.txt

```text
QUERY PLAN                                                                  
---------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=5870.76..5970.71 rows=39980 width=39) (actual time=65.423..74.788 rows=39978.00 loops=1)
   Sort Key: created_at
   Sort Method: quicksort  Memory: 3416kB
   Buffers: shared hit=1827
   ->  Bitmap Heap Scan on orders  (cost=450.14..2814.89 rows=39980 width=39) (actual time=3.958..32.935 rows=39978.00 loops=1)
         Recheck Cond: (status = 'pending'::text)
         Heap Blocks: exact=1788
         Buffers: shared hit=1824
         ->  Bitmap Index Scan on idx_orders_status  (cost=0.00..440.14 rows=39980 width=0) (actual time=3.335..3.336 rows=39978.00 loops=1)
               Index Cond: (status = 'pending'::text)
               Index Searches: 1
               Buffers: shared hit=36
 Planning:
   Buffers: shared hit=151
 Planning Time: 13.918 ms
 Execution Time: 79.759 ms
(16 rows)
```

### 24_parameter_delivered.txt

```text
QUERY PLAN                                                                  
---------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=5914.41..6015.41 rows=40400 width=39) (actual time=67.547..80.306 rows=40227.00 loops=1)
   Sort Key: created_at
   Sort Method: quicksort  Memory: 3630kB
   Buffers: shared hit=1827
   ->  Bitmap Heap Scan on orders  (cost=453.40..2823.39 rows=40400 width=39) (actual time=4.074..32.627 rows=40227.00 loops=1)
         Recheck Cond: (status = 'delivered'::text)
         Heap Blocks: exact=1788
         Buffers: shared hit=1824
         ->  Bitmap Index Scan on idx_orders_status  (cost=0.00..443.30 rows=40400 width=0) (actual time=3.418..3.418 rows=40227.00 loops=1)
               Index Cond: (status = 'delivered'::text)
               Index Searches: 1
               Buffers: shared hit=36
 Planning:
   Buffers: shared hit=151
 Planning Time: 13.493 ms
 Execution Time: 86.085 ms
(16 rows)
```

### 24_parameter_cancelled.txt

```text
QUERY PLAN                                                                  
---------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=5863.80..5963.58 rows=39913 width=39) (actual time=50.130..55.901 rows=40209.00 loops=1)
   Sort Key: created_at
   Sort Method: quicksort  Memory: 3629kB
   Buffers: shared hit=1827
   ->  Bitmap Heap Scan on orders  (cost=449.62..2813.53 rows=39913 width=39) (actual time=5.919..29.431 rows=40209.00 loops=1)
         Recheck Cond: (status = 'cancelled'::text)
         Heap Blocks: exact=1788
         Buffers: shared hit=1824
         ->  Bitmap Index Scan on idx_orders_status  (cost=0.00..439.64 rows=39913 width=0) (actual time=4.986..4.986 rows=40209.00 loops=1)
               Index Cond: (status = 'cancelled'::text)
               Index Searches: 1
               Buffers: shared hit=36
 Planning:
   Buffers: shared hit=151
 Planning Time: 18.102 ms
 Execution Time: 58.304 ms
(16 rows)
```


## Дополнительный разбор самостоятельных опытов

Максимальный stddev/mean в исходном чистом снимке №6 — Q1: 0.182550 (Q2:0.178429; Q3:0.119065). Этот агрегат характеризует вариацию выполненных вызовов, но сам не устанавливает причину.

Гипотезы прогрева и конкуренции дополнительно проверены после №10 на отдельной eshop_v004_error (схема до переименования name, тот же объём и индексы/безопасность соответствующего сохранённого этапа). Это проверка гипотез, а не замена первичных метрик №6: в этой копии уже есть TLS/pgAudit и encrypted-колонка. Дисковый кэш всей машины не сбрасывался.

|Условие|Execution Time, ms|Первый Buffers|
|---|---:|---|
|Последовательный 1|627.804|Buffers: shared hit=2344, temp read=38 written=107|
|Последовательный 2|711.257|Buffers: shared hit=2344, temp read=38 written=107|
|Последовательный 3|543.137|Buffers: shared hit=2344, temp read=38 written=107|
|Три конкурирующих SQL-сеанса 1|456.593|Buffers: shared hit=2344, temp read=38 written=107|
|Три конкурирующих SQL-сеанса 2|459.971|Buffers: shared hit=2344, temp read=38 written=107|
|Три конкурирующих SQL-сеанса 3|471.839|Buffers: shared hit=2344, temp read=38 written=107|

Первый и повторные вызовы позволяют сравнить warm-cache поведение по hit/read; прогрев не объявляется единственной причиной. Три SQL-запуска выполнены параллельно из отдельных потоков. Дополнительный монитор active-счётчика не подтвердил их одновременное число: psql отверг интервал \watch 0.1. Этот неудачный монитор не используется как доказательство; сохранены сами планы трёх запусков. У самого Q1 нет параметра $1, поэтому разные значения $1 не могут объяснять его исходную вариацию; для нормализованного Q2 сопоставлены pending/delivered/cancelled (24_parameter_*), планы/селективность различаются.

|work_mem|Batches в Hash-узлах|Execution Time, ms|
|---|---|---:|
|По умолчанию|1,1|305.661|
|64kB|1,1|281.566|

|FK-триггер|Фактическая строка плана|
|---|---|
|Без idx_order_items_order|Trigger for constraint order_items_order_id_fkey: time=94.916 calls=1|
|С idx_order_items_order|Trigger for constraint order_items_order_id_fkey: time=0.723 calls=1|

Сравнение estimate/actual для узлов до индексов (факт по одному циклу и loops приведены явно):

|Узел|Estimate rows/cycle|Actual rows/cycle|loops|Actual total|
|---|---:|---:|---:|---:|
|  Parallel Seq Scan on order_items oi|250000|200000.00|3|600000.0|
|  Parallel Seq Scan on orders o|5098|4062.00|2|8124.0|
|  Seq Scan on customers c|1007|1007.00|3|3021.0|


### Почему в исходном 64kB-опыте Batches остался 1

Планировщик изменил порядок соединений: хешировал меньший отфильтрованный набор. При стандартном hash_mem_multiplier=2 хеш около 72kB помещался в эффективный лимит 128kB, поэтому исходный `12_workmem_64k.txt` показывает Batches=1. Сам по себе малый work_mem не гарантирует spill каждого Hash-узла. Время 281.566ms против 305.661ms не доказывает полезность уменьшения памяти: изменились план и кэш.

Чтобы отдельно воспроизвести многопартийный Hash, на сохранённой учебной копии выполнен дополнительный сеансовый контроль: work_mem=64kB **и hash_mem_multiplier=1**, Index/Bitmap Scan временно выключены для имитации отсутствия индексов. Это дополнительная явно отмеченная адаптация опыта, а не незаметная замена исходного задания. Все SET сброшены; основная eshop не изменялась. Batches: 1,2. [Полный план](evidence/hypothesis_hash_multiplier_1.txt).
