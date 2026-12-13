# ERD по фактическому каталогу chinook

Типы и nullable зафиксированы в комментариях полей; отсутствие строк в дочерней таблице разрешено.

```mermaid
erDiagram
    album {
        integer album_id PK "integer; NOT NULL"
        varchar title "character varying(160); NOT NULL"
        integer artist_id FK "integer; NOT NULL"
    }
    artist {
        integer artist_id PK "integer; NOT NULL"
        varchar name "character varying(120); NULL"
    }
    customer {
        integer customer_id PK "integer; NOT NULL"
        varchar first_name "character varying(40); NOT NULL"
        varchar last_name "character varying(20); NOT NULL"
        varchar company "character varying(80); NULL"
        varchar address "character varying(70); NULL"
        varchar city "character varying(40); NULL"
        varchar state "character varying(40); NULL"
        varchar country "character varying(40); NULL"
        varchar postal_code "character varying(10); NULL"
        varchar phone "character varying(24); NULL"
        varchar fax "character varying(24); NULL"
        varchar email "character varying(60); NOT NULL"
        integer support_rep_id FK "integer; NULL"
    }
    employee {
        integer employee_id PK "integer; NOT NULL"
        varchar last_name "character varying(20); NOT NULL"
        varchar first_name "character varying(20); NOT NULL"
        varchar title "character varying(30); NULL"
        integer reports_to FK "integer; NULL"
        timestamp birth_date "timestamp without time zone; NULL"
        timestamp hire_date "timestamp without time zone; NULL"
        varchar address "character varying(70); NULL"
        varchar city "character varying(40); NULL"
        varchar state "character varying(40); NULL"
        varchar country "character varying(40); NULL"
        varchar postal_code "character varying(10); NULL"
        varchar phone "character varying(24); NULL"
        varchar fax "character varying(24); NULL"
        varchar email "character varying(60); NULL"
    }
    genre {
        integer genre_id PK "integer; NOT NULL"
        varchar name "character varying(120); NULL"
    }
    invoice {
        integer invoice_id PK "integer; NOT NULL"
        integer customer_id FK "integer; NOT NULL"
        timestamp invoice_date "timestamp without time zone; NOT NULL"
        varchar billing_address "character varying(70); NULL"
        varchar billing_city "character varying(40); NULL"
        varchar billing_state "character varying(40); NULL"
        varchar billing_country "character varying(40); NULL"
        varchar billing_postal_code "character varying(10); NULL"
        numeric total "numeric(10,2); NOT NULL"
    }
    invoice_line {
        integer invoice_line_id PK "integer; NOT NULL"
        integer invoice_id FK "integer; NOT NULL"
        integer track_id FK "integer; NOT NULL"
        numeric unit_price "numeric(10,2); NOT NULL"
        integer quantity "integer; NOT NULL"
    }
    media_type {
        integer media_type_id PK "integer; NOT NULL"
        varchar name "character varying(120); NULL"
    }
    playlist {
        integer playlist_id PK "integer; NOT NULL"
        varchar name "character varying(120); NULL"
    }
    playlist_track {
        integer playlist_id PK,FK "integer; NOT NULL"
        integer track_id PK,FK "integer; NOT NULL"
    }
    track {
        integer track_id PK "integer; NOT NULL"
        varchar name "character varying(200); NOT NULL"
        integer album_id FK "integer; NULL"
        integer media_type_id FK "integer; NOT NULL"
        integer genre_id FK "integer; NULL"
        varchar composer "character varying(220); NULL"
        integer milliseconds "integer; NOT NULL"
        integer bytes "integer; NULL"
        numeric unit_price "numeric(10,2); NOT NULL"
    }
    artist ||--o{ album : "album_artist_id_fkey"
    employee |o--o{ customer : "customer_support_rep_id_fkey"
    employee |o--o{ employee : "employee_reports_to_fkey"
    customer ||--o{ invoice : "invoice_customer_id_fkey"
    invoice ||--o{ invoice_line : "invoice_line_invoice_id_fkey"
    track ||--o{ invoice_line : "invoice_line_track_id_fkey"
    playlist ||--o{ playlist_track : "playlist_track_playlist_id_fkey"
    track ||--o{ playlist_track : "playlist_track_track_id_fkey"
    album |o--o{ track : "track_album_id_fkey"
    genre |o--o{ track : "track_genre_id_fkey"
    media_type ||--o{ track : "track_media_type_id_fkey"
```
