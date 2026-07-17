
DROP DATABASE IF EXISTS shopsphere_db;
CREATE DATABASE shopsphere_db;
USE shopsphere_db;

CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    role ENUM('Customer', 'Admin', 'Support', 'Inventory_Manager') DEFAULT 'Customer',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_email CHECK (email LIKE '%@%.%')
);

CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category_id INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0.00),
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE RESTRICT
);

CREATE TABLE Cart (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

CREATE TABLE Cart_Items (
    cart_item_id INT AUTO_INCREMENT PRIMARY KEY,
    cart_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    UNIQUE(cart_id, product_id),
    FOREIGN KEY (cart_id) REFERENCES Cart(cart_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (total_amount >= 0.00),
    status ENUM('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled') DEFAULT 'Pending',
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE RESTRICT
);

CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0.00),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE RESTRICT
);

CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount >= 0.00),
    payment_method ENUM('Credit_Card', 'Debit_Card', 'PayPal', 'UPI', 'Stripe') NOT NULL,
    status ENUM('Pending', 'Completed', 'Failed', 'Refunded') DEFAULT 'Pending',
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);

CREATE TABLE Reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
);

CREATE TABLE Wishlist (
    wishlist_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
);

CREATE TABLE Audit_Logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    action_type VARCHAR(50) NOT NULL,
    table_name VARCHAR(50) NOT NULL,
    record_id INT NOT NULL,
    action_by VARCHAR(100) DEFAULT 'SYSTEM',
    old_value TEXT,
    new_value TEXT,
    action_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Product_Price_History (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
);

CREATE INDEX idx_products_name ON Products(product_name);
CREATE INDEX idx_orders_date ON Orders(order_date);

/* =============================================================================
   MODULE 4: DATA INJECTION
============================================================================= */
INSERT INTO Categories VALUES 
(1,'Electronics','Gadgets'),(2,'Clothing','Apparel'),(3,'Home & Kitchen','Cookware'),(4,'Books','Literature'),(5,'Beauty','Cosmetics');

INSERT INTO Users (user_id, username, email, password_hash, first_name, last_name, role, created_at) VALUES
(1,'johndoe','john.doe@email.com','h1','John','Doe','Customer','2026-01-10'),(2,'janesmith','jane.smith@email.com','h1','Jane','Smith','Customer','2026-02-14'),
(3,'aliceb','alice.brown@email.com','h1','Alice','Brown','Customer','2026-02-20'),(4,'bobm','bob.marley@email.com','h1','Bob','Marley','Customer','2026-03-01'),
(5,'charlie_g','charlie.g@email.com','h1','Charlie','Green','Customer','2026-03-05'),(6,'david_h','david.h@email.com','h1','David','Harris','Customer','2026-04-12'),
(7,'emily_w','emily.w@email.com','h1','Emily','White','Customer','2026-05-02'),(8,'frank_m','frank.m@email.com','h1','Frank','Miller','Customer','2026-05-18'),
(9,'grace_k','grace.k@email.com','h1','Grace','King','Customer','2026-06-01'),(10,'henry_c','henry.c@email.com','h1','Henry','Clark','Customer','2026-06-15'),
(11,'ian_d','ian.d@email.com','h1','Ian','Davis','Customer','2026-06-20'),(12,'julia_r','julia.r@email.com','h1','Julia','Roberts','Customer','2026-07-01'),
(13,'kevin_t','kevin.t@email.com','h1','Kevin','Turner','Customer','2026-07-05'),(14,'laura_b','laura.b@email.com','h1','Laura','Baker','Customer','2026-07-10'),
(15,'michael_p','michael.p@email.com','h1','Michael','Page','Customer','2026-07-12'),(16,'nancy_a','nancy.a@email.com','h1','Nancy','Adams','Customer','2026-07-14'),
(17,'oscar_w','oscar.w@email.com','h1','Oscar','Wright','Customer','2026-07-15'),(18,'admin_s','steve.admin@shopsphere.com','ad','Steve','Jobs','Admin','2026-01-01'),
(19,'inv_sam','sam.inv@shopsphere.com','mg','Sam','Walton','Inventory_Manager','2026-01-02'),(20,'sup_anna','anna.sup@shopsphere.com','su','Anna','Kendrick','Support','2026-01-03');

