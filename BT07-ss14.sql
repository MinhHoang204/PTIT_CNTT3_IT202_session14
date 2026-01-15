ALTER TABLE users
ADD COLUMN following_count INT DEFAULT 0,
ADD COLUMN followers_count INT DEFAULT 0;

CREATE TABLE IF NOT EXISTS followers (
    follower_id INT NOT NULL,
    followed_id INT NOT NULL,
    PRIMARY KEY (follower_id, followed_id),
    FOREIGN KEY (follower_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (followed_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS follow_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    follower_id INT,
    followed_id INT,
    error_message VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$
CREATE PROCEDURE sp_follow_user(
    IN p_follower_id INT,
    IN p_followed_id INT
)
BEGIN
    DECLARE v_count INT;

    -- Handler lỗi SQL
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        INSERT INTO follow_log(follower_id, followed_id, error_message)
        VALUES (p_follower_id, p_followed_id, 'SQL Exception xảy ra');
    END;

    START TRANSACTION;

    -- 1. Kiểm tra user tồn tại
    SELECT COUNT(*) INTO v_count
    FROM users
    WHERE user_id IN (p_follower_id, p_followed_id);

    IF v_count < 2 THEN
        INSERT INTO follow_log(follower_id, followed_id, error_message)
        VALUES (p_follower_id, p_followed_id, 'User không tồn tại');
        ROLLBACK;
    
    -- 2. Không cho tự follow
    ELSEIF p_follower_id = p_followed_id THEN
        INSERT INTO follow_log(follower_id, followed_id, error_message)
        VALUES (p_follower_id, p_followed_id, 'Không thể tự follow chính mình');
        ROLLBACK;

    -- 3. Kiểm tra đã follow chưa
    ELSEIF EXISTS (
        SELECT 1 FROM followers
        WHERE follower_id = p_follower_id
          AND followed_id = p_followed_id
    ) THEN
        INSERT INTO follow_log(follower_id, followed_id, error_message)
        VALUES (p_follower_id, p_followed_id, 'Đã follow trước đó');
        ROLLBACK;

    ELSE
        -- 4. Thực hiện follow
        INSERT INTO followers (follower_id, followed_id)
        VALUES (p_follower_id, p_followed_id);

        -- 5. Cập nhật count
        UPDATE users
        SET following_count = following_count + 1
        WHERE user_id = p_follower_id;

        UPDATE users
        SET followers_count = followers_count + 1
        WHERE user_id = p_followed_id;

        COMMIT;
    END IF;

END$$
DELIMITER ;

CALL sp_follow_user(1, 2);
SELECT * FROM followers;
SELECT user_id, following_count, followers_count FROM users;
CALL sp_follow_user(1, 1);
CALL sp_follow_user(1, 999);
CALL sp_follow_user(1, 2);