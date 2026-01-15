USE social_network;

CREATE TABLE likes (
    like_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    CONSTRAINT fk_likes_post
        FOREIGN KEY (post_id)
        REFERENCES posts(post_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_likes_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,
    CONSTRAINT unique_like UNIQUE (post_id, user_id)
);

ALTER TABLE posts
ADD COLUMN likes_count INT DEFAULT 0;
SELECT * FROM users;
SELECT * FROM posts;

START TRANSACTION;
-- Thêm like
INSERT INTO likes (post_id, user_id)
VALUES (1, 1);

-- Tăng số lượt like của bài viết
UPDATE posts
SET likes_count = likes_count + 1
WHERE post_id = 1;
COMMIT;

SELECT * FROM likes;
SELECT post_id, likes_count FROM posts;

START TRANSACTION;
-- Gây lỗi UNIQUE KEY
INSERT INTO likes (post_id, user_id)
VALUES (1, 1);

-- Dòng này sẽ không được thực hiện
UPDATE posts
SET likes_count = likes_count + 1
WHERE post_id = 1;
ROLLBACK;

SELECT * FROM likes;
SELECT post_id, likes_count FROM posts;