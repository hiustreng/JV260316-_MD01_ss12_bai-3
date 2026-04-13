CREATE TABLE products (
                          product_id SERIAL PRIMARY KEY,
                          name VARCHAR(50),
                          stock INT
);
CREATE TABLE sales (
                       sale_id SERIAL PRIMARY KEY,
                       product_id INT REFERENCES products(product_id),
                       quantity INT
);
INSERT INTO products (name, stock) VALUES ('Laptop Dell', 10);
CREATE OR REPLACE FUNCTION update_stock_after_sale()
    RETURNS TRIGGER AS $$
BEGIN
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_update_stock
    AFTER INSERT ON sales
    FOR EACH ROW
EXECUTE FUNCTION update_stock_after_sale();
SELECT * FROM products;
INSERT INTO sales (product_id, quantity) VALUES (1, 3);
SELECT * FROM products;
ALTER TABLE products ADD COLUMN price NUMERIC;

UPDATE products SET price = 20000000 WHERE product_id = 1; -- Ví dụ 20 triệu
UPDATE products SET price = 15000000 WHERE product_id = 2; -- Ví dụ 15 triệu

CREATE TABLE orders (
                        order_id SERIAL PRIMARY KEY,
                        product_id INT REFERENCES products(product_id),
                        quantity INT,
                        total_amount NUMERIC
);
CREATE TRIGGER trg_before_insert_order
    BEFORE INSERT ON orders
    FOR EACH ROW
EXECUTE FUNCTION fn_calculate_total_amount();

INSERT INTO orders (product_id, quantity) VALUES (1, 2);

INSERT INTO orders (product_id, quantity) VALUES (2, 3);

SELECT * FROM orders;