INSERT INTO Products (product_id, product_name, category_id, price, stock_quantity) VALUES
(1,'iPhone 15 Pro',1,999.99,15),(2,'Samsung Galaxy S24',1,899.99,20),(3,'Sony WH-1000XM5',1,399.99,25),(4,'MacBook Air M3',1,1099.99,10),
(5,'Dell XPS 13',1,999.99,2),(6,'Logitech MX Master 3S',1,99.99,50),(7,'Leather Jacket',2,149.99,30),(8,'Slim Fit Denim Jeans',2,49.99,60),
(9,'Running Sneakers',2,79.99,45),(10,'Cotton T-Shirt Black',2,19.99,100),(11,'Winter Woolen Scarf',2,24.99,0),(12,'Air Fryer Max',3,129.99,12),
(13,'Blender Pro 1000W',3,89.99,18),(14,'Non-Stick Cookware Set',3,159.99,8),(15,'Ceramic Coffee Mug',3,14.99,120),(16,'Ergonomic Office Chair',3,249.99,5),
(17,'The SQL Playbook',4,39.99,40),(18,'Introduction to Algorithms',4,89.99,15),(19,'The Great Gatsby',4,12.50,50),(20,'Atomic Habits',4,18.00,75),
(21,'Sapiens',4,22.00,35),(22,'Matte Red Lipstick',5,25.00,40),(23,'Hydrating Serum',5,35.00,30),(24,'Sunscreen SPF 50',5,19.99,65),
(25,'Clay Face Mask',5,14.50,0),(26,'Electric Shaver Pro',5,89.99,14),(27,'Anker Power Bank',1,45.00,80),(28,'Hoodie Oversized',2,39.99,35),
(29,'Stainless Steel Water Bottle',3,21.99,90),(30,'Data Science Handbook',4,49.99,12);

INSERT INTO Orders (order_id, user_id, order_date, total_amount, status) VALUES
(1,1,'2026-02-15',1099.98,'Delivered'),(2,2,'2026-02-20',899.99,'Delivered'),(3,3,'2026-03-10',119.98,'Delivered'),(4,4,'2026-03-15',1219.98,'Delivered'),
(5,5,'2026-04-01',149.99,'Delivered'),(6,1,'2026-04-20',39.99,'Delivered'),(7,6,'2026-05-10',219.98,'Delivered'),(8,7,'2026-05-15',39.99,'Delivered'),
(9,8,'2026-06-02',124.98,'Delivered'),(10,9,'2026-06-18',249.99,'Delivered'),(11,10,'2026-06-22',39.99,'Shipped'),(12,11,'2026-07-02',129.99,'Processing'),
(13,12,'2026-07-05',35.00,'Pending'),(14,13,'2026-07-10',104.98,'Pending'),(15,1,'2026-07-12',45.00,'Completed'),(16,2,'2026-07-14',19.99,'Completed'),
(17,3,'2026-07-15',14.99,'Pending'),(18,4,'2026-07-16',999.99,'Pending'),(19,6,'2026-07-17',139.98,'Pending'),(20,7,'2026-07-17',89.99,'Pending');

