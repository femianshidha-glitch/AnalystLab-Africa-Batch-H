-- USE maven_fuzzy_factory;
-- SET SESSION sql_mode = '';
-- TRUNCATE TABLE website_sessions;

-- LOAD DATA LOCAL INFILE 'C:/maven_data/website_session_clean.csv'
-- INTO TABLE website_sessions
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n'
-- IGNORE 1 ROWS
-- (website_session_id, @created_at, user_id, is_repeat_session,
--  utm_source, utm_campaign, utm_content, device_type, http_referer)
-- SET created_at = STR_TO_DATE(@created_at, '%m/%d/%Y %H:%i');


-- TRUNCATE TABLE products;
-- LOAD DATA LOCAL INFILE 'C:/maven_data/products_clean.csv'
-- INTO TABLE products
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
-- (product_id, @created_at, product_name)
-- SET created_at = STR_TO_DATE(@created_at, '%m/%d/%Y %H:%i');



-- TRUNCATE TABLE orders_mav;
-- LOAD DATA LOCAL INFILE 'C:/maven_data/orders_mav.csv'
-- INTO TABLE orders_mav
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
-- (order_id, @created_at, website_session_id, user_id, primary_product_id,
--  items_purchased, price_usd, cogs_usd)
-- SET created_at = STR_TO_DATE(@created_at, '%m/%d/%Y %H:%i');



-- TRUNCATE TABLE order_items;
-- LOAD DATA LOCAL INFILE 'C:/maven_data/order_items_clean.csv'
-- INTO TABLE order_items
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
-- (order_item_id, @created_at, order_id, product_id, is_primary_item,
--  price_usd, cogs_usd)
-- SET created_at = STR_TO_DATE(@created_at, '%m/%d/%Y %H:%i');


-- TRUNCATE TABLE order_item_refunds;
-- LOAD DATA LOCAL INFILE 'C:/maven_data/order_item_refunds_clean.csv'
-- INTO TABLE order_item_refunds
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
-- (order_item_refund_id, @created_at, order_item_id, order_id, refund_amount_usd)
-- SET created_at = STR_TO_DATE(@created_at, '%m/%d/%Y %H:%i');



-- TRUNCATE TABLE website_pageviews;
-- LOAD DATA LOCAL INFILE 'C:/maven_data/website_pageviews_clean.csv'
-- INTO TABLE website_pageviews
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
-- (website_pageview_id, @created_at, website_session_id, pageview_url)
-- SET created_at = STR_TO_DATE(@created_at, '%m/%d/%Y %H:%i');



SELECT 'website_sessions' t, COUNT(*) c, MIN(created_at) first_d, SUM(created_at IS NULL) null_d FROM website_sessions
UNION ALL SELECT 'products', COUNT(*), MIN(created_at), SUM(created_at IS NULL) FROM products
UNION ALL SELECT 'orders_mav', COUNT(*), MIN(created_at), SUM(created_at IS NULL) FROM orders_mav
UNION ALL SELECT 'order_items', COUNT(*), MIN(created_at), SUM(created_at IS NULL) FROM order_items
UNION ALL SELECT 'order_item_refunds', COUNT(*), MIN(created_at), SUM(created_at IS NULL) FROM order_item_refunds
UNION ALL SELECT 'website_pageviews', COUNT(*), MIN(created_at), SUM(created_at IS NULL) FROM website_pageviews;


ALTER TABLE website_sessions ADD COLUMN raw_created VARCHAR(40);
TRUNCATE TABLE website_sessions;


LOAD DATA LOCAL INFILE 'C:/maven_data/website_session_clean.csv'
INTO TABLE website_sessions
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(website_session_id, @created_at, user_id, is_repeat_session,
 utm_source, utm_campaign, utm_content, device_type, http_referer)
SET created_at = STR_TO_DATE(@created_at, '%m/%d/%Y %H:%i'),
    raw_created = @created_at;
    
    
    SELECT website_session_id, raw_created
FROM website_sessions
WHERE created_at IS NULL
LIMIT 20;

SET SQL_SAFE_UPDATES = 0;

