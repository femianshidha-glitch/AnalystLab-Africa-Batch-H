/* =====================================================================
   EXTRA QUERIES FOR DASHBOARD CHECKS AND BUSINESS INSIGHTS 
   ===================================================================== */

-- 1 Conversion rate by device
SELECT s.device_type,
       COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id)           AS orders,
       ROUND(COUNT(DISTINCT o.order_id) * 100.0 / COUNT(DISTINCT s.website_session_id), 2) AS conv_rate_pct
FROM website_sessions s
LEFT JOIN orders_mav o ON s.website_session_id = o.website_session_id
GROUP BY s.device_type
ORDER BY conv_rate_pct DESC;

-- 2 Conversion rate and revenue per session by marketing source
SELECT COALESCE(s.utm_source, 'Direct/Organic') AS marketing_source,
       COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id)           AS orders,
       ROUND(COUNT(DISTINCT o.order_id) * 100.0 / COUNT(DISTINCT s.website_session_id), 2) AS conv_rate_pct,
       ROUND(COALESCE(SUM(o.price_usd), 0) / COUNT(DISTINCT s.website_session_id), 2) AS revenue_per_session
FROM website_sessions s
LEFT JOIN orders_mav o ON s.website_session_id = o.website_session_id
GROUP BY COALESCE(s.utm_source, 'Direct/Organic')
ORDER BY sessions DESC;

-- 3 New vs repeat sessions
SELECT CASE WHEN s.is_repeat_session = 1 THEN 'Repeat' ELSE 'New' END AS visitor_type,
       COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id)           AS orders,
       ROUND(COUNT(DISTINCT o.order_id) * 100.0 / COUNT(DISTINCT s.website_session_id), 2) AS conv_rate_pct
FROM website_sessions s
LEFT JOIN orders_mav o ON s.website_session_id = o.website_session_id
GROUP BY visitor_type;

-- 4 Refund rate by product
SELECT p.product_name,
       COUNT(DISTINCT oi.order_item_id)             AS items_sold,
       COUNT(DISTINCT r.order_item_refund_id)       AS items_refunded,
       ROUND(COUNT(DISTINCT r.order_item_refund_id) * 100.0
             / COUNT(DISTINCT oi.order_item_id), 2) AS refund_rate_pct,
       ROUND(COALESCE(SUM(r.refund_amount_usd), 0), 2) AS refund_value
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN order_item_refunds r ON oi.order_item_id = r.order_item_id
GROUP BY p.product_id, p.product_name
ORDER BY refund_rate_pct DESC;

-- 5 Monthly refunds
SELECT DATE_FORMAT(created_at, '%Y-%m') AS month,
       COUNT(*) AS refunds,
       ROUND(SUM(refund_amount_usd), 2) AS refund_value
FROM order_item_refunds
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;

-- 6 Monthly sessions, orders and conversion (traffic growth)
SELECT DATE_FORMAT(s.created_at, '%Y-%m') AS month,
       COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id)           AS orders,
       ROUND(COUNT(DISTINCT o.order_id) * 100.0 / COUNT(DISTINCT s.website_session_id), 2) AS conv_rate_pct
FROM website_sessions s
LEFT JOIN orders_mav o ON s.website_session_id = o.website_session_id
GROUP BY DATE_FORMAT(s.created_at, '%Y-%m')
ORDER BY month;

-- 7 Funnel: how many sessions reach each page
SELECT pageview_url,
       COUNT(DISTINCT website_session_id) AS sessions_reaching_page
FROM website_pageviews
GROUP BY pageview_url
ORDER BY sessions_reaching_page DESC;

-- 8 Cross-sell: share of orders with 2 items
SELECT items_purchased,
       COUNT(*) AS orders,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders_mav), 1) AS pct_of_orders,
       ROUND(AVG(price_usd), 2) AS avg_order_value
FROM orders_mav
GROUP BY items_purchased;