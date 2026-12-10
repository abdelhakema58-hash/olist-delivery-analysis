-- Olist: create 7 tables and load the CSV files
-- Put the extracted CSV files in C:\olist\ before running.

SET GLOBAL local_infile = 1;
USE olist;

DROP TABLE IF EXISTS orders, reviews, customers, order_items, sellers, products, category_translation;

CREATE TABLE orders (
  order_id CHAR(32), customer_id CHAR(32), order_status VARCHAR(20),
  order_purchase_timestamp DATETIME, order_approved_at DATETIME,
  order_delivered_carrier_date DATETIME, order_delivered_customer_date DATETIME,
  order_estimated_delivery_date DATETIME,
  INDEX (order_id), INDEX (customer_id)
);

CREATE TABLE reviews (
  review_id CHAR(32), order_id CHAR(32), review_score TINYINT,
  review_comment_title TEXT, review_comment_message TEXT,
  review_creation_date DATETIME, review_answer_timestamp DATETIME,
  INDEX (order_id)
);

CREATE TABLE customers (
  customer_id CHAR(32), customer_unique_id CHAR(32), customer_zip_code_prefix VARCHAR(10),
  customer_city VARCHAR(100), customer_state CHAR(2),
  INDEX (customer_id), INDEX (customer_unique_id)
);

CREATE TABLE order_items (
  order_id CHAR(32), order_item_id INT, product_id CHAR(32), seller_id CHAR(32),
  shipping_limit_date DATETIME, price DECIMAL(10,2), freight_value DECIMAL(10,2),
  INDEX (order_id), INDEX (product_id), INDEX (seller_id)
);

CREATE TABLE sellers (
  seller_id CHAR(32), seller_zip_code_prefix VARCHAR(10),
  seller_city VARCHAR(100), seller_state CHAR(2),
  INDEX (seller_id)
);

CREATE TABLE products (
  product_id CHAR(32), product_category_name VARCHAR(100),
  product_name_length INT, product_description_length INT, product_photos_qty INT,
  product_weight_g INT, product_length_cm INT, product_height_cm INT, product_width_cm INT,
  INDEX (product_id)
);

CREATE TABLE category_translation (
  product_category_name VARCHAR(100), product_category_name_english VARCHAR(100)
);

LOAD DATA LOCAL INFILE 'C:/olist/olist_orders_dataset.csv'
INTO TABLE orders CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, customer_id, order_status, @c1, @c2, @c3, @c4, @c5)
SET order_purchase_timestamp = NULLIF(@c1, ''),
    order_approved_at = NULLIF(@c2, ''),
    order_delivered_carrier_date = NULLIF(@c3, ''),
    order_delivered_customer_date = NULLIF(@c4, ''),
    order_estimated_delivery_date = NULLIF(TRIM(TRAILING '\r' FROM @c5), '');

LOAD DATA LOCAL INFILE 'C:/olist/olist_order_reviews_dataset.csv'
INTO TABLE reviews CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(review_id, order_id, review_score, @title, @msg, review_creation_date, @answer)
SET review_comment_title = NULLIF(@title, ''),
    review_comment_message = NULLIF(@msg, ''),
    review_answer_timestamp = NULLIF(TRIM(TRAILING '\r' FROM @answer), '');

LOAD DATA LOCAL INFILE 'C:/olist/olist_customers_dataset.csv'
INTO TABLE customers CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, @state)
SET customer_state = TRIM(TRAILING '\r' FROM @state);

LOAD DATA LOCAL INFILE 'C:/olist/olist_order_items_dataset.csv'
INTO TABLE order_items CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, @freight)
SET freight_value = NULLIF(TRIM(TRAILING '\r' FROM @freight), '');

LOAD DATA LOCAL INFILE 'C:/olist/olist_sellers_dataset.csv'
INTO TABLE sellers CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(seller_id, seller_zip_code_prefix, seller_city, @state)
SET seller_state = TRIM(TRAILING '\r' FROM @state);

LOAD DATA LOCAL INFILE 'C:/olist/olist_products_dataset.csv'
INTO TABLE products CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(product_id, @cat, @c1, @c2, @c3, @c4, @c5, @c6, @c7)
SET product_category_name = NULLIF(@cat, ''),
    product_name_length = NULLIF(@c1, ''),
    product_description_length = NULLIF(@c2, ''),
    product_photos_qty = NULLIF(@c3, ''),
    product_weight_g = NULLIF(@c4, ''),
    product_length_cm = NULLIF(@c5, ''),
    product_height_cm = NULLIF(@c6, ''),
    product_width_cm = NULLIF(TRIM(TRAILING '\r' FROM @c7), '');

LOAD DATA LOCAL INFILE 'C:/olist/product_category_name_translation.csv'
INTO TABLE category_translation CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(product_category_name, @english)
SET product_category_name_english = TRIM(TRAILING '\r' FROM @english);

-- Check row counts
SELECT 'orders' AS table_name, COUNT(*) AS loaded, 99441 AS expected FROM orders
UNION ALL SELECT 'reviews', COUNT(*), 99224 FROM reviews
UNION ALL SELECT 'customers', COUNT(*), 99441 FROM customers
UNION ALL SELECT 'order_items', COUNT(*), 112650 FROM order_items
UNION ALL SELECT 'sellers', COUNT(*), 3095 FROM sellers
UNION ALL SELECT 'products', COUNT(*), 32951 FROM products
UNION ALL SELECT 'category_translation', COUNT(*), 71 FROM category_translation;
