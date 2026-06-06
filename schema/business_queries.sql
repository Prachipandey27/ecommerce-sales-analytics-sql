-- business questions

-- 1.How many customers have registered on the platform?
SELECT COUNT(*) AS total_customers
FROM customers;

-- 2.How many products are available for sale?
SELECT COUNT(*) AS total_products
FROM products;

-- 3.What is the distribution of order statuses? 
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- 4.Which cities have the highest customer base? 
SELECT
    city,
    COUNT(*) AS total_customers
FROM customers
GROUP BY city
ORDER BY total_customers DESC;

-- 5.What is the average selling price of products? 
SELECT
    ROUND(AVG(selling_price),2) AS avg_product_price
FROM products;

-- 6.How much revenue has the company generated? 
SELECT
    ROUND(SUM(amount),2) AS total_revenue
FROM payments;

-- 7.Which payment method generates the most revenue? 
SELECT
    payment_method,
    ROUND(SUM(amount),2) AS revenue
FROM payments
GROUP BY payment_method
ORDER BY revenue DESC;

-- 8.Who are the most valuable customers? 
SELECT
    c.customer_id,
    CONCAT(c.first_name,' ',c.last_name) AS customer_name,
    ROUND(SUM(p.amount),2) AS total_spent
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY c.customer_id, customer_name
ORDER BY total_spent DESC
LIMIT 10;

-- 9.Which categories drive the most sales? 
SELECT
    c.category_name,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price
        ),2
    ) AS revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN categories c
    ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY revenue DESC;

-- 10.Which products generate the most money?
SELECT
    p.product_name,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price
        ),2
    ) AS revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 10;

-- 11.How do orders change month to month?
SELECT
    YEAR(order_date) AS year,
    MONTH(order_date) AS month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY
    YEAR(order_date),
    MONTH(order_date)
ORDER BY
    year,
    month;
    
-- 12.What is the average order value?
SELECT
    ROUND(AVG(amount),2) AS avg_order_value
FROM payments;

-- 13.Which products may run out of stock soon?
SELECT
    p.product_name,
    i.stock_quantity
FROM products p
JOIN inventory i
    ON p.product_id = i.product_id
ORDER BY i.stock_quantity ASC
LIMIT 10;

-- 14.Which products are loved most by customers?
SELECT
    p.product_name,
    ROUND(AVG(r.rating),2) AS avg_rating
FROM products p
JOIN reviews r
    ON p.product_id = r.product_id
GROUP BY p.product_name
ORDER BY avg_rating DESC
LIMIT 10;

-- 15.Why are customers returning products? 
SELECT
    reason,
    COUNT(*) AS total_returns
FROM returns_table
GROUP BY reason
ORDER BY total_returns DESC;

-- 16.Who are the highest spending customers? 
SELECT
    customer_id,
    total_spent,
    RANK() OVER (
        ORDER BY total_spent DESC
    ) AS customer_rank
FROM (
    SELECT
        o.customer_id,
        SUM(p.amount) AS total_spent
    FROM orders o
    JOIN payments p
        ON o.order_id = p.order_id
    GROUP BY o.customer_id
) t
LIMIT 10;

-- 17. Which products rank highest in revenue?
SELECT
    product_name,
    revenue,
    DENSE_RANK() OVER (
        ORDER BY revenue DESC
    ) AS revenue_rank
FROM (
    SELECT
        p.product_name,
        SUM(
            oi.quantity * oi.unit_price
        ) AS revenue
    FROM products p
    JOIN order_items oi
        ON p.product_id = oi.product_id
    GROUP BY p.product_name
) x;

-- 18. How much revenue is generated every month? 
SELECT
    YEAR(payment_date) AS year,
    MONTH(payment_date) AS month,
    ROUND(SUM(amount),2) AS revenue
FROM payments
GROUP BY
    YEAR(payment_date),
    MONTH(payment_date)
ORDER BY
    year,
    month;
    
-- 19.How does cumulative revenue grow over time? 
SELECT
    payment_date,
    daily_revenue,
    SUM(daily_revenue)
        OVER (
            ORDER BY payment_date
        ) AS running_total
FROM (
    SELECT
        payment_date,
        SUM(amount) AS daily_revenue
    FROM payments
    GROUP BY payment_date
) t;

-- 20.How much is each customer worth? 
SELECT
    c.customer_id,
    CONCAT(
        c.first_name,
        ' ',
        c.last_name
    ) AS customer_name,
    ROUND(
        SUM(p.amount),
        2
    ) AS lifetime_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY
    c.customer_id,
    customer_name
ORDER BY lifetime_value DESC;

-- 21.Which customers placed multiple orders? 
SELECT
    customer_id,
    COUNT(*) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY total_orders DESC;

-- 22.Classify customers into Gold, Silver and Bronze.
SELECT
    customer_id,
    total_spent,
    CASE
        WHEN total_spent >= 100000
            THEN 'Gold'
        WHEN total_spent >= 50000
            THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_segment
FROM (
    SELECT
        o.customer_id,
        SUM(p.amount) AS total_spent
    FROM orders o
    JOIN payments p
        ON o.order_id = p.order_id
    GROUP BY o.customer_id
) t;

-- 23.What is the highest-selling product within each category? 
WITH product_sales AS (
    SELECT
        c.category_name,
        p.product_name,
        SUM(oi.quantity) AS units_sold
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN categories c
        ON p.category_id = c.category_id
    GROUP BY
        c.category_name,
        p.product_name
)

SELECT *
FROM (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY category_name
            ORDER BY units_sold DESC
        ) AS rnk
    FROM product_sales
) x
WHERE rnk = 1;

-- 24.How many days does delivery take? 
SELECT
    ROUND(
        AVG(
            DATEDIFF(
                delivery_date,
                shipping_date
            )
        ),
        2
    ) AS avg_delivery_days
FROM shipping;

-- 25.Which products are returned most often? 
SELECT
    p.product_name,
    COUNT(*) AS total_returns
FROM returns_table r
JOIN order_items oi
    ON r.order_item_id = oi.order_item_id
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_returns DESC
LIMIT 10;

    