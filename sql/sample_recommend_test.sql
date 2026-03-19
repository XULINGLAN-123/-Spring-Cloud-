-- 推荐算法测试样例数据（>=20 用户，每人约 5 部电影：评分 + 评论）
-- 使用方式（先确保已导入 movie 数据）：
--   mysql -u root -p < sql/sample_recommend_test.sql
SET NAMES utf8mb4;
-- 拆库后：用户在 mymovie_user，交互数据在 mymovie_interaction，电影在 mymovie_movie
-- 说明：脚本会跨库写入，因此这里不固定 USE 单个 schema

-- 统一使用 BCrypt("123456") 作为密码，便于登录测试
SET @PWD = '$2a$10$EblZqNptyYvcLm/VwDCVAuBjzZOI7khzdyGPBr08PpIi0na624b8.';

-- 测试账号：0001=alice, 0002=bob, 0003=charlie（密码均为 123456）
INSERT IGNORE INTO `mymovie_user`.`user` (username, phone, password, nickname, avatar_url, signature, role)
VALUES
('0001','13900000001',@PWD,'alice','https://i.pravatar.cc/150?img=1','', 'USER'),
('0002','13900000002',@PWD,'bob','https://i.pravatar.cc/150?img=2','', 'USER'),
('0003','13900000003',@PWD,'charlie','https://i.pravatar.cc/150?img=3','', 'USER');

-- 为避免与现有 demo 用户(0000-0003)冲突，这里用 0101-0120
INSERT IGNORE INTO `mymovie_user`.`user` (username, phone, password, nickname, avatar_url, signature, role)
VALUES
('0101','18800000101',@PWD,'测试用户01','https://i.pravatar.cc/150?img=21','', 'USER'),
('0102','18800000102',@PWD,'测试用户02','https://i.pravatar.cc/150?img=22','', 'USER'),
('0103','18800000103',@PWD,'测试用户03','https://i.pravatar.cc/150?img=23','', 'USER'),
('0104','18800000104',@PWD,'测试用户04','https://i.pravatar.cc/150?img=24','', 'USER'),
('0105','18800000105',@PWD,'测试用户05','https://i.pravatar.cc/150?img=25','', 'USER'),
('0106','18800000106',@PWD,'测试用户06','https://i.pravatar.cc/150?img=26','', 'USER'),
('0107','18800000107',@PWD,'测试用户07','https://i.pravatar.cc/150?img=27','', 'USER'),
('0108','18800000108',@PWD,'测试用户08','https://i.pravatar.cc/150?img=28','', 'USER'),
('0109','18800000109',@PWD,'测试用户09','https://i.pravatar.cc/150?img=29','', 'USER'),
('0110','18800000110',@PWD,'测试用户10','https://i.pravatar.cc/150?img=30','', 'USER'),
('0111','18800000111',@PWD,'测试用户11','https://i.pravatar.cc/150?img=31','', 'USER'),
('0112','18800000112',@PWD,'测试用户12','https://i.pravatar.cc/150?img=32','', 'USER'),
('0113','18800000113',@PWD,'测试用户13','https://i.pravatar.cc/150?img=33','', 'USER'),
('0114','18800000114',@PWD,'测试用户14','https://i.pravatar.cc/150?img=34','', 'USER'),
('0115','18800000115',@PWD,'测试用户15','https://i.pravatar.cc/150?img=35','', 'USER'),
('0116','18800000116',@PWD,'测试用户16','https://i.pravatar.cc/150?img=36','', 'USER'),
('0117','18800000117',@PWD,'测试用户17','https://i.pravatar.cc/150?img=37','', 'USER'),
('0118','18800000118',@PWD,'测试用户18','https://i.pravatar.cc/150?img=38','', 'USER'),
('0119','18800000119',@PWD,'测试用户19','https://i.pravatar.cc/150?img=39','', 'USER'),
('0120','18800000120',@PWD,'测试用户20','https://i.pravatar.cc/150?img=40','', 'USER');

-- 取出 userId，便于后续插入评分/评论
SET @U0101 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0101' LIMIT 1);
SET @U0102 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0102' LIMIT 1);
SET @U0103 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0103' LIMIT 1);
SET @U0104 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0104' LIMIT 1);
SET @U0105 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0105' LIMIT 1);
SET @U0106 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0106' LIMIT 1);
SET @U0107 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0107' LIMIT 1);
SET @U0108 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0108' LIMIT 1);
SET @U0109 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0109' LIMIT 1);
SET @U0110 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0110' LIMIT 1);
SET @U0111 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0111' LIMIT 1);
SET @U0112 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0112' LIMIT 1);
SET @U0113 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0113' LIMIT 1);
SET @U0114 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0114' LIMIT 1);
SET @U0115 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0115' LIMIT 1);
SET @U0116 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0116' LIMIT 1);
SET @U0117 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0117' LIMIT 1);
SET @U0118 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0118' LIMIT 1);
SET @U0119 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0119' LIMIT 1);
SET @U0120 = (SELECT id FROM `mymovie_user`.`user` WHERE username='0120' LIMIT 1);

