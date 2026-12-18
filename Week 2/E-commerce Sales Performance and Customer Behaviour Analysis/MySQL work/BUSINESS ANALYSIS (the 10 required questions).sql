/* =====================================================================
   SQL BUSINESS ANALYSIS (the 10 required questions)
   ===================================================================== */
   
-- Q1. Total number of unique orders
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM orders_mav;

-- Q2. Total revenue generated
SELECT ROUND(SUM(price_usd), 2) AS total_revenue
FROM order_items;

-- Q3. Top 5 products by revenue
SELECT p.product_name,
       COUNT(*)                      AS units_sold,
       ROUND(SUM(oi.price_usd), 2)   AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 5;


-- Q4. Best performing product types (the data has no category column,
--     so product is the category). Also shows margin and role in the order.
SELECT p.product_name,
       COUNT(*)                                          AS units_sold,
       ROUND(SUM(oi.price_usd), 2)                       AS revenue,
       ROUND(SUM(oi.price_usd - oi.cogs_usd), 2)         AS gross_profit,
       ROUND(SUM(oi.price_usd - oi.cogs_usd) / SUM(oi.price_usd) * 100, 1) AS margin_pct,
       SUM(oi.is_primary_item = 1)                       AS sold_as_primary,
       SUM(oi.is_primary_item = 0)                       AS sold_as_cross_sell
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC;


--  Q5. Marketing sources generating the most website sessions
SELECT COALESCE(utm_source, 'Direct/Organic') AS marketing_source,
       COUNT(*) AS sessions,
       ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM website_sessions), 1) AS pct_of_sessions
FROM website_sessions
GROUP BY COALESCE(utm_source, 'Direct/Organic')
ORDER BY sessions DESC;

-- Q6. Device type generating the most traffic
SELECT device_type,
       COUNT(*) AS sessions,
       ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM website_sessions), 1) AS pct_of_sessions
FROM website_sessions
GROUP BY device_type
ORDER BY sessions DESC;

-- Q7. Website session-to-order conversion rate
SELECT COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id)           AS orders,
       ROUND(COUNT(DISTINCT o.order_id) * 100.0
             / COUNT(DISTINCT s.website_session_id), 2) AS conversion_rate_pct
FROM website_sessions s
LEFT JOIN orders_mav o ON s.website_session_id = o.website_session_id;

-- Q8. Total number and value of refunds
SELECT COUNT(*)                          AS total_refunds,
       ROUND(SUM(refund_amount_usd), 2)  AS total_refund_value
FROM order_item_refunds;


-- Q9a. Revenue by month (full list)
SELECT DATE_FORMAT(created_at, '%Y-%m') AS month,
       ROUND(SUM(price_usd), 2)          AS revenue,
       COUNT(DISTINCT order_id)          AS orders
FROM order_items
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;

-- Q9b. Highest revenue month
SELECT DATE_FORMAT(created_at, '%Y-%m') AS month,
       ROUND(SUM(price_usd), 2) AS revenue
FROM order_items
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY revenue DESC
LIMIT 1;

-- Q9c. Lowest revenue month
-- NOTE: the first or last month may be a partial month. State this in your report.
SELECT DATE_FORMAT(created_at, '%Y-%m') AS month,
       ROUND(SUM(price_usd), 2) AS revenue
FROM order_items
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY revenue ASC
LIMIT 1;


-- Q10. Average order value (AOV)
SELECT ROUND(SUM(price_usd) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM orders_mav;