UPDATE website_sessions
SET created_at = STR_TO_DATE(raw_created, '%m-%d-%Y %H:%i')
WHERE created_at IS NULL;

SELECT COUNT(*) AS total_rows, SUM(created_at IS NULL) AS null_dates,
       MIN(created_at) AS first_date, MAX(created_at) AS last_date
FROM website_sessions;


SELECT DATE_FORMAT(created_at, '%Y-%m') AS month,
       MIN(website_session_id) AS first_id,
       MAX(website_session_id) AS last_id,
       COUNT(*) AS sessions
FROM website_sessions
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;


SELECT website_session_id, raw_created FROM website_sessions
WHERE created_at IS NULL LIMIT 20;

ALTER TABLE website_sessions DROP COLUMN raw_created;


SELECT (SELECT MAX(website_session_id) FROM website_sessions)  AS last_session,
       (SELECT MAX(website_session_id) FROM website_pageviews) AS last_session_in_pageviews,
       (SELECT MAX(created_at) FROM website_sessions)          AS sessions_end,
       (SELECT MAX(created_at) FROM website_pageviews)         AS pageviews_end;
       
SELECT COUNT(*) - COUNT(DISTINCT order_id) AS dup_orders FROM orders_mav;
SELECT COUNT(*) - COUNT(DISTINCT order_item_id) AS dup_items FROM order_items;
SELECT COUNT(*) - COUNT(DISTINCT website_session_id) AS dup_sessions FROM website_sessions;  


SELECT COUNT(*) AS orders_no_session
FROM orders_mav o LEFT JOIN website_sessions s ON o.website_session_id = s.website_session_id
WHERE s.website_session_id IS NULL;

SELECT COUNT(*) AS items_no_order
FROM order_items oi LEFT JOIN orders_mav o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS refunds_no_item
FROM order_item_refunds r LEFT JOIN order_items oi ON r.order_item_id = oi.order_item_id
WHERE oi.order_item_id IS NULL;     


SELECT (SELECT SUM(price_usd) FROM orders_mav)  AS orders_revenue,
       (SELECT SUM(price_usd) FROM order_items) AS items_revenue;
       
       
SELECT (SELECT MAX(created_at) FROM website_sessions)  AS sessions_end,
       (SELECT MAX(created_at) FROM website_pageviews) AS pageviews_end;       
       
       
SELECT 'dup_orders' AS check_name, COUNT(*) - COUNT(DISTINCT order_id) AS result FROM orders_mav
UNION ALL SELECT 'dup_items', COUNT(*) - COUNT(DISTINCT order_item_id) FROM order_items
UNION ALL SELECT 'dup_sessions', COUNT(*) - COUNT(DISTINCT website_session_id) FROM website_sessions
UNION ALL SELECT 'orders_no_session', COUNT(*)
  FROM orders_mav o LEFT JOIN website_sessions s ON o.website_session_id = s.website_session_id
  WHERE s.website_session_id IS NULL
UNION ALL SELECT 'items_no_order', COUNT(*)
  FROM order_items oi LEFT JOIN orders_mav o ON oi.order_id = o.order_id
  WHERE o.order_id IS NULL
UNION ALL SELECT 'refunds_no_item', COUNT(*)
  FROM order_item_refunds r LEFT JOIN order_items oi ON r.order_item_id = oi.order_item_id
  WHERE oi.order_item_id IS NULL
UNION ALL SELECT 'revenue_difference',
  ROUND((SELECT SUM(price_usd) FROM orders_mav) - (SELECT SUM(price_usd) FROM order_items), 2);
  
  
  
  SELECT * FROM website_sessions LIMIT 20;
SELECT * FROM website_pageviews LIMIT 20;
SELECT * FROM orders_mav LIMIT 20;
SELECT * FROM order_items LIMIT 20;
SELECT * FROM order_item_refunds LIMIT 20;
SELECT * FROM products;


SELECT COALESCE(utm_source, 'Direct/Organic') AS source, COUNT(*) AS sessions
FROM website_sessions
GROUP BY COALESCE(utm_source, 'Direct/Organic')
ORDER BY sessions DESC;