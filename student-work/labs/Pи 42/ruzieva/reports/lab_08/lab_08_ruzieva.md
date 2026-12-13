# Лабораторная работа №8 — pgAudit, TLS и pgcrypto

**Студент:** Рузиева Карина Андреевна  
**Группа:** ПИ 4-2  
**Дата выполнения:** 07.12.2026 (Europe/Moscow)

**Источник:** [полное задание](../../source/labs/lab_08/lab_08.md).

## Выполненная конфигурация

Пакет pgAudit из архива прочитан целиком и проверен статически (PE x64, 18.0, SHA256). Пользователь сообщил разрешение преподавателя. Уже установленная DLL совпала с приложенной; системные файлы не перезаписывались. До preload созданы копия БД и конфигов. Реальный запуск и CREATE EXTENSION подтвердили работоспособность на PostgreSQL 18.7 именно этого стенда; статический hash не выдаётся за гарантию безопасности.

Сохранён pg_stat_statements. Во время настройки ALTER SYSTEM первоначально сериализовал список как одно имя библиотеки с запятой; сервер не запустился. На остановленном выделенном экземпляре исправлена только эта строка и применён список из двух SQL-значений; успешный запуск/SHOW и дальнейший аудит зафиксированы. Этот технический сбой сохранён в логах, а не выдан за ожидаемый учебный отрицательный тест.

Расширение создано до включения pgaudit.log=write,ddl,role. Применены log_catalog=off, log_relation=on, log_statement_once=off. Выполнены INSERT/UPDATE/DELETE и CREATE/DROP, найдены реальные AUDIT. eshop_auditor получает SELECT customers/orders; OBJECT READ дополнительно регистрирует чтение аналитика, SESSION DDL продолжает работать и на другой таблице.

## TLS

Создан отдельный самоподписанный сертификат/ключ localhost с SAN localhost/127.0.0.1. Права server.key выданы фактической учётной записи скрытого postgres-процесса; служба NetworkService этим экземпляром не используется. ssl/ssl_cert_file/ssl_key_file имеют фактический context=sighup в pg_settings и применились reload; требование методички об обязательном postmaster-контексте оказалось технически неточным для установленной версии. [Официальная документация PostgreSQL 18](https://www.postgresql.org/docs/18/ssl-tcp.html) и `12_actual_settings.txt` подтверждают способ применения.

Правила hostssl и hostnossl reject для app_backend стоят выше общих host. Под sslmode=require pg_stat_ssl показывает true; sslmode=disable получил именно отказ HBA. Для пулера добавлен server_tls_sslmode=require, переподключение и COUNT проверены после включения запрета. Самоподписанный сертификат и require шифруют канал, но сами по себе не дают полноценную проверку идентичности сервера как verify-full с доверенным CA.

## pgcrypto и итог

Подготовлены 20000 синтетических телефонов, phone_encrypted BYTEA заполнен, до маскирования проверено совпадение расшифровки для всех 20000. После phone='***' аналитик MSK видит маску и байты. Использован открыто приведённый в курсе учебный ключ; это учебный опыт, не защищённое production-хранение ключей.

[ib_checklist.md](ib_checklist.md) содержит самостоятельные ответы и честные организационные статусы. [AUDIT-строки](evidence/20_audit_excerpt.txt), [TLS разрешён](evidence/13_tls_positive.txt), [TLS disable отвергнут](evidence/14_tls_rejected.txt), [расшифровка](evidence/17_decryption.txt).


## Чек-лист первичного задания

- [x] `pgaudit` установлен; строки с `AUDIT` появляются в логе после INSERT/DDL.
- [x] `ssl = on`; `pg_stat_ssl` показывает `ssl = true` для текущего соединения.
- [x] `pgcrypto` установлен; `phone_encrypted` заполнен зашифрованными значениями.
- [x] Расшифровка работает: `pgp_sym_decrypt` возвращает исходный телефон.
- [x] `ib_checklist.md` заполнен.

## Доказательства запуска

- [01_prechange_backup.log](evidence/01_prechange_backup.log)
- [02_package_check.txt](evidence/02_package_check.txt)
- [03_restart.log](evidence/03_restart.log)
- [03_restart_recovered.txt](evidence/03_restart_recovered.txt)
- [04_extension.txt](evidence/04_extension.txt)
- [05_audit_settings.txt](evidence/05_audit_settings.txt)
- [06_audit_actions.txt](evidence/06_audit_actions.txt)
- [07_object_audit.txt](evidence/07_object_audit.txt)
- [08_scope_test.txt](evidence/08_scope_test.txt)
- [09_certificate.log](evidence/09_certificate.log)
- [10_key_acl.txt](evidence/10_key_acl.txt)
- [11_tls_config.txt](evidence/11_tls_config.txt)
- [12_actual_settings.txt](evidence/12_actual_settings.txt)
- [13_tls_positive.txt](evidence/13_tls_positive.txt)
- [14_tls_rejected.txt](evidence/14_tls_rejected.txt)
- [15_pool_tls.txt](evidence/15_pool_tls.txt)
- [16_pgcrypto.txt](evidence/16_pgcrypto.txt)
- [17_decryption.txt](evidence/17_decryption.txt)
- [18_analyst_mask.txt](evidence/18_analyst_mask.txt)
- [19_analyst_select.txt](evidence/19_analyst_select.txt)
- [20_audit_excerpt.txt](evidence/20_audit_excerpt.txt)
- [pool_reconnect.txt](evidence/pool_reconnect.txt)
- [pool_reload;.txt](evidence/pool_reload;.txt)
