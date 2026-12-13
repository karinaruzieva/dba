# Лабораторная работа №4 — Восстановление и runbook

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_04/lab_04.md).

## Результаты экспериментов

Удалена только order_items, затем выполнен `pg_restore -t order_items`: COUNT=4. Сохранено состояние ограничений после выборочного восстановления: числовое совпадение не доказывает восстановление PK/FK/индексов. Полный restore выполнен в eshop_restore_test: 3 клиента, 3 заказа, 4 позиции.

Зафиксированы safe_point и disaster_time, реально удалены позиции/заказы. Полное восстановление основной eshop выполнено из custom-дампа; восстановлены PK/FK, исходные данные 3/3/3/4. Это логическое восстановление на момент дампа. Настоящий PITR только описан в [failover_runbook.md](failover_runbook.md), как и требует §3.4.

## Самостоятельная часть

В основной eshop добавлены 100 случайных pending-заказов, создан новый custom-дамп, pending удалены и восстановлены отдельно, без повторного COPY всей orders. Затем основная eshop возвращена из исходной копии для №5. Дополнительный drill проведён на отдельной восстановленной копии `eshop_lab04_independent`: custom-дамп восстановлен в staging, оттуда перенесены только pending-заказы и потерянные при ON DELETE CASCADE позиции. Упорядоченные MD5 содержимого orders и order_items и количества до/после совпали. Ранний опыт только с orders не восстанавливал каскадно удалённую позицию; это исправлено и проверено дополнительным drill, а не скрыто заменой логов.

В runbook заполнены четыре письменных ответа, сценарии и честный контактный блок. Контакты не предоставлены; пользователь разрешил указать это явно. Уведомления и smoke отсутствующего приложения — процедуры для будущего применения, не выполненные действия.


## Чек-лист первичного задания

- [x] `order_items` восстановлена выборочно из дампа: COUNT(*) = 4.
- [x] `eshop_restore_test` создана, полное восстановление выполнено, данные совпадают.
- [x] `eshop` возвращена в исходное состояние (3 заказа, 4 позиции, PK/FK на месте).
- [ ] `failover_runbook.md` создан: контактная таблица заполнена, разделы «шаги аналитика» содержат чек-листы. — техническая часть выполнена; контакты не предоставлены по ответу пользователя.
- [x] Контрольные вопросы (4.2) разобраны письменно в разделе «Вопросы аналитика к DBA».
- [x] Таблица сценариев (часть 5) заполнена.

## Доказательства запуска

- [01_selected_restore.log](evidence/01_selected_restore.log)
- [02_full_restore.log](evidence/02_full_restore.log)
- [03_disaster.log](evidence/03_disaster.log)
- [04_logical_recovery.log](evidence/04_logical_recovery.log)
- [05_independent_before.txt](evidence/05_independent_before.txt)
- [06_extra_dump.log](evidence/06_extra_dump.log)
- [07_staging_restore.log](evidence/07_staging_restore.log)
- [08_pending_deleted.txt](evidence/08_pending_deleted.txt)
- [09_pending_restored.txt](evidence/09_pending_restored.txt)
- [10_ready_for_lab05.log](evidence/10_ready_for_lab05.log)
- [11_independent_complete.log](evidence/11_independent_complete.log)
- [12_independent_content_before.txt](evidence/12_independent_content_before.txt)
- [13_independent_deleted.txt](evidence/13_independent_deleted.txt)
- [14_independent_pending_restored.txt](evidence/14_independent_pending_restored.txt)
- [15_independent_content_after.txt](evidence/15_independent_content_after.txt)
- [16_independent_comparison.txt](evidence/16_independent_comparison.txt)
- [17_restore_from_dump.log](evidence/17_restore_from_dump.log)
- [18_dump_recovery_verified.txt](evidence/18_dump_recovery_verified.txt)

## Статус F02 на 09.12.2026

Контакты DBA, разработчика, руководителя и аналитика не предоставлены. По ответу пользователя поля оставлены незаполненными; исключение преподавателя не подтверждено. Технические восстановления проверены, **контактный блок обязательного runbook остаётся открытым**, чекбокс не закрывается.