INSERT INTO Order_Items (order_id, product_id, quantity, unit_price) VALUES
(1,1,1,999.99),(1,6,1,99.99),(2,2,1,899.99),(3,8,1,49.99),(3,9,1,79.99),(4,4,1,1099.99),(4,12,1,129.99),(5,7,1,149.99),(6,17,1,39.99),(7,13,1,89.99),
(7,12,1,129.99),(8,28,1,39.99),(9,9,1,79.99),(9,27,1,45.00),(10,16,1,249.99),(11,17,1,39.99),(12,12,1,129.99),(13,23,1,35.00),(14,9,1,79.99),
(14,22,1,25.00),(15,27,1,45.00),(16,24,1,19.99),(17,15,1,14.99),(18,5,1,999.99),(19,6,1,99.99),(19,28,1,39.99),(20,26,1,89.99),(1,10,2,19.99),
(2,15,1,14.99),(3,20,3,18.00),(4,19,2,12.50),(5,24,1,19.99),(6,21,1,22.00),(7,29,2,21.99),(8,30,1,49.99),(9,10,1,19.99),(10,15,5,14.99),
(11,20,1,18.00),(12,25,1,14.50),(13,22,2,25.00),(14,24,1,19.99),(15,6,1,99.99),(16,10,2,19.99),(17,14,1,159.99),(18,18,1,89.99),(19,19,1,12.50),
(20,17,1,39.99),(1,27,1,45.00),(2,29,1,21.99),(3,30,1,49.99),(4,15,2,14.99);

INSERT INTO Payments (order_id, amount, payment_method, status) VALUES
(1,1099.98,'Credit_Card','Completed'),(2,899.99,'PayPal','Completed'),(3,119.98,'UPI','Completed'),(4,1219.98,'Stripe','Completed'),
(5,149.99,'Debit_Card','Completed'),(6,39.99,'Credit_Card','Completed'),(7,219.98,'UPI','Completed'),(8,39.99,'PayPal','Completed'),
(9,124.98,'Credit_Card','Completed'),(10,249.99,'Stripe','Completed'),(11,39.99,'Debit_Card','Completed'),(12,129.99,'UPI','Completed'),
(13,35.00,'PayPal','Pending'),(14,104.98,'Credit_Card','Pending'),(15,45.00,'UPI','Completed'),(16,19.99,'Stripe','Completed'),
(17,14.99,'Debit_Card','Pending'),(18,999.99,'Credit_Card','Pending'),(19,139.98,'UPI','Pending'),(20,89.99,'PayPal','Failed');

INSERT INTO Reviews (user_id, product_id, rating, comment) VALUES
(1,1,5,'Great'),(2,2,4,'Good'),(3,8,4,'Nice'),(4,4,5,'Perfect'),(5,7,5,'Amazing'),(6,13,3,'OK'),(7,28,4,'Comfy'),(8,9,5,'Lightweight'),
(9,16,5,'Excellent'),(10,17,5,'Awesome'),(11,12,4,'Neat'),(12,23,5,'Hydrating'),(13,22,2,'Bad color'),(14,6,5,'Superb'),(15,27,4,'Solid'),
(16,24,4,'No whitecast'),(1,6,4,'Nice second purchase'),(2,15,3,'Regular'),(3,20,5,'Lifesaver'),(4,19,4,'Classic'),(5,24,5,'Daily use'),
(6,21,5,'Deep insight'),(7,29,4,'Cold'),(8,30,5,'Dense book'),(9,10,4,'Soft cotton');

INSERT INTO Wishlist (user_id, product_id) VALUES
(1,4),(1,14),(2,1),(3,2),(4,6),(5,10),(6,20),(7,15),(8,3),(9,4),(10,5),(11,12),(12,17),(13,26),(14,27),(15,28),(16,29),(1,30),(2,23),(3,24);

/* =============================================================================
   MODULE 5 & 6: CRUD OPERATIONS & METRICS DASHBOARD (15 BUSINESS QUERIES)
============================================================================= */
INSERT INTO Users (username, email, password_hash, first_name, last_name) VALUES ('tony','tony@stark.com','j123','Tony','Stark');
UPDATE Products SET price = 949.99 WHERE product_name = 'iPhone 15 Pro';
DELETE FROM Wishlist WHERE product_id = 11;

