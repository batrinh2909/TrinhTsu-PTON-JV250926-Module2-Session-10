CREATE DATABASE ss10_ex01;
USE ss10_ex01;

-- Bước 1 tạo bảng Products
CREATE TABLE Products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    quantity INT NOT NULL
);

-- Bước 1 tạo bảng InventoryChanges
CREATE TABLE InventoryChanges (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    old_quantity INT NOT NULL,
    new_quantity INT NOT NULL,
    change_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES Products(id)
);


-- Bước 3 tạo trigger AfterProductUpdate
DELIMITER //

CREATE TRIGGER AfterProductUpdate
AFTER UPDATE ON Products
FOR EACH ROW
BEGIN
    -- Ghi lại thông tin thay đổi vào bảng InventoryChanges
    INSERT INTO InventoryChanges (product_id, old_quantity, new_quantity)
    VALUES (NEW.id, OLD.quantity, NEW.quantity);
END //

DELIMITER ;

-- Bước 4 thêm dữ liệu vào bảng Products

INSERT INTO Products (name, quantity) VALUES
('Product A', 100),
('Product B', 150),
('Product C', 200);

-- Bước 5 
-- Cập nhật số lượng cho Product A từ 100 sang 120
UPDATE Products SET quantity = 120 WHERE name = 'Product A';

-- Cập nhật số lượng cho Product B từ 150 sang 130
UPDATE Products SET quantity = 130 WHERE name = 'Product B';


-- Bước 6 : Kiểm tra kết quả
SELECT * FROM InventoryChanges;

-- ex02
INSERT INTO Products (name, quantity) VALUES
('Iphone 15', 5),
('Iphone 16', 15),
('Iphone 17', 8),
('Iphone 18', 12);

-- Bước 2 tọa trigger BeforeProductDelete
DELIMITER //

CREATE TRIGGER BeforeProductDelete
BEFORE DELETE ON Products
FOR EACH ROW
BEGIN
    -- Kiểm tra số lượng sản phẩm
    IF OLD.quantity > 10 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cannot delete product with quantity greater than 10.';
    END IF;
END //

DELIMITER ;


-- B3 thử xóa sản phẩm với số lượng <= 10 
DELETE FROM Products WHERE name = 'Iphone 15';  -- Sẽ thành công

-- B4 thử xóa sản phẩm với số lượng > 10 
DELETE FROM Products WHERE name = 'Iphone 16';  -- Sẽ bị lỗi

-- ex03
DELIMITER //
	create trigger BeforeInsertProduct  
    before insert on products
    for each row
    begin
		if new.quantity < 0 
			then signal sqlstate '45000'
				set message_text = 'Không thể thêm mới sản phâm khi quantity < 0';
        end if ;
    end ;
//
DELIMITER ;

-- Bước 3 thêm mới 1 sản phẩm để kiểm tra
INSERT INTO Products (name, quantity)
 VALUES("Iphone 20", -10);
 
 -- ex04
 -- B1 : Thêm 2 bảng
-- Tạo bảng employees
CREATE TABLE employees (
    id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(15)
);

-- Tạo bảng salary_log
CREATE TABLE salary_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    old_salary DECIMAL(10, 2) NOT NULL,
    new_salary DECIMAL(10, 2) NOT NULL,
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(id)
);

-- B2 : thêm 10 bản ghi vào bảng employees
INSERT INTO employees (first_name, last_name, salary, email, phone_number) VALUES
('Alice', 'Smith', 5000.00, 'alice@example.com', '1234567890'),
('Bob', 'Johnson', 6000.00, 'bob@example.com', '1234567891'),
('Charlie', 'Williams', 5500.00, 'charlie@example.com', '1234567892'),
('Diana', 'Brown', 4500.00, 'diana@example.com', '1234567893'),
('Edward', 'Jones', 7000.00, 'edward@example.com', '1234567894'),
('Fiona', 'Garcia', 4800.00, 'fiona@example.com', '1234567895'),
('George', 'Martinez', 5200.00, 'george@example.com', '1234567896'),
('Hannah', 'Davis', 6000.00, 'hannah@example.com', '1234567897'),
('Ian', 'Miller', 5800.00, 'ian@example.com', '1234567898'),
('Jane', 'Wilson', 7500.00, 'jane@example.com', '1234567899');

-- Tạo trigger trg_after_update_salary
DELIMITER //

CREATE TRIGGER trg_after_update_salary
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    -- Ghi lại thông tin thay đổi vào bảng salary_log
    INSERT INTO salary_log (employee_id, old_salary, new_salary)
    VALUES (OLD.id, OLD.salary, NEW.salary);
END //

DELIMITER ;

-- Kiểm tra trigger
UPDATE employees SET salary = 6000.00 WHERE id = 1;  -- Cập nhật lương cho Alice
UPDATE employees SET salary = 7000.00 WHERE id = 2;  -- Cập nhật lương cho Bob

-- Xem kết quả
SELECT * FROM salary_log;