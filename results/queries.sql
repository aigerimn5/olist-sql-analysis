-- SQL analysis of Brazilian e-commerce orders
-- Dataset: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

-- Query 1: monthly revenue and number of orders
SELECT strftime('%Y-%m', o.order_purchase_timestamp) as month,
	count(DISTINCT o.order_id) as orders,
	round(sum(p.payment_value), 2) as revenue
FROM orders as o
JOIN order_payments as p
	on o.order_id = p.order_id
WHERE o.order_status = 'delivered'
group by month
order by month;

-- Query 2: top 5 product categories by revenue
SELECT coalesce(t.product_category_name_english,  p.product_category_name) as category,
	count(*) as items_sold,
	round(sum(i.price), 2) as revenue
FROM order_items as i
JOIN products as p ON i.product_id = p.product_id
JOIN orders as o ON o.order_id = i.order_id
LEFT JOIN category_translation as t ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 5;

-- Query 3: average delivery time and share of late deliveries
SELECT round(avg(julianday(order_delivered_customer_date) - julianday(order_purchase_timestamp)), 1) as average_delivery_days,
	round(100.0 * sum(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) / count(*), 1) as late_percentage
FROM orders
WHERE order_status = 'delivered'
	AND order_delivered_customer_date IS NOT NULL
	AND order_delivered_customer_date <> '';

-- Query 4: share of repeat customers
WITH per_customer AS (
	SELECT c.customer_unique_id, count(o.order_id) as n_orders
	FROM orders as o
	JOIN customers as c ON c.customer_id = o.customer_id
	WHERE order_status = 'delivered'
	GROUP BY c.customer_unique_id
)
SELECT count(*) as customers,
	sum(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END) as repeat_customers,
	round(100.0 * sum(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END) / count(*), 1) as repeat_percentage
FROM per_customer;

-- Query 5: payment methods for all orders
SELECT payment_type,
	count(*) as payments,
	round(sum(payment_value), 2) as total,
	round(100.0 * sum(payment_value) / (SELECT sum(payment_value) FROM order_payments), 1) as share_percentage
FROM order_payments
GROUP BY payment_type
ORDER BY payments DESC;

-- Query 6: monthly revenue growth and running total
WITH monthly as (
	SELECT strftime('%Y-%m', o.order_purchase_timestamp) as month,
		count(DISTINCT o.order_id) as orders,
		round(sum(p.payment_value), 2) as revenue
	FROM orders as o
	JOIN order_payments as p
		on o.order_id = p.order_id
	WHERE o.order_status = 'delivered'
	group by month
)
SELECT  month,
	revenue, 
	round(100.00 * (revenue - lag(revenue) OVER (ORDER BY month))  / lag(revenue) OVER (ORDER BY month), 2) as month_over_month_prcntg,
	round(sum(revenue) OVER (ORDER BY month), 2) as cumulative_revenue
FROM monthly
ORDER BY month;

-- Query 7: delivery time and late share by state, ranked from slowest
WITH by_state as (
	SELECT c.customer_state as state,
		count(*) as orders,
		round(avg(julianday(o.order_delivered_customer_date) - julianday(o.order_purchase_timestamp)), 2) as avg_days,
		round(100.00 * sum(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) / count(*), 2) as late_percentage
	FROM orders as o
	JOIN customers as c ON o.customer_id = c.customer_id
	WHERE o.order_status = 'delivered'
		AND o.order_delivered_customer_date IS NOT NULL
		AND o.order_delivered_customer_date <> ''
	GROUP BY c.customer_state
)
SELECT state, 
	orders,
	avg_days,
	late_percentage,
	rank() OVER (ORDER BY avg_days DESC) as slowest_rank
FROM by_state
ORDER BY slowest_rank;

-- Query 8: do late deliveries get lower review scores?
SELECT (CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date 
		THEN 'late' ELSE 'on_time' END) as delivery,
	count(*) as reviews,
	round(avg(r.review_score), 2) as avg_review_score
FROM orders as o
JOIN order_reviews as r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
	AND o.order_delivered_customer_date IS NOT NULL
	AND o.order_delivered_customer_date <> ''
GROUP BY delivery;

-- Query 9: top seller by revenue in each seller state
WITH seller_revenue as (
	SELECT s.seller_state,
		i.seller_id,
		round(sum(i.price), 2) as revenue, 
		row_number() OVER (PARTITION BY s.seller_state ORDER BY round(sum(i.price), 2) DESC) as row_num
	FROM order_items as i
	JOIN sellers as s ON s.seller_id = i.seller_id
	JOIN orders as o ON o.order_id = i.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY s.seller_state, i.seller_id
)
SELECT seller_state,
	seller_id,
	revenue
FROM seller_revenue
WHERE row_num = 1
ORDER BY revenue DESC;