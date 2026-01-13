Create Database ss10_ex05 ;
Use ss10_ex05;

-- Tạo bảng đơn hàng
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100),
    total_amount DECIMAL(10, 2),
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50)
);

-- Tạo bảng nhật ký thay đổi
CREATE TABLE order_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    old_status VARCHAR(50),
    new_status VARCHAR(50),
    log_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id)
);

DELIMITER //

CREATE TRIGGER after_order_status_update
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO order_logs (order_id, old_status, new_status)
        VALUES (OLD.id, OLD.status, NEW.status);
    END IF;
END //

DELIMITER ;

INSERT INTO orders (customer_name, total_amount, status) 
VALUES ('Nguyen Van A', 150.00, 'Pending');
UPDATE orders SET status = 'Shipping' WHERE id = 1;
UPDATE orders SET customer_name = 'Nguyen Van B' WHERE id = 1;
SELECT * FROM order_logs;