-- 说明：
-- - movie_id 默认使用 1-30（要求你已执行 movie_data_import.sql 导入了影片）
-- - 评分分布包含高分/低分，方便你验证“喜欢/排除”或协同过滤策略的效果

-- 用户 0101：5 部
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0101, 1, 4.0), (@U0101, 2, 2.0), (@U0101, 3, 5.0), (@U0101, 4, 3.0), (@U0101, 5, 1.0)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0101, 1, '很喜欢这部电影的节奏与情绪。'),
(@U0101, 2, '题材不错，但整体不太对我的胃口。'),
(@U0101, 3, '经典之作，值得反复观看。'),
(@U0101, 4, '中规中矩，细节还可以。'),
(@U0101, 5, '不太喜欢这种叙事方式。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0102
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0102, 1, 3.5), (@U0102, 6, 4.5), (@U0102, 7, 2.5), (@U0102, 8, 4.0), (@U0102, 9, 1.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0102, 1, '还不错，整体观感在线。'),
(@U0102, 6, '氛围感很强，推荐。'),
(@U0102, 7, '有亮点但不够抓人。'),
(@U0102, 8, '很合口味，演员表现好。'),
(@U0102, 9, '我个人不太喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0103
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0103, 2, 4.5), (@U0103, 3, 4.0), (@U0103, 6, 3.0), (@U0103, 10, 2.0), (@U0103, 11, 5.0)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0103, 2, '很打动人，情感细腻。'),
(@U0103, 3, '老片依旧耐看。'),
(@U0103, 6, '还行，节奏稍慢。'),
(@U0103, 10, '不太喜欢这个风格。'),
(@U0103, 11, '非常惊喜，强烈推荐。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0104
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0104, 4, 4.0), (@U0104, 5, 2.0), (@U0104, 7, 3.5), (@U0104, 12, 4.5), (@U0104, 13, 1.0)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0104, 4, '很不错，值得一看。'),
(@U0104, 5, '可能不是我的菜。'),
(@U0104, 7, '有点意思，结尾不错。'),
(@U0104, 12, '观影体验很好。'),
(@U0104, 13, '看完没啥感觉。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0105
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0105, 8, 5.0), (@U0105, 9, 3.0), (@U0105, 10, 2.5), (@U0105, 14, 4.0), (@U0105, 15, 1.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0105, 8, '太棒了，完全超预期。'),
(@U0105, 9, '还可以，能看。'),
(@U0105, 10, '一般般。'),
(@U0105, 14, '节奏舒服，故事完整。'),
(@U0105, 15, '不太推荐。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0106
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0106, 1, 2.0), (@U0106, 11, 4.0), (@U0106, 12, 3.0), (@U0106, 16, 4.5), (@U0106, 17, 1.0)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0106, 1, '我不太能共情。'),
(@U0106, 11, '不错，值得推荐。'),
(@U0106, 12, '一般，但有可取之处。'),
(@U0106, 16, '很喜欢这种风格。'),
(@U0106, 17, '不合口味。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0107
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0107, 3, 3.5), (@U0107, 6, 2.0), (@U0107, 13, 4.0), (@U0107, 18, 4.5), (@U0107, 19, 1.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0107, 3, '还不错，挺有意思。'),
(@U0107, 6, '我觉得一般。'),
(@U0107, 13, '很好看，推荐。'),
(@U0107, 18, '很惊喜的一部。'),
(@U0107, 19, '不太喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0108
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0108, 2, 2.0), (@U0108, 7, 4.0), (@U0108, 9, 3.5), (@U0108, 20, 4.5), (@U0108, 21, 1.0)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0108, 2, '我个人不太喜欢。'),
(@U0108, 7, '很不错，细节很棒。'),
(@U0108, 9, '挺好看的。'),
(@U0108, 20, '强烈推荐，氛围绝佳。'),
(@U0108, 21, '不推荐。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0109
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0109, 4, 3.0), (@U0109, 8, 2.0), (@U0109, 14, 4.5), (@U0109, 22, 4.0), (@U0109, 23, 1.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0109, 4, '还行。'),
(@U0109, 8, '一般。'),
(@U0109, 14, '很喜欢，推荐。'),
(@U0109, 22, '不错，值得一看。'),
(@U0109, 23, '不太合我口味。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0110
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0110, 5, 4.0), (@U0110, 10, 3.0), (@U0110, 15, 2.0), (@U0110, 24, 4.5), (@U0110, 25, 1.0)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0110, 5, '挺不错的。'),
(@U0110, 10, '还可以。'),
(@U0110, 15, '一般般。'),
(@U0110, 24, '很棒，推荐。'),
(@U0110, 25, '不太喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0111
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0111, 1, 4.5), (@U0111, 6, 3.5), (@U0111, 11, 2.0), (@U0111, 26, 4.0), (@U0111, 27, 1.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0111, 1, '好看，值得推荐。'),
(@U0111, 6, '挺不错的。'),
(@U0111, 11, '我觉得一般。'),
(@U0111, 26, '很喜欢。'),
(@U0111, 27, '不太喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0112
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0112, 2, 3.0), (@U0112, 7, 2.0), (@U0112, 12, 4.5), (@U0112, 28, 4.0), (@U0112, 29, 1.0)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0112, 2, '还行。'),
(@U0112, 7, '一般。'),
(@U0112, 12, '很喜欢，推荐。'),
(@U0112, 28, '不错。'),
(@U0112, 29, '不推荐。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0113
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0113, 3, 2.0), (@U0113, 8, 4.5), (@U0113, 13, 3.0), (@U0113, 30, 4.0), (@U0113, 16, 1.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0113, 3, '一般。'),
(@U0113, 8, '很喜欢。'),
(@U0113, 13, '还行。'),
(@U0113, 30, '不错，推荐。'),
(@U0113, 16, '不太喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0114
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0114, 4, 4.0), (@U0114, 9, 2.0), (@U0114, 14, 3.5), (@U0114, 17, 1.5), (@U0114, 18, 4.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0114, 4, '挺好看的。'),
(@U0114, 9, '一般。'),
(@U0114, 14, '不错。'),
(@U0114, 17, '不喜欢。'),
(@U0114, 18, '很喜欢，推荐。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0115
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0115, 5, 2.0), (@U0115, 10, 4.0), (@U0115, 15, 3.0), (@U0115, 19, 1.0), (@U0115, 20, 4.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0115, 5, '一般。'),
(@U0115, 10, '不错。'),
(@U0115, 15, '还行。'),
(@U0115, 19, '不推荐。'),
(@U0115, 20, '很喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0116
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0116, 6, 4.0), (@U0116, 11, 3.0), (@U0116, 16, 2.0), (@U0116, 21, 1.5), (@U0116, 22, 4.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0116, 6, '不错。'),
(@U0116, 11, '还行。'),
(@U0116, 16, '一般。'),
(@U0116, 21, '不喜欢。'),
(@U0116, 22, '很喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0117
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0117, 7, 2.0), (@U0117, 12, 4.0), (@U0117, 17, 3.0), (@U0117, 23, 1.0), (@U0117, 24, 4.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0117, 7, '一般。'),
(@U0117, 12, '不错。'),
(@U0117, 17, '还行。'),
(@U0117, 23, '不推荐。'),
(@U0117, 24, '很喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0118
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0118, 8, 4.0), (@U0118, 13, 2.0), (@U0118, 18, 3.0), (@U0118, 25, 1.5), (@U0118, 26, 4.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0118, 8, '不错。'),
(@U0118, 13, '一般。'),
(@U0118, 18, '还行。'),
(@U0118, 25, '不喜欢。'),
(@U0118, 26, '很喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0119
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0119, 9, 2.0), (@U0119, 14, 4.0), (@U0119, 19, 3.0), (@U0119, 27, 1.0), (@U0119, 28, 4.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0119, 9, '一般。'),
(@U0119, 14, '不错。'),
(@U0119, 19, '还行。'),
(@U0119, 27, '不推荐。'),
(@U0119, 28, '很喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

-- 用户 0120
INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
(@U0120, 10, 4.0), (@U0120, 15, 2.0), (@U0120, 20, 3.0), (@U0120, 29, 1.5), (@U0120, 30, 4.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);
INSERT INTO `mymovie_interaction`.review (user_id, movie_id, content) VALUES
(@U0120, 10, '不错。'),
(@U0120, 15, '一般。'),
(@U0120, 20, '还行。'),
(@U0120, 29, '不喜欢。'),
(@U0120, 30, '很喜欢。')
ON DUPLICATE KEY UPDATE content=VALUES(content), updated_at=CURRENT_TIMESTAMP;

