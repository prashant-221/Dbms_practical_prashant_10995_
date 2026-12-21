-- ======================================================================
-- Step 1 - The relation in First Normal Form (1NF)
-- ======================================================================
DROP DATABASE IF EXISTS shop_db;
CREATE DATABASE shop_db;
USE shop_db;

CREATE TABLE orders_1nf (
    Order_ID          INT,
    Customer_ID       VARCHAR(5),
    Customer_Name     VARCHAR(60),
    Customer_Address  VARCHAR(100),
    Product_ID        VARCHAR(5),
    Product_Name      VARCHAR(60),
    Quantity          INT,
    Price             DECIMAL(10,2),
    PRIMARY KEY (Order_ID, Product_ID)
);

INSERT INTO orders_1nf VALUES
 (1001,'C101','Rahul Sharma','12 MG Road, Indore','P1','Wireless Mouse',1,599.00),
 (1001,'C101','Rahul Sharma','12 MG Road, Indore','P2','USB-C Cable',2,299.00),
 (1002,'C102','Priya Verma','45 Vijay Nagar, Indore','P3','Mechanical Keyboard',1,2499.00),
 (1003,'C101','Rahul Sharma','12 MG Road, Indore','P2','USB-C Cable',1,299.00),
 (1003,'C101','Rahul Sharma','12 MG Road, Indore','P4','Notebook (Pack of 5)',3,250.00),
 (1003,'C101','Rahul Sharma','12 MG Road, Indore','P1','Wireless Mouse',1,599.00),
 (1004,'C103','Amit Jain','7 Palasia, Indore','P5','Laptop Stand',1,1299.00),
 (1004,'C103','Amit Jain','7 Palasia, Indore','P1','Wireless Mouse',2,599.00);

SELECT * FROM orders_1nf;

-- ======================================================================
-- Step 2 - Second Normal Form (2NF): remove partial dependencies
-- ======================================================================
USE shop_db;
-- R1(Order_ID, Customer_ID, Customer_Name, Customer_Address)   key: Order_ID
SELECT DISTINCT Order_ID, Customer_ID, Customer_Name, Customer_Address FROM orders_1nf;

-- R2(Product_ID, Product_Name, Price)                           key: Product_ID
SELECT DISTINCT Product_ID, Product_Name, Price FROM orders_1nf;

-- R3(Order_ID, Product_ID, Quantity)                            key: (Order_ID, Product_ID)
SELECT Order_ID, Product_ID, Quantity FROM orders_1nf;

-- ======================================================================
-- Step 3 - Third Normal Form (3NF): remove transitive dependencies + create final tables
-- ======================================================================
USE shop_db;
CREATE TABLE customers (
    Customer_ID       VARCHAR(5)   PRIMARY KEY,
    Customer_Name     VARCHAR(60)  NOT NULL,
    Customer_Address  VARCHAR(100) NOT NULL
);

CREATE TABLE products (
    Product_ID    VARCHAR(5)    PRIMARY KEY,
    Product_Name  VARCHAR(60)   NOT NULL,
    Price         DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    Stock_Qty     INT           NOT NULL DEFAULT 0 CHECK (Stock_Qty >= 0)
);

CREATE TABLE orders (
    Order_ID     INT         PRIMARY KEY,
    Customer_ID  VARCHAR(5)  NOT NULL,
    Order_Date   DATE        NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (Customer_ID) REFERENCES customers(Customer_ID)
);

CREATE TABLE order_items (
    Order_ID    INT        NOT NULL,
    Product_ID  VARCHAR(5) NOT NULL,
    Quantity    INT        NOT NULL CHECK (Quantity > 0),
    PRIMARY KEY (Order_ID, Product_ID),
    FOREIGN KEY (Order_ID)   REFERENCES orders(Order_ID),
    FOREIGN KEY (Product_ID) REFERENCES products(Product_ID)
);

-- populate by decomposition (projection) of the 1NF relation
INSERT INTO customers SELECT DISTINCT Customer_ID, Customer_Name, Customer_Address FROM orders_1nf;
INSERT INTO products (Product_ID, Product_Name, Price)
       SELECT DISTINCT Product_ID, Product_Name, Price FROM orders_1nf;