-- Consolidated Financial Performance Metrics Block
SELECT 
    (SELECT IFNULL(SUM(amount), 0.00) FROM Payments WHERE DATE(payment_date) = CURDATE() AND status = 'Completed') AS today_revenue,
    (SELECT COUNT(CASE WHEN status = 'Cancelled' THEN 1 END) * 100.0 / COUNT(*) FROM Orders) AS order_cancellation_rate,
    (SELECT ROUND(AVG(total_amount), 2) FROM Orders) AS avg_order_value;

-- Multi-row structural business analytical questions
SELECT * FROM Orders WHERE user_id = 1;
SELECT product_name, stock_quantity FROM Products WHERE stock_quantity < 5;
SELECT user_id, username FROM Users WHERE role = 'Customer' AND user_id NOT IN (SELECT DISTINCT user_id FROM Orders);
SELECT status, COUNT(*) FROM Orders GROUP BY status;
SELECT payment_method, COUNT(*) FROM Payments GROUP BY payment_method ORDER BY 2 DESC;
SELECT role, COUNT(*) FROM Users GROUP BY role;
SELECT product_id, product_name FROM Products WHERE product_id NOT IN (SELECT DISTINCT product_id FROM Reviews);

-- Advanced Top Ranking Segment Queries
SELECT p.product_name, SUM(oi.quantity) FROM Order_Items oi JOIN Products p ON oi.product_id = p.product_id GROUP BY p.product_id ORDER BY 2 DESC LIMIT 1;
SELECT c.category_name, SUM(oi.quantity * oi.unit_price) FROM Order_Items oi JOIN Products p ON oi.product_id = p.product_id JOIN Categories c ON p.category_id = c.category_id GROUP BY c.category_id ORDER BY 2 DESC LIMIT 1;
SELECT p.product_name, ROUND(AVG(r.rating), 2) FROM Reviews r JOIN Products p ON r.product_id = p.product_id GROUP BY p.product_id;
SELECT u.username, SUM(o.total_amount) FROM Orders o JOIN Users u ON o.user_id = u.user_id WHERE o.status != 'Cancelled' GROUP BY u.user_id ORDER BY 2 DESC LIMIT 3;
SELECT p.product_name, COUNT(w.wishlist_id) FROM Wishlist w JOIN Products p ON w.product_id = p.product_id GROUP BY p.product_id ORDER BY 2 DESC;

/* =============================================================================
   MODULE 7 & 8: 10 RELATIONAL JOINS & 10 COMPLEX SUBQUERIES
============================================================================= */
SELECT o.order_id, u.username, p.product_name, oi.quantity FROM Order_Items oi INNER JOIN Orders o ON oi.order_id = o.order_id INNER JOIN Users u ON o.user_id = u.user_id INNER JOIN Products p ON oi.product_id = p.product_id;
SELECT c.category_name, p.product_name FROM Categories c LEFT JOIN Products p ON c.category_id = p.category_id;
SELECT o.order_id, p.amount, p.status FROM Orders o RIGHT JOIN Payments p ON o.order_id = p.order_id;
SELECT u.username, r.rating FROM Users u LEFT JOIN Reviews r ON u.user_id = r.user_id UNION SELECT u.username, r.rating FROM Users u RIGHT JOIN Reviews r ON u.user_id = r.user_id;
SELECT u.username, p.product_name, c.category_name, r.rating FROM Reviews r JOIN Users u ON r.user_id = u.user_id JOIN Products p ON r.product_id = p.product_id JOIN Categories c ON p.category_id = c.category_id;
SELECT p.product_name, SUM(oi.quantity * oi.unit_price) AS sales FROM Order_Items oi JOIN Products p ON oi.product_id = p.product_id GROUP BY p.product_id HAVING sales > 500;
SELECT p.product_name FROM Products p LEFT JOIN Order_Items oi ON p.product_id = oi.product_id WHERE oi.order_item_id IS NULL;
SELECT u.username, p.product_name, ci.quantity FROM Users u JOIN Cart c ON u.user_id = c.user_id JOIN Cart_Items ci ON c.cart_id = ci.cart_id JOIN Products p ON ci.product_id = p.product_id;
SELECT o.order_id, u.first_name, o.total_amount FROM Orders o JOIN Users u ON o.user_id = u.user_id JOIN Payments p ON o.order_id = p.order_id WHERE p.status = 'Pending';
SELECT u.email, p.product_name FROM Wishlist w JOIN Users u ON w.user_id = u.user_id JOIN Products p ON w.product_id = p.product_id;

