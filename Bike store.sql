SELECT *
FROM orders
WHERE shipped_date IS NULL;


SELECT 
count (*) Total_Count
FROM orders
WHERE shipped_date IS NULL;


SELECT * FROM orders
WHERE shipped_date IS NULL AND order_status IN (1, 2, 3);



-- Total orders counts by status

SELECT 
    order_status,
    CASE 
        WHEN order_status = 1 THEN 'New'
        WHEN order_status = 2 THEN 'In Progress'
        WHEN order_status = 3 THEN 'On Hold'
        WHEN order_status = 4 THEN 'Completed'
        WHEN order_status = 5 THEN 'Canceled'
        ELSE 'Unknown'
    END AS status_description,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN shipped_date IS NULL THEN 1 ELSE 0 END) AS missing_shipped_date,
    SUM(CASE WHEN shipped_date IS NOT NULL THEN 1 ELSE 0 END) AS with_shipped_date
FROM orders
GROUP BY order_status
ORDER BY order_status;



-- Checking duplicate customers

SELECT 
	customer_id,
	COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;



-- Addition of new column for full state names


ALTER TABLE customers ADD full_state_name VARCHAR(50);





-- Update the column with full state names using CASE


UPDATE customers
    SET full_state_name = CASE state
        WHEN 'AL' THEN 'Alabama'
        WHEN 'AK' THEN 'Alaska'
        WHEN 'AZ' THEN 'Arizona'
        WHEN 'AR' THEN 'Arkansas'
        WHEN 'CA' THEN 'California'
        WHEN 'CO' THEN 'Colorado'
        WHEN 'CT' THEN 'Connecticut'
        WHEN 'DE' THEN 'Delaware'
        WHEN 'FL' THEN 'Florida'
        WHEN 'GA' THEN 'Georgia'
        WHEN 'HI' THEN 'Hawaii'
        WHEN 'ID' THEN 'Idaho'
        WHEN 'IL' THEN 'Illinois'
        WHEN 'IN' THEN 'Indiana'
        WHEN 'IA' THEN 'Iowa'
        WHEN 'KS' THEN 'Kansas'
        WHEN 'KY' THEN 'Kentucky'
        WHEN 'LA' THEN 'Louisiana'
        WHEN 'ME' THEN 'Maine'
        WHEN 'MD' THEN 'Maryland'
        WHEN 'MA' THEN 'Massachusetts'
        WHEN 'MI' THEN 'Michigan'
        WHEN 'MN' THEN 'Minnesota'
        WHEN 'MS' THEN 'Mississippi'
        WHEN 'MO' THEN 'Missouri'
        WHEN 'MT' THEN 'Montana'
        WHEN 'NE' THEN 'Nebraska'
        WHEN 'NV' THEN 'Nevada'
        WHEN 'NH' THEN 'New Hampshire'
        WHEN 'NJ' THEN 'New Jersey'
        WHEN 'NM' THEN 'New Mexico'
        WHEN 'NY' THEN 'New York'
        WHEN 'NC' THEN 'North Carolina'
        WHEN 'ND' THEN 'North Dakota'
        WHEN 'OH' THEN 'Ohio'
        WHEN 'OK' THEN 'Oklahoma'
        WHEN 'OR' THEN 'Oregon'
        WHEN 'PA' THEN 'Pennsylvania'
        WHEN 'RI' THEN 'Rhode Island'
        WHEN 'SC' THEN 'South Carolina'
        WHEN 'SD' THEN 'South Dakota'
        WHEN 'TN' THEN 'Tennessee'
        WHEN 'TX' THEN 'Texas'
        WHEN 'UT' THEN 'Utah'
        WHEN 'VT' THEN 'Vermont'
        WHEN 'VA' THEN 'Virginia'
        WHEN 'WA' THEN 'Washington'
        WHEN 'WV' THEN 'West Virginia'
        WHEN 'WI' THEN 'Wisconsin'
        WHEN 'WY' THEN 'Wyoming'
        ELSE 'Unknown'
    END;



    
-- Joining the necessary tables orders, order_items, customers, and products together.
-- Use case clause to include order status description.

