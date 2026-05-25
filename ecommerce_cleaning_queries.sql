-- ============================================================================
-- BRAZILIAN E-COMMERCE DATA CLEANING & ANALYSIS PROJECT
-- Sample Dataset for Learning
-- ============================================================================

-- ============================================================================
-- SETUP: CREATE DATABASE & IMPORT CSV FILES
-- ============================================================================

CREATE DATABASE ecommerce_project;
USE ecommerce_project;

-- Import the 5 CSV files as tables:
-- 1. olist_orders_dataset.csv → orders_raw
-- 2. olist_customers_dataset.csv → customers_raw
-- 3. olist_products_dataset.csv → products_raw
-- 4. olist_order_items_dataset.csv → order_items_raw
-- 5. olist_order_payments_dataset.csv → payments_raw
-- 6. olist_order_reviews_dataset.csv → reviews_raw

-- Create tables manually if needed (adjust column types as needed)
CREATE TABLE orders_raw (
    order_id INT,
    customer_id INT,
    order_status TEXT,
    order_purchase_timestamp TEXT,
    order_approved_at TEXT,
    order_delivered_carrier_date TEXT,
    order_delivered_customer_date TEXT,
    order_estimated_delivery_date TEXT
);

CREATE TABLE customers_raw (
    customer_id INT,
    customer_unique_id TEXT,
    customer_zip_code_prefix INT,
    customer_city TEXT,
    customer_state TEXT
);

CREATE TABLE products_raw (
    product_id TEXT PRIMARY KEY,
    product_category_name TEXT,
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_kg DECIMAL(10,2)
);

CREATE TABLE order_items_raw (
    order_id INT,
    order_item_id INT,
    product_id TEXT,
    seller_id TEXT,
    shipping_limit_date TEXT,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);

CREATE TABLE payments_raw (
    order_id INT,
    payment_sequential INT,
    payment_type TEXT,
    payment_installments INT,
    payment_value DECIMAL(10,2)
);

CREATE TABLE reviews_raw (
    review_id TEXT PRIMARY KEY,
    order_id INT,
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TEXT,
    review_answer_timestamp TEXT
);

-- ============================================================================
-- STEP 1: EXPLORE & ASSESS DATA
-- ============================================================================

-- Count rows in each table
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM orders_raw
UNION ALL
SELECT 'customers', COUNT(*) FROM customers_raw
UNION ALL
SELECT 'products', COUNT(*) FROM products_raw
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items_raw
UNION ALL
SELECT 'payments', COUNT(*) FROM payments_raw
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews_raw;

-- ============================================================================
-- STEP 2: IDENTIFY DATA QUALITY ISSUES
-- ============================================================================

-- Issue 1: Duplicate orders
SELECT order_id, COUNT(*) AS duplicate_count
FROM orders_raw
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Issue 2: NULL values in orders
SELECT 
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS null_delivery_dates,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS null_approved_dates
FROM orders_raw;

-- Issue 3: Missing customer cities
SELECT COUNT(*) AS missing_cities
FROM customers_raw
WHERE customer_city IS NULL OR customer_city = '';

-- Issue 4: Duplicate customers with different unique_ids
SELECT customer_id, COUNT(DISTINCT customer_unique_id) AS unique_id_count
FROM customers_raw
GROUP BY customer_id
HAVING COUNT(DISTINCT customer_unique_id) > 1;

-- Issue 5: Trailing spaces in product categories
SELECT DISTINCT product_category_name
FROM products_raw
WHERE product_category_name != TRIM(product_category_name);

-- Issue 6: Negative prices (invalid data)
SELECT order_id, product_id, price
FROM order_items_raw
WHERE price < 0;

-- Issue 7: Date format inconsistencies
SELECT DISTINCT order_purchase_timestamp
FROM orders_raw
LIMIT 10;

-- Issue 8: Multiple payment records per order
SELECT order_id, COUNT(*) AS payment_count
FROM payments_raw
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Issue 9: Missing review text
SELECT COUNT(*) AS reviews_no_text
FROM reviews_raw
WHERE review_comment_message IS NULL OR review_comment_message = '';

