SET search_path TO cle_lab, public;

SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;

SELECT
    COUNT(*) AS customer_rows,
    COUNT(*) FILTER (WHERE email IS NULL OR btrim(email) = '') AS missing_email,
    COUNT(*) FILTER (WHERE city IS NULL OR btrim(city) = '') AS missing_city
FROM customers;

SELECT source_customer_id, COUNT(*) AS row_count
FROM customers
WHERE source_customer_id IS NOT NULL
GROUP BY source_customer_id HAVING COUNT(*) > 1;

SELECT lower(btrim(email)) AS normalized_email, COUNT(*) AS row_count
FROM customers
WHERE email IS NOT NULL
GROUP BY lower(btrim(email)) HAVING COUNT(*) > 1;

SELECT source_order_id, COUNT(*) AS row_count
FROM orders
GROUP BY source_order_id HAVING COUNT(*) > 1;

SELECT order_id, source_order_id, raw_order_date, order_date
FROM orders
WHERE order_date IS NULL;

SELECT order_item_id, order_id, product_id, quantity, unit_price
FROM order_items
WHERE quantity IS NULL OR quantity <= 0 OR unit_price IS NULL OR unit_price < 0;

SELECT order_id, source_order_id, order_date, source_updated_at, loaded_at,
       loaded_at::date - source_updated_at::date AS arrival_lag_days
FROM orders
WHERE source_updated_at IS NOT NULL
  AND loaded_at::date > source_updated_at::date + 1
ORDER BY loaded_at;

SELECT MIN(order_date) AS min_order_date, MAX(order_date) AS max_order_date
FROM orders
WHERE order_date IS NOT NULL;

SELECT COUNT(DISTINCT customer_id) AS distinct_customers, COUNT(DISTINCT product_id) AS distinct_products
FROM order_items;

SELECT oi.order_item_id, oi.order_id, oi.product_id
FROM order_items oi
LEFT JOIN orders o ON o.order_id = oi.order_id
LEFT JOIN products p ON p.product_id = oi.product_id
WHERE o.order_id IS NULL OR p.product_id IS NULL;

SELECT order_date, SUM(line_revenue)::NUMERIC(12,2) AS daily_revenue
FROM v_order_line_analytics
WHERE order_status NOT IN ('cancelled', 'returned')
  AND quantity > 0
GROUP BY order_date
ORDER BY order_date;

SELECT product_id, product_name, SUM(quantity) AS units_sold,
       SUM(line_revenue)::NUMERIC(12,2) AS revenue
FROM v_order_line_analytics
WHERE order_status NOT IN ('cancelled', 'returned')
  AND quantity > 0
GROUP BY product_id, product_name
ORDER BY revenue DESC, product_id
LIMIT 5;

SELECT customer_id, customer_name, COUNT(DISTINCT order_id) AS order_count,
       SUM(line_revenue)::NUMERIC(12,2) AS valid_line_revenue
FROM v_order_line_analytics
WHERE order_status NOT IN ('cancelled', 'returned')
  AND quantity > 0
GROUP BY customer_id, customer_name
HAVING COUNT(DISTINCT order_id) > 1
ORDER BY order_count DESC, customer_id;

SELECT order_status, COUNT(*) AS order_count,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders
FROM orders
GROUP BY order_status
ORDER BY order_count DESC, order_status;

WITH order_totals AS (
    SELECT order_id, SUM(line_revenue)::NUMERIC(12,2) AS order_revenue
    FROM v_order_line_analytics
    WHERE order_status NOT IN ('cancelled', 'returned')
      AND quantity > 0
    GROUP BY order_id
)
SELECT ROUND(AVG(order_revenue), 2) AS average_order_value,
       COUNT(*) AS qualifying_orders
FROM order_totals;

SELECT TO_CHAR(order_date, 'YYYY-MM') AS sales_month,
       COUNT(DISTINCT order_id) AS total_orders,
       SUM(line_revenue)::NUMERIC(12,2) AS monthly_revenue
FROM v_order_line_analytics
WHERE order_status NOT IN ('cancelled', 'returned')
  AND quantity > 0
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY sales_month;

SELECT category,
       SUM(quantity) AS total_units_sold,
       SUM(line_revenue)::NUMERIC(12,2) AS category_revenue
FROM v_order_line_analytics
WHERE order_status NOT IN ('cancelled', 'returned')
  AND quantity > 0
GROUP BY category
ORDER BY category_revenue DESC;

WITH product_sales AS (
    SELECT category, product_id, product_name,
           SUM(line_revenue)::NUMERIC(12,2) AS revenue
    FROM v_order_line_analytics
    WHERE order_status NOT IN ('cancelled', 'returned')
      AND quantity > 0
    GROUP BY category, product_id, product_name
)
SELECT category, product_name, revenue,
       RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM product_sales
ORDER BY category, category_rank, product_name;

WITH daily_sales AS (
    SELECT order_date, SUM(line_revenue)::NUMERIC(12,2) AS day_revenue
    FROM v_order_line_analytics
    WHERE order_status NOT IN ('cancelled', 'returned')
      AND quantity > 0
    GROUP BY order_date
)
SELECT order_date, day_revenue,
       SUM(day_revenue) OVER (ORDER BY order_date) AS cumulative_revenue
FROM daily_sales
ORDER BY order_date;

WITH customer_orders AS (
    SELECT DISTINCT customer_id, order_id, order_date
    FROM v_order_line_analytics
    WHERE order_status NOT IN ('cancelled', 'returned')
)
SELECT customer_id, order_id, order_date,
       ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS order_sequence,
       LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS previous_order_date
FROM customer_orders
ORDER BY customer_id, order_date, order_id;

SELECT * FROM v_order_line_analytics
ORDER BY order_date, order_id, order_item_id
LIMIT 12;
