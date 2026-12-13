-- Read-only guard for the selected future deployment target.
DO $guard$
BEGIN
 IF current_database() <> 'review_v003_ruzieva_20261209' OR inet_server_port() <> 55432 OR current_schema() <> 'public' THEN
   RAISE EXCEPTION 'Wrong target for V003 plan';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM flyway_schema_history WHERE version='1' AND type='BASELINE' AND success)
 OR NOT EXISTS(SELECT 1 FROM flyway_schema_history WHERE version='002' AND success)
 OR EXISTS(SELECT 1 FROM flyway_schema_history WHERE version='003' OR NOT success)
 OR to_regclass('public.promo_codes') IS NOT NULL
 OR EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='orders' AND column_name='promo_code_id') THEN
   RAISE EXCEPTION 'Expected successful BASELINE 1 / V002 and unapplied V003';
 END IF;
END $guard$;
SELECT clock_timestamp(),inet_server_addr(),inet_server_port(),current_database(),current_schema(),current_user;
SELECT version,type,script,success FROM flyway_schema_history ORDER BY installed_rank;
