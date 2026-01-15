CREATE TABLE IF NOT EXISTS comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

ALTER TABLE posts
ADD COLUMN comments_count INT DEFAULT 0;

DELIMITER $$
CREATE PROCEDURE sp_post_comment(
    IN p_post_id INT,
    IN p_user_id INT,
    IN p_content TEXT
)
BEGIN
    DECLARE v_dummy INT;

    -- Bắt lỗi SQL
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        -- rollback về savepoint nếu có lỗi ở bước update
        ROLLBACK TO after_insert;
    END;

    START TRANSACTION;

    -- 1. Thêm bình luận
    INSERT INTO comments (post_id, user_id, content)
    VALUES (p_post_id, p_user_id, p_content);

    -- 2. Tạo savepoint sau khi insert
    SAVEPOINT after_insert;

    -- 3. Tăng comments_count
    -- (khi test lỗi, ta cố tình dùng post_id không tồn tại)
    UPDATE posts
    SET comments_count = comments_count + 1
    WHERE post_id = p_post_id;

    COMMIT;
END$$
DELIMITER ;

CALL sp_post_comment(1, 1, 'Bình luận hợp lệ đầu tiên');
SELECT * FROM comments;
SELECT post_id, comments_count FROM posts WHERE post_id = 1;

CALL sp_post_comment(999, 1, 'Bình luận gây lỗi update');
SELECT * FROM comments;
SELECT * FROM posts;