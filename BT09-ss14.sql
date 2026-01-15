CREATE TABLE IF NOT EXISTS delete_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT NOT NULL,
    deleted_by INT NOT NULL,
    deleted_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$
CREATE PROCEDURE sp_delete_post(
    IN p_post_id INT,
    IN p_user_id INT
)
BEGIN
    DECLARE v_owner_id INT;

    -- Nếu có lỗi SQL → rollback
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    -- 1. Kiểm tra bài viết tồn tại & thuộc về user
    SELECT user_id
    INTO v_owner_id
    FROM posts
    WHERE post_id = p_post_id
    FOR UPDATE;

    IF v_owner_id IS NULL OR v_owner_id <> p_user_id THEN
        ROLLBACK;
    ELSE
        -- 2. Xóa likes
        DELETE FROM likes
        WHERE post_id = p_post_id;

        -- 3. Xóa comments
        DELETE FROM comments
        WHERE post_id = p_post_id;

        -- 4. Xóa bài viết
        DELETE FROM posts
        WHERE post_id = p_post_id;

        -- 5. Giảm posts_count
        UPDATE users
        SET posts_count = posts_count - 1
        WHERE user_id = p_user_id
          AND posts_count > 0;

        -- 6. Ghi log xóa
        INSERT INTO delete_log (post_id, deleted_by)
        VALUES (p_post_id, p_user_id);

        COMMIT;
    END IF;

END$$
DELIMITER ;

CALL sp_delete_post(1, 1);
SELECT * FROM posts;
SELECT * FROM comments;
SELECT * FROM likes;
SELECT user_id, posts_count FROM users;
SELECT * FROM delete_log;

CALL sp_delete_post(2, 1);
CALL sp_delete_post(999, 1);