-- Issue 10: Future dates (impossible data)
SELECT order_id, order_purchase_timestamp
FROM orders_raw
WHERE YEAR(STR_TO_DATE(order_purchase_timestamp, '%Y-%m-%d %H:%i:%s')) > 2024;

-- ============================================================================
-- STEP 3: CLEAN ORDERS TABLE
-- ============================================================================

CREATE TABLE orders_staging AS
SELECT DISTINCT
    order_id,
    customer_id,
    CASE 
        WHEN order_status = '' THEN 'unknown'
        ELSE LOWER(TRIM(order_status))
    END AS order_status,
    STR_TO_DATE(
        CASE 
            WHEN order_purchase_timestamp LIKE '%/%' THEN DATE_FORMAT(STR_TO_DATE(order_purchase_timestamp, '%m/%d/%Y'), '%Y-%m-%d')
            ELSE LEFT(order_purchase_timestamp, 10)
        END,
        '%Y-%m-%d'
    ) AS order_purchase_date,
    STR_TO_DATE(CASE WHEN order_approved_at IS NOT NULL THEN LEFT(order_approved_at, 10) END, '%Y-%m-%d') AS order_approved_date,
    STR_TO_DATE(order_delivered_carrier_date, '%Y-%m-%d') AS order_delivered_carrier_date,
    STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d') AS order_delivered_customer_date,
    STR_TO_DATE(order_estimated_delivery_date, '%Y-%m-%d') AS order_estimated_delivery_date
FROM orders_raw
WHERE STR_TO_DATE(
    CASE 
        WHEN order_purchase_timestamp LIKE '%/%' THEN DATE_FORMAT(STR_TO_DATE(order_purchase_timestamp, '%m/%d/%Y'), '%Y-%m-%d')
        ELSE LEFT(order_purchase_timestamp, 10)
    END,
    '%Y-%m-%d'
) <= CURDATE();  -- Remove future dates

SELECT COUNT(*) AS cleaned_orders FROM orders_staging;

-- ============================================================================
-- STEP 4: CLEAN CUSTOMERS TABLE
-- ============================================================================

CREATE TABLE customers_staging AS
SELECT 
    customer_id,
    FIRST_VALUE(customer_unique_id) OVER (PARTITION BY customer_id ORDER BY customer_id) AS customer_unique_id,
    customer_zip_code_prefix,
    CASE 
        WHEN customer_city IS NULL OR customer_city = '' THEN 'unknown'
        ELSE LOWER(TRIM(customer_city))
    END AS customer_city,
    UPPER(TRIM(customer_state)) AS customer_state
FROM customers_raw;

-- Remove complete duplicates
CREATE TABLE customers_clean AS
SELECT DISTINCT * FROM customers_staging;

SELECT COUNT(*) AS cleaned_customers FROM customers_clean;

-- ============================================================================
-- STEP 5: CLEAN PRODUCTS TABLE
-- ============================================================================

CREATE TABLE products_staging AS
SELECT 
    product_id,
    LOWER(TRIM(product_category_name)) AS product_category_name,
    CASE WHEN product_name_lenght = 0 OR product_name_lenght IS NULL THEN NULL ELSE product_name_lenght END AS product_name_lenght,
    CASE WHEN product_description_lenght = 0 THEN NULL ELSE product_description_lenght END AS product_description_lenght,
    product_photos_qty,
    CASE WHEN product_weight_kg < 0 THEN NULL ELSE product_weight_kg END AS product_weight_kg
FROM products_raw;

SELECT COUNT(*) AS cleaned_products FROM products_staging;

-- ============================================================================
-- STEP 6: CLEAN ORDER ITEMS TABLE
-- ============================================================================

