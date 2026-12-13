--
-- PostgreSQL database dump
--

\restrict MU5PdU64ekSH3IVSr4zCbzrDnjkzyngzLOypAg3wvAKehchPJhFQHrtFgrescD5

-- Dumped from database version 18.7
-- Dumped by pg_dump version 18.7

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: audit_log; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.audit_log (id, action, created_at) FROM stdin;
\.


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customers (id, name, email, phone, region, created_at) FROM stdin;
1	Анна Петрова	anna@example.com	+7-900-111-22-33	MSK	2026-12-07 21:12:24.057487+03
2	Игорь Сидоров	igor@example.com	+7-900-222-33-44	SPB	2026-12-07 21:12:24.057487+03
3	Мария Козлова	maria@example.com	+7-900-333-44-55	MSK	2026-12-07 21:12:24.057487+03
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.orders (id, customer_id, status, total_amount, created_at) FROM stdin;
1	1	delivered	91298.00	2026-12-07 21:12:24.071648+03
2	2	pending	1299.00	2026-12-07 21:12:24.071648+03
3	3	processing	3499.00	2026-12-07 21:12:24.071648+03
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.products (id, name, description, price, stock_qty, created_at) FROM stdin;
1	Ноутбук	\N	89999.00	15	2026-12-07 21:12:24.066951+03
2	Мышь	\N	1299.00	200	2026-12-07 21:12:24.066951+03
3	Клавиатура	\N	3499.00	100	2026-12-07 21:12:24.066951+03
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_items (id, order_id, product_id, quantity, unit_price) FROM stdin;
1	1	1	1	89999.00
2	1	2	1	1299.00
3	2	2	1	1299.00
4	3	3	1	3499.00
\.


--
-- Data for Name: price_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_history (id, product_id, old_price, changed_at) FROM stdin;
\.


--
-- Name: audit_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.audit_log_id_seq', 1, false);


--
-- Name: customers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customers_id_seq', 3, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_items_id_seq', 4, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.orders_id_seq', 3, true);


--
-- Name: price_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.price_history_id_seq', 1, false);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.products_id_seq', 3, true);


--
-- PostgreSQL database dump complete
--

\unrestrict MU5PdU64ekSH3IVSr4zCbzrDnjkzyngzLOypAg3wvAKehchPJhFQHrtFgrescD5