use this to provide the header:
SELECT
    o.order_id,
    o.order_date,
    o.required_date,
    o.shipped_date,
    o.order_status,
    order_status,
    CASE 
        WHEN order_status = 1 THEN 'New'
        WHEN order_status = 2 THEN 'In Progress'
        WHEN order_status = 3 THEN 'On Hold'
        WHEN order_status = 4 THEN 'Completed'
        WHEN order_status = 5 THEN 'Canceled'
        ELSE 'Unknown'
    END AS status_description,

    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city AS customer_city,
    c.state AS customer_state,
    c.full_state_name,


    p.product_id,
    p.product_name,
    p.model_year,
    ROUND(p.list_price, 2) AS product_list_price,

    oi.quantity AS ordered_quantity,
    ROUND(oi.list_price, 2) AS item_price,
    ROUND(oi.quantity * oi.list_price, 2) AS total_order_value

FROM orders AS o
JOIN order_items AS oi 
    ON o.order_id = oi.order_id
JOIN products AS p 
    ON oi.product_id = p.product_id
JOIN customers AS c 
    ON o.customer_id = c.customer_id

ORDER BY o.order_date DESC;




-- creating order_summary table using the selected headers

CREATE TABLE order_summary (
    order_id INT,
    order_date DATE,
    required_date DATE,
    shipped_date DATE,
    order_status INT,
    status_description NVARCHAR(20),
    customer_id INT,
    customer_name NVARCHAR(100),
    customer_city NVARCHAR(100),
    customer_state NVARCHAR(50),
    full_state_name NVARCHAR(100),
    product_id INT,
    product_name NVARCHAR(255),
    model_year INT,
    product_list_price DECIMAL(10,2),
    ordered_quantity INT,
    item_price DECIMAL(10,2),
    total_order_value DECIMAL(12,2)
);


-- insert values into the order.summary table

INSERT INTO order_summary
SELECT
    o.order_id,
    o.order_date,
    o.required_date,
    o.shipped_date,
    o.order_status,
    CASE 
        WHEN o.order_status = 1 THEN 'New'
        WHEN o.order_status = 2 THEN 'In Progress'
        WHEN o.order_status = 3 THEN 'On Hold'
        WHEN o.order_status = 4 THEN 'Completed'
        WHEN o.order_status = 5 THEN 'Canceled'
        ELSE 'Unknown'
    END AS status_description,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city AS customer_city,
    c.state AS customer_state,
    c.full_state_name,
    p.product_id,
    p.product_name,
    p.model_year,
    ROUND(p.list_price, 2) AS product_list_price,
    oi.quantity AS ordered_quantity,
    ROUND(oi.list_price, 2) AS item_price,
    ROUND(oi.quantity * oi.list_price, 2) AS total_order_value
FROM orders AS o
JOIN order_items AS oi ON o.order_id = oi.order_id
JOIN products AS p ON oi.product_id = p.product_id
JOIN customers AS c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC;



-- sales monthly trend

SELECT 
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    ROUND(SUM(total_order_value), 2) AS monthly_sales
FROM order_summary
WHERE order_status = 4
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY order_year, order_month;


-- Year on year sales performance


SELECT 
    YEAR(order_date) AS year,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(total_order_value) AS total_revenue
FROM order_summary
WHERE order_status = 4
GROUP BY YEAR(order_date)
ORDER BY year;


-- sales by state (geographical distribution)

SELECT 
    full_state_name,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND(SUM(total_order_value), 2) AS total_revenue
FROM order_summary
WHERE order_status = 4
GROUP BY full_state_name
ORDER BY total_revenue DESC;


-- top customers by total spend

SELECT 
    customer_id,
    customer_name,
    ROUND(SUM(total_order_value), 2) AS total_spent,
    COUNT(DISTINCT order_id) AS total_orders
FROM order_summary
WHERE order_status = 4
GROUP BY customer_id, customer_name
ORDER BY total_spent DESC;


--Best-Selling Products

SELECT 
    product_name,
    model_year,
    SUM(ordered_quantity) AS total_units_sold,
    ROUND(SUM(total_order_value), 2) AS total_revenue
FROM order_summary
WHERE order_status = 4
GROUP BY product_name, model_year
ORDER BY total_units_sold DESC;


--average shipping duration


SELECT 
    ROUND(AVG(DATEDIFF(day, order_date, shipped_date)), 2) AS avg_shipping_days
FROM order_summary
WHERE shipped_date IS NOT NULL
  AND order_status = 4;