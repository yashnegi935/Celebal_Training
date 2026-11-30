DROP SCHEMA IF EXISTS cle_lab CASCADE;
CREATE SCHEMA cle_lab;
SET search_path TO cle_lab, public;

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    source_customer_id VARCHAR(50),
    full_name VARCHAR(100),
    email VARCHAR(100),
    city VARCHAR(100),
    state_code VARCHAR(10),
    updated_at TIMESTAMP
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    sku VARCHAR(50) NOT NULL,
    product_name VARCHAR(100),
    category VARCHAR(50),
    unit_price NUMERIC(10,2)
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    source_order_id VARCHAR(50) NOT NULL,
    customer_id INTEGER REFERENCES customers(customer_id),
    order_date DATE,
    raw_order_date VARCHAR(50),
    order_status VARCHAR(50),
    loaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_updated_at TIMESTAMP
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER REFERENCES products(product_id),
    quantity INTEGER,
    unit_price NUMERIC(10,2)
);

CREATE OR REPLACE VIEW v_order_line_analytics AS
SELECT
    o.order_id,
    o.source_order_id,
    o.order_date,
    o.order_status,
    o.customer_id,
    c.full_name AS customer_name,
    c.email,
    oi.order_item_id,
    oi.product_id,
    p.product_name,
    p.category,
    oi.quantity,
    oi.unit_price,
    CAST(oi.quantity * oi.unit_price AS NUMERIC(12,2)) AS line_revenue
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
LEFT JOIN products p ON p.product_id = oi.product_id
WHERE o.order_date IS NOT NULL;
