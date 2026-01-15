CREATE TABLE accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_name VARCHAR(50) NOT NULL,
    balance DECIMAL(10,2) NOT NULL CHECK (balance >= 0)
);

INSERT INTO accounts (account_name, balance) VALUES
('Nguyễn Văn An', 1000.00),
('Trần Thị Bảy', 500.00);
SELECT * FROM accounts;

DELIMITER $$
CREATE PROCEDURE transfer_money(
    IN from_account INT,
    IN to_account INT,
    IN amount DECIMAL(10,2)
)
BEGIN
    DECLARE from_balance DECIMAL(10,2);
    DECLARE exit handler FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    -- Lấy số dư tài khoản gửi
    SELECT balance
    INTO from_balance
    FROM accounts
    WHERE account_id = from_account
    FOR UPDATE;

    -- Kiểm tra số dư
    IF from_balance >= amount THEN

        -- Trừ tiền tài khoản gửi
        UPDATE accounts
        SET balance = balance - amount
        WHERE account_id = from_account;

        -- Cộng tiền tài khoản nhận
        UPDATE accounts
        SET balance = balance + amount
        WHERE account_id = to_account;

        COMMIT;

    ELSE
        ROLLBACK;
    END IF;
END$$
DELIMITER ;

CALL transfer_money(1, 2, 200.00);
SELECT * FROM accounts;