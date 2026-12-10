-- Olist data model: primary and foreign keys
-- Run once, after olist_load.sql.

USE olist;

-- A few product categories have no English translation; add them first
INSERT INTO category_translation (product_category_name, product_category_name_english)
SELECT DISTINCT p.product_category_name, p.product_category_name
FROM products p
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;

-- Primary keys
ALTER TABLE customers            ADD PRIMARY KEY (customer_id);
ALTER TABLE orders               ADD PRIMARY KEY (order_id);
ALTER TABLE products             ADD PRIMARY KEY (product_id);
ALTER TABLE sellers              ADD PRIMARY KEY (seller_id);
ALTER TABLE category_translation ADD PRIMARY KEY (product_category_name);
ALTER TABLE order_items          ADD PRIMARY KEY (order_id, order_item_id);
ALTER TABLE reviews              ADD PRIMARY KEY (review_id, order_id);

-- Foreign keys
ALTER TABLE orders
  ADD CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id);

ALTER TABLE reviews
  ADD CONSTRAINT fk_reviews_order FOREIGN KEY (order_id) REFERENCES orders (order_id);

ALTER TABLE order_items
  ADD CONSTRAINT fk_items_order   FOREIGN KEY (order_id)   REFERENCES orders (order_id),
  ADD CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products (product_id),
  ADD CONSTRAINT fk_items_seller  FOREIGN KEY (seller_id)  REFERENCES sellers (seller_id);

ALTER TABLE products
  ADD CONSTRAINT fk_products_category FOREIGN KEY (product_category_name)
  REFERENCES category_translation (product_category_name);
