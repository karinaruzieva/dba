# ERD по фактическому каталогу eshop

Типы и nullable зафиксированы в комментариях полей; отсутствие строк в дочерней таблице разрешено. Служебная история Flyway описана отдельно в catalog.json.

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