-- Deep Subqueries
SELECT product_name, price FROM Products WHERE price > (SELECT AVG(price) FROM Products);
SELECT u.username FROM Users u WHERE (SELECT SUM(total_amount) FROM Orders WHERE user_id = u.user_id) > (SELECT AVG(total_amount) FROM Orders);
SELECT product_name FROM Products WHERE product_id NOT IN (SELECT DISTINCT product_id FROM Order_Items);
SELECT user_id, total_amount FROM Orders WHERE total_amount >= ALL (SELECT total_amount FROM Orders);
SELECT product_name, stock_quantity FROM Products WHERE stock_quantity > (SELECT AVG(stock_quantity) FROM Products);
SELECT username FROM Users u WHERE EXISTS (SELECT 1 FROM Reviews WHERE user_id = u.user_id AND rating <= 2);
SELECT AVG(c) FROM (SELECT COUNT(*) AS c FROM Order_Items GROUP BY order_id) AS sub;
SELECT product_name, (SELECT MAX(price) FROM Products) - price AS gap FROM Products;
SELECT product_name FROM Products WHERE category_id IN (SELECT category_id FROM Categories WHERE category_name = 'Electronics');
SELECT u.username, (SELECT MAX(order_date) FROM Orders WHERE user_id = u.user_id) FROM Users u;

/* =============================================================================
   MODULE 9 & 10: METRIC VIEWS & ENTERPRISE STORED PROCEDURES
============================================================================= */
CREATE OR REPLACE VIEW vw_customer_order_summary AS SELECT u.user_id, u.username, COUNT(o.order_id) AS total_orders, IFNULL(SUM(o.total_amount), 0.00) AS ltv FROM Users u LEFT JOIN Orders o ON u.user_id = o.user_id GROUP BY u.user_id;
CREATE OR REPLACE VIEW vw_product_sales_summary AS SELECT p.product_id, p.product_name, IFNULL(SUM(oi.quantity), 0) AS sold, IFNULL(SUM(oi.quantity * oi.unit_price), 0.00) AS revenue FROM Products p LEFT JOIN Order_Items oi ON p.product_id = oi.product_id GROUP BY p.product_id;
CREATE OR REPLACE VIEW vw_customer_payment_history AS SELECT p.payment_id, o.order_id, u.username, p.amount, p.status FROM Payments p JOIN Orders o ON p.order_id = o.order_id JOIN Users u ON o.user_id = u.user_id;
CREATE OR REPLACE VIEW vw_low_stock_products AS SELECT product_id, product_name, stock_quantity FROM Products WHERE stock_quantity < 5;

DELIMITER $$
CREATE PROCEDURE sp_add_product(IN n VARCHAR(150), IN c INT, IN p DECIMAL(10,2), IN s INT) BEGIN INSERT INTO Products(product_name,category_id,price,stock_quantity) VALUES (n,c,p,s); END$$
CREATE PROCEDURE sp_get_customer_orders(IN u INT) BEGIN SELECT * FROM Orders WHERE user_id = u; END$$
CREATE PROCEDURE sp_calculate_spending(IN u INT, OUT s DECIMAL(10,2)) BEGIN SELECT IFNULL(SUM(total_amount),0.00) INTO s FROM Orders WHERE user_id = u AND status!='Cancelled'; END$$
CREATE PROCEDURE sp_get_low_stock() BEGIN SELECT * FROM Products WHERE stock_quantity < 5; END$$
CREATE PROCEDURE sp_create_order_record(IN u INT, IN a DECIMAL(10,2), OUT o INT) BEGIN INSERT INTO Orders(user_id,total_amount,status) VALUES(u,a,'Pending'); SET o = LAST_INSERT_ID(); END$$
DELIMITER ;

