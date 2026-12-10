-- Olist delivery delay analysis (MySQL 8.0)
-- Run olist_load.sql first.
-- "Late" = delivered on a later date than the estimated delivery date.

USE olist;

-- 1. Do late deliveries affect review scores?
SELECT
  CASE WHEN DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date)
       THEN 'Late' ELSE 'On time' END AS delivery_status,
  COUNT(DISTINCT o.order_id) AS orders,
  ROUND(AVG(r.review_score), 2) AS avg_score
FROM orders o
JOIN reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;

-- 2. Which customer states have the most delays? (states with 100+ orders)
SELECT
  c.customer_state,
  COUNT(*) AS orders,
  ROUND(100 * AVG(DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date)), 1) AS late_pct
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*) >= 100
ORDER BY late_pct DESC;

-- 3. How does the late rate change month by month? (months with 100+ orders)
WITH monthly AS (
  SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(*) AS orders,
    ROUND(100 * AVG(DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)), 1) AS late_pct
  FROM orders
  WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
  GROUP BY order_month
)
SELECT
  order_month, orders, late_pct,
  ROUND(late_pct - LAG(late_pct) OVER (ORDER BY order_month), 1) AS change_vs_prev
FROM monthly
WHERE orders >= 100
ORDER BY order_month;

-- 4. Which product categories are late most often? (categories with 500+ orders)
WITH order_category AS (
  SELECT DISTINCT
    o.order_id,
    t.product_category_name_english AS category,
    DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date) AS is_late
  FROM orders o
  JOIN order_items i ON i.order_id = o.order_id
  JOIN products p ON p.product_id = i.product_id
  JOIN category_translation t ON t.product_category_name = p.product_category_name
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
  category,
  COUNT(*) AS orders,
  ROUND(100 * AVG(is_late), 1) AS late_pct,
  RANK() OVER (ORDER BY AVG(is_late) DESC) AS late_rank
FROM order_category
GROUP BY category
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC
LIMIT 10;

-- 5. Data quality checks
SELECT 'delivered orders without delivery date' AS check_name, COUNT(*) AS issues
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NULL
UNION ALL
SELECT 'delivered before purchase date', COUNT(*)
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp
UNION ALL
SELECT 'orders without items', COUNT(*)
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.order_id = o.order_id)
UNION ALL
SELECT 'orders without review', COUNT(*)
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM reviews r WHERE r.order_id = o.order_id)
UNION ALL
SELECT 'orders with more than one review', COUNT(*)
FROM (SELECT order_id FROM reviews GROUP BY order_id HAVING COUNT(*) > 1) AS d
UNION ALL
SELECT 'products without category', COUNT(*)
FROM products
WHERE product_category_name IS NULL;

-- 6. Reporting view: one row per delivered order
CREATE OR REPLACE VIEW v_delivery AS
SELECT
  o.order_id,
  c.customer_state,
  o.order_purchase_timestamp,
  DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS delay_days,
  DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date) AS is_late,
  r.review_score
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN (
  SELECT order_id, AVG(review_score) AS review_score
  FROM reviews
  GROUP BY order_id
) r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