CREATE TABLE order_items_staging AS
SELECT 
    order_id,
    order_item_id,
    product_id,
    seller_id,
    STR_TO_DATE(shipping_limit_date, '%Y-%m-%d') AS shipping_limit_date,
    CASE WHEN price < 0 THEN NULL ELSE price END AS price,
    CASE WHEN freight_value < 0 THEN NULL ELSE freight_value END AS freight_value
FROM order_items_raw
WHERE price > 0;  -- Remove negative prices

SELECT COUNT(*) AS cleaned_order_items FROM order_items_staging;

-- ============================================================================
-- STEP 7: CLEAN PAYMENTS TABLE
-- ============================================================================

CREATE TABLE payments_staging AS
SELECT 
    order_id,
    payment_sequential,
    LOWER(TRIM(payment_type)) AS payment_type,
    CASE WHEN payment_installments = 0 OR payment_installments IS NULL THEN 1 ELSE payment_installments END AS payment_installments,
    CASE WHEN payment_value < 0 THEN NULL ELSE payment_value END AS payment_value
FROM payments_raw
WHERE payment_value > 0;  -- Remove zero/negative payments

SELECT COUNT(*) AS cleaned_payments FROM payments_staging;

-- ============================================================================
-- STEP 8: CLEAN REVIEWS TABLE
-- ============================================================================

CREATE TABLE reviews_staging AS
SELECT 
    review_id,
    order_id,
    CASE WHEN review_score IS NULL THEN NULL ELSE review_score END AS review_score,
    TRIM(review_comment_title) AS review_comment_title,
    TRIM(review_comment_message) AS review_comment_message,
    STR_TO_DATE(
        CASE 
            WHEN review_creation_date LIKE '%/%' THEN DATE_FORMAT(STR_TO_DATE(review_creation_date, '%m/%d/%Y'), '%Y-%m-%d')
            ELSE LEFT(review_creation_date, 10)
        END,
        '%Y-%m-%d'
    ) AS review_creation_date,
    STR_TO_DATE(
        CASE 
            WHEN review_answer_timestamp IS NOT NULL THEN 
                CASE 
                    WHEN review_answer_timestamp LIKE '%/%' THEN DATE_FORMAT(STR_TO_DATE(review_answer_timestamp, '%m/%d/%Y'), '%Y-%m-%d')
                    ELSE LEFT(review_answer_timestamp, 10)
                END
        END,
        '%Y-%m-%d'
    ) AS review_answer_date
FROM reviews_raw;

SELECT COUNT(*) AS cleaned_reviews FROM reviews_staging;

-- ============================================================================
-- STEP 9: CREATE FINAL ANALYSIS TABLES WITH JOINS
-- ============================================================================