INSERT INTO orders (Order_ID, Customer_ID, Order_Date)
       SELECT DISTINCT Order_ID, Customer_ID, '2026-01-10' FROM orders_1nf;
INSERT INTO order_items SELECT Order_ID, Product_ID, Quantity FROM orders_1nf;

UPDATE products SET Stock_Qty = CASE Product_ID
    WHEN 'P1' THEN 50 WHEN 'P2' THEN 100 WHEN 'P3' THEN 20
    WHEN 'P4' THEN 200 WHEN 'P5' THEN 15 END;

SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;

-- ======================================================================
-- Step 4 - Verifying a lossless decomposition
-- ======================================================================
USE shop_db;
SELECT COUNT(*) AS lost_rows FROM (
    SELECT * FROM orders_1nf
    EXCEPT
    SELECT o.Order_ID, c.Customer_ID, c.Customer_Name, c.Customer_Address,
           p.Product_ID, p.Product_Name, oi.Quantity, p.Price
    FROM order_items oi
    JOIN orders    o ON o.Order_ID    = oi.Order_ID
    JOIN customers c ON c.Customer_ID = o.Customer_ID
    JOIN products  p ON p.Product_ID  = oi.Product_ID
) AS diff;

-- Foreign keys of the final schema
SELECT TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA='shop_db' AND REFERENCED_TABLE_NAME IS NOT NULL;

-- ======================================================================
-- Step 5 - Transaction 1: purchase a product and update stock (COMMIT)
-- ======================================================================
USE shop_db;
SELECT Product_ID, Product_Name, Stock_Qty FROM products WHERE Product_ID = 'P2';

START TRANSACTION;
SELECT Stock_Qty FROM products WHERE Product_ID = 'P2' FOR UPDATE;   -- lock the row
INSERT INTO orders (Order_ID, Customer_ID, Order_Date) VALUES (1005, 'C102', '2026-01-15');
INSERT INTO order_items VALUES (1005, 'P2', 2);
UPDATE products SET Stock_Qty = Stock_Qty - 2 WHERE Product_ID = 'P2';
COMMIT;

SELECT Product_ID, Product_Name, Stock_Qty FROM products WHERE Product_ID = 'P2';
SELECT * FROM order_items WHERE Order_ID = 1005;

-- ======================================================================
-- Step 6 - Transaction 2: insufficient stock (ROLLBACK)
-- ======================================================================
USE shop_db;
START TRANSACTION;
INSERT INTO orders (Order_ID, Customer_ID, Order_Date) VALUES (1006, 'C103', '2026-01-16');
INSERT INTO order_items VALUES (1006, 'P5', 25);
UPDATE products SET Stock_Qty = Stock_Qty - 25 WHERE Product_ID = 'P5';   -- fails: stock would be -10
ROLLBACK;

SELECT COUNT(*) AS order_1006_exists FROM orders WHERE Order_ID = 1006;
SELECT Product_ID, Stock_Qty FROM products WHERE Product_ID = 'P5';

-- ======================================================================
-- Step 7 - Transaction 3: SAVEPOINT (partial rollback)
-- ======================================================================
USE shop_db;
START TRANSACTION;
INSERT INTO orders (Order_ID, Customer_ID, Order_Date) VALUES (1007, 'C101', '2026-01-17');
INSERT INTO order_items VALUES (1007, 'P1', 1);
UPDATE products SET Stock_Qty = Stock_Qty - 1 WHERE Product_ID = 'P1';
SAVEPOINT item1_done;

INSERT INTO order_items VALUES (1007, 'P3', 1);
UPDATE products SET Stock_Qty = Stock_Qty - 1 WHERE Product_ID = 'P3';
SELECT * FROM order_items WHERE Order_ID = 1007;                       -- two items

ROLLBACK TO SAVEPOINT item1_done;                                       -- customer changes mind about P3
COMMIT;

SELECT * FROM order_items WHERE Order_ID = 1007;                       -- only P1 remains
SELECT Product_ID, Stock_Qty FROM products WHERE Product_ID IN ('P1','P3');
