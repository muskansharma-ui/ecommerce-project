-- Display the total number of orders
SELECT COUNT(*) AS total_orders
FROM orders;

-- Display the total number of customer records and the total number of unique customers (customer_unique_id).
SELECT
    COUNT(*) AS total_customer_records,
    COUNT(DISTINCT customer_unique_id) AS total_unique_customers
FROM customers;

-- Count orders by order_status.
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM public.orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Calculate product sales value using the price column in order_items.
SELECT
    SUM(price) AS total_sales_value
FROM order_items;

-- Calculate total freight value using freight_value. 
SELECT
    SUM(freight_value) AS total_freight_value
FROM order_items;

-- Find the 10 product categories with the highest sales value. Join products to order_items and use the English category translation
SELECT
    ct.product_category_name_english AS category,
    ROUND(SUM(oi.price), 2) AS total_sales
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY ct.product_category_name_english
ORDER BY total_sales DESC
LIMIT 10;

-- Calculate monthly order count using order_purchase_timestamp.
SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::DATE AS order_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY order_month;

-- Find the most frequently used payment_type.
SELECT
    payment_type,
    COUNT(*) AS payment_count
FROM order_payments
GROUP BY payment_type
ORDER BY payment_count DESC;

-- Calculate payment value by payment_type.
SELECT
    payment_type,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;

-- Calculate the average review_score for each product category.
WITH order_categories AS (
    SELECT DISTINCT
        oi.order_id,
        p.product_category_name
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
)

SELECT
    ct.product_category_name_english AS category,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM order_reviews r
JOIN order_categories oc
    ON r.order_id = oc.order_id
JOIN category_translation ct
    ON oc.product_category_name = ct.product_category_name
GROUP BY ct.product_category_name_english
ORDER BY average_review_score DESC;

-- Find customers who have placed more than one order, using customer_unique_id.
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY total_orders DESC;

-- Calculate average delivery time in days for delivered orders.
SELECT
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (
                order_delivered_customer_date -
                order_purchase_timestamp
            )) / 86400
        )::NUMERIC,
        2
    ) AS average_delivery_days
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

-- Count orders delivered later than the estimated delivery date.
SELECT
    COUNT(*) AS late_delivered_orders
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date >
    order_estimated_delivery_date;

-- Find the top 10 sellers by item sales value.
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    ROUND(SUM(oi.price), 2) AS total_sales_value
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_sales_value DESC
LIMIT 10;