CREATE TABLE orders_complete AS
SELECT 
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_status,
    o.order_purchase_date,
    o.order_approved_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    DATEDIFF(o.order_delivered_customer_date, o.order_purchase_date) AS delivery_days,
    DATEDIFF(o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_late,
    CASE 
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date THEN 'on-time'
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'late'
        ELSE 'unknown'
    END AS delivery_performance
FROM orders_staging o
LEFT JOIN customers_clean c ON o.customer_id = c.customer_id;

-- ============================================================================
-- BUSINESS ANALYSIS QUERIES
-- ============================================================================

-- Q1: How many total valid orders are there (after cleaning)?
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM orders_complete;

-- Q2: What are the top 5 product categories by number of orders?
SELECT 
    p.product_category_name,
    COUNT(DISTINCT oi.order_id) AS order_count
FROM order_items_staging oi
LEFT JOIN products_staging p ON oi.product_id = p.product_id
WHERE p.product_category_name IS NOT NULL
GROUP BY p.product_category_name
ORDER BY order_count DESC
LIMIT 5;

-- Q3: What's the average order value (total price + freight)?
SELECT 
    ROUND(AVG(order_value), 2) AS avg_order_value
FROM (
    SELECT 
        order_id,
        SUM(price + freight_value) AS order_value
    FROM order_items_staging
    GROUP BY order_id
) AS order_totals;

-- Q4: Which payment type is most popular?
SELECT 
    payment_type,
    COUNT(*) AS usage_count,
    ROUND(SUM(payment_value), 2) AS total_revenue
FROM payments_staging
GROUP BY payment_type
ORDER BY usage_count DESC;

-- Q5: What's the average delivery time (days from order to delivery)?
SELECT 
    ROUND(AVG(delivery_days), 1) AS avg_delivery_days
FROM orders_complete
WHERE delivery_days IS NOT NULL;

-- Q6: How many orders were delivered on-time vs late?
SELECT 
    delivery_performance,
    COUNT(*) AS order_count
FROM orders_complete
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY delivery_performance;

-- Q7: What's the distribution of review scores?
SELECT 
    review_score,
    COUNT(*) AS count
FROM reviews_staging
WHERE review_score IS NOT NULL
GROUP BY review_score
ORDER BY review_score DESC;

-- Q8: Which states have the most orders?
SELECT 
    customer_state,
    COUNT(DISTINCT order_id) AS order_count
FROM orders_complete
WHERE customer_state IS NOT NULL
GROUP BY customer_state
ORDER BY order_count DESC;

-- Q9: Average number of installments for credit card payments?
SELECT 
    ROUND(AVG(payment_installments), 1) AS avg_installments
FROM payments_staging
WHERE payment_type = 'credit_card' AND payment_installments > 1;

-- Q10: How many orders are in each status (delivered, processing, cancelled, etc.)?
SELECT 
    order_status,
    COUNT(*) AS count
FROM orders_complete
GROUP BY order_status
ORDER BY count DESC;

-- Q11: Average order value by payment method?
SELECT 
    p.payment_type,
    ROUND(AVG(oi.price + oi.freight_value), 2) AS avg_item_value
FROM order_items_staging oi
LEFT JOIN payments_staging p ON oi.order_id = p.order_id
WHERE p.payment_type IS NOT NULL
GROUP BY p.payment_type
ORDER BY avg_item_value DESC;

-- Q12: Customer frequency - how many orders per customer on average?
SELECT 
    ROUND(AVG(order_count), 1) AS avg_orders_per_customer,
    MAX(order_count) AS max_orders_by_customer,
    MIN(order_count) AS min_orders_by_customer
FROM (
    SELECT customer_id, COUNT(*) AS order_count
    FROM orders_complete
    GROUP BY customer_id
) AS customer_orders;

-- ============================================================================
-- EXECUTIVE SUMMARY
-- ============================================================================

SELECT 'Total Orders' AS metric, COUNT(DISTINCT order_id) AS value
FROM orders_complete
UNION ALL
SELECT 'Total Customers', COUNT(DISTINCT customer_id)
FROM orders_complete
UNION ALL
SELECT 'Total Reviews', COUNT(*)
FROM reviews_staging
UNION ALL
SELECT 'Average Order Value', ROUND(AVG(oi.price + oi.freight_value), 2)
FROM order_items_staging oi
UNION ALL
SELECT 'On-time Deliveries (%)', 
    ROUND(SUM(CASE WHEN delivery_performance = 'on-time' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)
FROM orders_complete
WHERE order_delivered_customer_date IS NOT NULL
UNION ALL
SELECT 'Avg Delivery Days', ROUND(AVG(delivery_days), 1)
FROM orders_complete
WHERE delivery_days IS NOT NULL
UNION ALL
SELECT 'Most Popular Category', product_category_name
FROM (
    SELECT p.product_category_name, COUNT(*) AS cnt
    FROM order_items_staging oi
    LEFT JOIN products_staging p ON oi.product_id = p.product_id
    GROUP BY p.product_category_name
    ORDER BY cnt DESC
    LIMIT 1
) AS top_cat
UNION ALL
SELECT 'Most Used Payment', payment_type
FROM (
    SELECT payment_type, COUNT(*) AS cnt
    FROM payments_staging
    GROUP BY payment_type
    ORDER BY cnt DESC
    LIMIT 1
) AS top_payment;

-- ============================================================================
-- END OF PROJECT
-- ============================================================================