/* =============================================================================
   MODULE 11 & 12: DATA AUDIT TRIGGERS & WORKFLOW TRANSACTIONS
============================================================================= */
DELIMITER $$
CREATE TRIGGER tr_after_user_insert AFTER INSERT ON Users FOR EACH ROW BEGIN INSERT INTO Audit_Logs (action_type, table_name, record_id, new_value) VALUES ('INSERT', 'Users', NEW.user_id, NEW.username); END$$
CREATE TRIGGER tr_before_user_delete BEFORE DELETE ON Users FOR EACH ROW BEGIN INSERT INTO Audit_Logs (action_type, table_name, record_id, old_value) VALUES ('DELETE', 'Users', OLD.user_id, OLD.username); END$$
CREATE TRIGGER tr_after_product_price_update AFTER UPDATE ON Products FOR EACH ROW BEGIN IF OLD.price <> NEW.price THEN INSERT INTO Product_Price_History (product_id, old_price, new_price) VALUES (NEW.product_id, OLD.price, NEW.price); END IF; END$$
CREATE TRIGGER tr_before_payment_update BEFORE UPDATE ON Payments FOR EACH ROW BEGIN IF OLD.status = 'Completed' AND NEW.status = 'Failed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Settled entries frozen.'; END IF; END$$
DELIMITER ;

-- Transaction Safety Scope Workflow 
START TRANSACTION;
INSERT INTO Orders (user_id, total_amount, status) VALUES (1, 999.99, 'Pending');
SET @current_order_id = LAST_INSERT_ID();
SAVEPOINT order_init;
INSERT INTO Order_Items (order_id, product_id, quantity, unit_price) VALUES (@current_order_id, 5, 1, 999.99);
UPDATE Products SET stock_quantity = stock_quantity - 1 WHERE product_id = 5 AND stock_quantity >= 1;
INSERT INTO Payments (order_id, amount, payment_method, status) VALUES (@current_order_id, 999.99, 'Credit_Card', 'Completed');
COMMIT;

/* =============================================================================
   MODULE 13 & 14: STRINGS & DATES COMPACT PARSERS
============================================================================= */
SELECT UPPER(last_name), LOWER(username), CONCAT(first_name, ' ', last_name), SUBSTRING_INDEX(email, '@', -1), LENGTH(password_hash), REPLACE(product_name, 'Pro', 'Professional'), TRIM(product_name), LPAD(order_id, 8, '0'), LEFT(first_name, 1), INSTR(username, 'john') FROM Users JOIN Products JOIN Orders LIMIT 1;
SELECT CURDATE(), NOW(), DATE_SUB('2026-07-17', INTERVAL 30 DAY), MONTH(order_date), YEAR(created_at), DATEDIFF(NOW(), order_date), DATE_FORMAT(order_date, '%Y-%b-%d'), DAYNAME(order_date), LAST_DAY(order_date), EXTRACT(HOUR FROM order_date) FROM Orders JOIN Users LIMIT 1;

/* =============================================================================
   MODULE 15: ACCESS SECURITY CONTROLS (DCL)
============================================================================= */
CREATE USER IF NOT EXISTS 'admin_u'@'localhost' IDENTIFIED BY 'AdminPass1!';
CREATE USER IF NOT EXISTS 'inv_m'@'localhost' IDENTIFIED BY 'InvPass1!';
CREATE USER IF NOT EXISTS 'sup_s'@'localhost' IDENTIFIED BY 'SupPass1!';

GRANT ALL PRIVILEGES ON shopsphere_db.* TO 'admin_u'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON shopsphere_db.Products TO 'inv_m'@'localhost';
GRANT SELECT, UPDATE ON shopsphere_db.Orders TO 'sup_s'@'localhost';
FLUSH PRIVILEGES;