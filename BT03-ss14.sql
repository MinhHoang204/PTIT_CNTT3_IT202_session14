CREATE TABLE company_funds (
    fund_id INT PRIMARY KEY AUTO_INCREMENT,
    balance DECIMAL(15,2) NOT NULL -- Số dư quỹ công ty
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(50) NOT NULL,   -- Tên nhân viên
    salary DECIMAL(10,2) NOT NULL    -- Lương nhân viên
);

CREATE TABLE payroll (
    payroll_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT,                      -- ID nhân viên (FK)
    salary DECIMAL(10,2) NOT NULL,   -- Lương được nhận
    pay_date DATE NOT NULL,          -- Ngày nhận lương
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);


INSERT INTO company_funds (balance) VALUES (50000.00);

INSERT INTO employees (emp_name, salary) VALUES
('Nguyễn Văn An', 5000.00),
('Trần Thị Bốn', 4000.00),
('Lê Văn Cường', 3500.00),
('Hoàng Thị Dung', 4500.00),
('Phạm Văn Em', 3800.00);

DELIMITER $$
CREATE PROCEDURE pay_salary(
    IN p_emp_id INT
)
BEGIN
    DECLARE v_salary DECIMAL(10,2);
    DECLARE v_fund_balance DECIMAL(15,2);
    DECLARE bank_status INT DEFAULT 1; -- 1: OK, 0: lỗi ngân hàng

    -- Nếu có lỗi SQL → rollback
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    -- Lấy lương nhân viên
    SELECT salary
    INTO v_salary
    FROM employees
    WHERE emp_id = p_emp_id;

    -- Lấy số dư quỹ (khóa dòng)
    SELECT balance
    INTO v_fund_balance
    FROM company_funds
    WHERE fund_id = 1
    FOR UPDATE;

    -- Kiểm tra quỹ
    IF v_fund_balance < v_salary THEN
        ROLLBACK;
    ELSE
        -- Trừ tiền quỹ
        UPDATE company_funds
        SET balance = balance - v_salary
        WHERE fund_id = 1;

        -- Ghi bảng lương
        INSERT INTO payroll (emp_id, salary, pay_date)
        VALUES (p_emp_id, v_salary, CURDATE());

        -- Giả lập kiểm tra hệ thống ngân hàng
        IF bank_status = 0 THEN
            ROLLBACK;
        ELSE
            COMMIT;
        END IF;
    END IF;

END$$
DELIMITER ;

CALL pay_salary(1);
SELECT * FROM company_funds;
SELECT * FROM payroll;