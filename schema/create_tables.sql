
-- 1. Customers
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    gender VARCHAR(10),
    city VARCHAR(50),
    state VARCHAR(50),
    registration_date DATE
);

-- 2. Categories
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL
);

-- 3. Products
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT,
    product_name VARCHAR(100),
    brand VARCHAR(50),
    cost_price DECIMAL(10,2),
    selling_price DECIMAL(10,2),
    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
);

-- 4. Inventory
CREATE TABLE inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    stock_quantity INT,
    last_updated DATE,
    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

-- 5. Orders
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    order_status VARCHAR(20),
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

-- 6. Order Items
CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),
    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

-- 7. Payments
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    payment_method VARCHAR(30),
    payment_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);

-- 8. Shipping
CREATE TABLE shipping (
    shipping_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    shipping_date DATE,
    delivery_date DATE,
    courier_name VARCHAR(50),
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);

-- 9. Reviews
CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    rating INT,
    review_date DATE,
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),
    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

-- 10. Returns
CREATE TABLE returns_table (
    return_id INT AUTO_INCREMENT PRIMARY KEY,
    order_item_id INT,
    return_date DATE,
    reason VARCHAR(100),
    FOREIGN KEY (order_item_id)
        REFERENCES order_items(order_item_id)
);

INSERT INTO categories (category_name)
VALUES
('Electronics'),
('Fashion'),
('Home & Kitchen'),
('Sports'),
('Books'),
('Beauty'),
('Toys'),
('Groceries'),
('Furniture'),
('Automotive');

-- verifying import
SELECT * FROM categories;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM inventory;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM shipping;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM reviews;
SELECT COUNT(*) FROM returns_table;
-- Check Relationship
SELECT
    p.product_id,
    p.product_name,
    i.stock_quantity
FROM products p
JOIN inventory i
ON p.product_id = i.product_id
LIMIT 10;

SELECT
    o.order_id,
    c.first_name,
    p.product_name,
    oi.quantity
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
LIMIT 20;