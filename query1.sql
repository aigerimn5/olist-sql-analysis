SELECT strftime('%Y-%m', o.order_purchase_timestamp) as month,
	count(DISTINCT o.order_id) as orders,
	round(sum(p.payment_value), 2) as revenue
FROM orders as o
JOIN order_payments as p
	on o.order_id = p.order_id
WHERE o.order_status = 'delivered'
group by month
order by month;