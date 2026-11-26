--1
BEGIN;
UPDATE products SET quantity = quantity - 5 WHERE name = 'Ноутбук';
INSERT INTO order_history (product_id, quantity_changed, notes)
VALUES (1, -5, 'Продажа 5 ноутбуков');
COMMIT;
SELECT * FROM products WHERE product_id = 1;               
SELECT * FROM order_history WHERE product_id = 1;        

--2
BEGIN;
INSERT INTO order_history (product_id, quantity_changed) VALUES (2, -100);
UPDATE products SET quantity = quantity - 100 WHERE product_id = 2;
ROLLBACK;
SELECT * FROM products WHERE product_id = 2;              
SELECT * FROM order_history WHERE product_id = 2;         
SELECT * FROM order_history WHERE product_id = 1;          

--3
BEGIN;
UPDATE products SET quantity = quantity - 2 WHERE name = 'Ноутбук';
ROLLBACK;
SELECT quantity FROM products WHERE name = 'Ноутбук';      

