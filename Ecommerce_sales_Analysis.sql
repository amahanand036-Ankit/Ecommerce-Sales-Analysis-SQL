CREATE DATABASE ecommerce_sales;

USE ecommerce_sales;

-- 1. CUSTOMERS TABLE

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    segment VARCHAR(50),
    signup_date DATE
);

-- 2. PRODUCTS TABLE

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    unit_price DECIMAL(10,2),
    unit_cost DECIMAL(10,2)
);

-- 3. ORDERS TABLE

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    order_status VARCHAR(20),
    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

-- 4. ORDER ITEMS TABLE

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    discount_pct DECIMAL(4,2),
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
);

-- 5. PAYMENTS TABLE

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT,
    payment_date DATE,
    payment_method VARCHAR(30),
    payment_status VARCHAR(20),
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);

-- CUSTOMERS

INSERT INTO customers VALUES
(101,'Rahul','Mumbai','Consumer','2025-01-10'),
(102,'Priya','Delhi','Corporate','2025-01-15'),
(103,'Amit','Bhopal','Consumer','2025-02-01'),
(104,'Sneha','Pune','Home Office','2025-02-10'),
(105,'Vikas','Indore','Corporate','2025-03-05');

-- PRODUCTS

INSERT INTO products VALUES
(1,'Laptop','Electronics',50000,40000),
(2,'Mouse','Electronics',800,400),
(3,'Keyboard','Electronics',1500,900),
(4,'Office Chair','Furniture',8000,5500),
(5,'Desk Lamp','Furniture',1200,700);

-- ORDERS

INSERT INTO orders VALUES
(1001,101,'2025-01-20','Delivered'),
(1002,102,'2025-02-05','Delivered'),
(1003,103,'2025-02-15','Shipped'),
(1004,104,'2025-03-01','Delivered'),
(1005,105,'2025-03-10','Cancelled'),
(1006,101,'2025-03-15','Delivered'),
(1007,103,'2025-04-01','Returned'),
(1008,102,'2025-04-10','Delivered');

-- ORDER ITEMS

INSERT INTO order_items VALUES
(1,1001,1,1,50000,0.05),
(2,1001,2,2,800,0.00),
(3,1002,3,2,1500,0.10),
(4,1002,4,1,8000,0.05),
(5,1003,2,3,800,0.00),
(6,1004,5,2,1200,0.00),
(7,1005,1,1,50000,0.00),
(8,1006,4,2,8000,0.10),
(9,1007,3,1,1500,0.00),
(10,1008,1,1,50000,0.05);

-- PAYMENTS

INSERT INTO payments VALUES
(1,1001,'2025-01-20','UPI','Paid'),
(2,1002,'2025-02-05','Credit Card','Paid'),
(3,1003,'2025-02-15','UPI','Paid'),
(4,1004,'2025-03-01','Debit Card','Paid'),
(5,1006,'2025-03-15','UPI','Paid'),
(6,1007,'2025-04-01','Credit Card','Refunded'),
(7,1008,'2025-04-10','Net Banking','Paid');
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM payments;

SELECT
SUM(oi.quantity * oi.unit_price *
(1 - oi.discount_pct)) AS total_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.order_status NOT IN
('Cancelled','Returned');

SELECT
p.product_name,
SUM(oi.quantity) AS total_quantity,
SUM(oi.quantity * oi.unit_price *
(1 - oi.discount_pct)) AS revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
JOIN orders o
ON oi.order_id = o.order_id
WHERE o.order_status NOT IN
('Cancelled','Returned')
GROUP BY p.product_name
ORDER BY revenue DESC;

SELECT
c.city,
SUM(oi.quantity * oi.unit_price *
(1 - oi.discount_pct)) AS total_sales
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.order_status NOT IN
('Cancelled','Returned')
GROUP BY c.city
ORDER BY total_sales DESC;

SELECT
c.customer_name,
COUNT(DISTINCT o.order_id) AS total_orders,
SUM(oi.quantity * oi.unit_price *
(1 - oi.discount_pct)) AS total_spending
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.order_status NOT IN
('Cancelled','Returned')
GROUP BY c.customer_name
ORDER BY total_spending DESC;

SELECT
p.category,
SUM(oi.quantity * oi.unit_price *
(1 - oi.discount_pct)) AS revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
JOIN orders o
ON oi.order_id = o.order_id
WHERE o.order_status NOT IN
('Cancelled','Returned')
GROUP BY p.category
ORDER BY revenue DESC;

SELECT
order_status,
COUNT(*) AS total_orders
FROM orders
GROUP BY order_status;

SELECT
payment_method,
COUNT(*) AS transactions
FROM payments
GROUP BY payment_method
ORDER BY transactions DESC;

SELECT
c.customer_name,
COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_status NOT IN
('Cancelled','Returned')
GROUP BY c.customer_name
HAVING COUNT(o.order_id) > 1;

SELECT
product_name,
category,
unit_price,
DENSE_RANK() OVER(
PARTITION BY category
ORDER BY unit_price DESC
) AS product_rank
FROM products;

SELECT
DATE_FORMAT(o.order_date,'%Y-%m') AS sales_month,
SUM(oi.quantity * oi.unit_price *
(1 - oi.discount_pct)) AS monthly_revenue
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.order_status NOT IN
('Cancelled','Returned')
GROUP BY sales_month
ORDER BY sales_month;