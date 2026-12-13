-- Покупатели
-- region: в идеале — FK на справочник regions. Для учебного проекта храним текстовый код
-- ('MSK', 'SPB' и т.п.) — это упрощение, которое нарушает 3НФ, но снижает сложность схемы.
-- В production замените на: region_id BIGINT NOT NULL REFERENCES regions(id).
CREATE TABLE customers (
    id         BIGSERIAL PRIMARY KEY,
    name       TEXT NOT NULL,
    email      TEXT NOT NULL UNIQUE,
    phone      TEXT,
    region     TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Товары
CREATE TABLE products (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT NOT NULL,
    description TEXT,
    price       NUMERIC(10,2) NOT NULL CHECK (price > 0),
    stock_qty   INTEGER NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    created_at  TIMESTAMPTZ DEFAULT now()
);

-- Заказы
-- total_amount — намеренная денормализация: поле можно вычислить из order_items,
-- но хранится отдельно для быстрого чтения без JOIN (кэшированное значение).
-- Ценой — необходимость синхронизировать значение при каждом изменении позиций.
CREATE TABLE orders (
    id           BIGSERIAL PRIMARY KEY,
    customer_id  BIGINT NOT NULL REFERENCES customers(id),
    status       TEXT NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending','processing','shipped','delivered','cancelled')),
    total_amount NUMERIC(12,2) NOT NULL DEFAULT 0,
    created_at   TIMESTAMPTZ DEFAULT now()
);

-- Позиции заказа
CREATE TABLE order_items (
    id         BIGSERIAL PRIMARY KEY,
    order_id   BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products(id),
    quantity   INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price > 0)
);

INSERT INTO customers (name, email, phone, region) VALUES
    ('Анна Петрова',   'anna@example.com',  '+7-900-111-22-33', 'MSK'),
    ('Игорь Сидоров',  'igor@example.com',  '+7-900-222-33-44', 'SPB'),
    ('Мария Козлова',  'maria@example.com', '+7-900-333-44-55', 'MSK');

INSERT INTO products (name, price, stock_qty) VALUES
    ('Ноутбук',   89999.00, 15),
    ('Мышь',       1299.00, 200),
    ('Клавиатура', 3499.00, 100);

INSERT INTO orders (customer_id, status, total_amount) VALUES
    (1, 'delivered', 91298.00),
    (2, 'pending',    1299.00),
    (3, 'processing', 3499.00);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 1, 89999.00),
    (1, 2, 1,  1299.00),
    (2, 2, 1,  1299.00),
    (3, 3, 1,  3499.00);
