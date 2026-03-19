-- 逻辑拆库：将单库 mymovie 拆为 3 个 schema（同一 MySQL 实例）
SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS mymovie_user DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS mymovie_movie DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS mymovie_interaction DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ========== user-service ==========
USE mymovie_user;

CREATE TABLE IF NOT EXISTS `user` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    `username` CHAR(4) NOT NULL UNIQUE COMMENT '用户名(系统分配0001起)',
    `phone` VARCHAR(20) NOT NULL UNIQUE COMMENT '手机号(唯一)',
    `password` VARCHAR(100) NOT NULL COMMENT '密码(加密存储)',
    `nickname` VARCHAR(50) NOT NULL COMMENT '昵称',
    `avatar_url` VARCHAR(500) NOT NULL COMMENT '头像URL',
    `signature` VARCHAR(200) DEFAULT '' COMMENT '签名',
    `role` VARCHAR(20) NOT NULL DEFAULT 'USER' COMMENT '角色：USER/SUPER_ADMIN',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ========== movie-service ==========
USE mymovie_movie;

CREATE TABLE IF NOT EXISTS `movie` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '电影ID',
    `title` VARCHAR(200) NOT NULL COMMENT '标题',
    `director` VARCHAR(500) DEFAULT NULL COMMENT '导演',
    `casts` VARCHAR(1000) DEFAULT NULL COMMENT '主演',
    `genres` VARCHAR(500) DEFAULT NULL COMMENT '类型(逗号分隔，如：剧情,悬疑)',
    `description` TEXT COMMENT '简介',
    `poster_url` VARCHAR(500) COMMENT '海报URL',
    `release_year` INT COMMENT '上映年份',
    `region` VARCHAR(100) DEFAULT NULL COMMENT '地区/国家',
    `runtime_minutes` INT DEFAULT NULL COMMENT '片长(分钟)',
    `release_date` DATE DEFAULT NULL COMMENT '具体上映日期',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='电影表';

CREATE INDEX idx_movie_title ON movie(title);
CREATE INDEX idx_movie_release_year ON movie(release_year);
CREATE INDEX idx_movie_genres ON movie(genres);

-- ========== interaction-service ==========
USE mymovie_interaction;

-- 说明：微服务拆库后不再跨 schema 建外键（避免跨服务强耦合）
CREATE TABLE IF NOT EXISTS `rating` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '评分ID',
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `movie_id` BIGINT NOT NULL COMMENT '电影ID',
    `rating` DECIMAL(2,1) NOT NULL COMMENT '评分(1-5)',
    `rated_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '评分时间',
    UNIQUE KEY `uk_user_movie` (`user_id`, `movie_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户评分表';

CREATE TABLE IF NOT EXISTS `review` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '评论ID',
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `movie_id` BIGINT NOT NULL COMMENT '电影ID',
    `content` TEXT NOT NULL COMMENT '评论内容',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY `uk_user_movie_review` (`user_id`, `movie_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='电影评论表';

CREATE TABLE IF NOT EXISTS `watch_status` (
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `movie_id` BIGINT NOT NULL COMMENT '电影ID',
    `watched` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '是否看过：1看过，0没看过',
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`user_id`, `movie_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户观影状态表';

CREATE INDEX idx_review_movie_id ON review(movie_id);
CREATE INDEX idx_rating_user_id ON rating(user_id);
CREATE INDEX idx_rating_movie_id ON rating(movie_id);
CREATE INDEX idx_watch_status_movie_id ON watch_status(movie_id);

-- 赋权：docker-compose 使用的账号 mymovie 需要访问拆分后的 schema
-- 说明：该用户由 MySQL 镜像根据环境变量 MYSQL_USER/MYSQL_PASSWORD 创建
GRANT ALL PRIVILEGES ON mymovie_user.* TO 'mymovie'@'%';
GRANT ALL PRIVILEGES ON mymovie_movie.* TO 'mymovie'@'%';
GRANT ALL PRIVILEGES ON mymovie_interaction.* TO 'mymovie'@'%';
FLUSH PRIVILEGES;

