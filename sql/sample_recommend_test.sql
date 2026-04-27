-- 推荐算法测试样例：0101-0120 每人 5 部（评分+评论）+ 0121-0160 协同过滤高重叠组（每人 10 条评分，无评论，减轻脚本体积）
-- 使用方式（先确保已导入 movie 数据，movie_id 1-30 须存在）：
--   mysql -u root -p < sql/sample_recommend_test.sql
-- 设计说明见文末「样例条数与影片范围」注释块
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

-- 为避免与现有 demo 用户(0000-0003)冲突，这里用 0101-0160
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
('0120','18800000120',@PWD,'测试用户20','https://i.pravatar.cc/150?img=40','', 'USER'),
('0121','18900000121',@PWD,'测试用户21','https://i.pravatar.cc/150?img=41','', 'USER'),
('0122','18900000122',@PWD,'测试用户22','https://i.pravatar.cc/150?img=42','', 'USER'),
('0123','18900000123',@PWD,'测试用户23','https://i.pravatar.cc/150?img=43','', 'USER'),
('0124','18900000124',@PWD,'测试用户24','https://i.pravatar.cc/150?img=44','', 'USER'),
('0125','18900000125',@PWD,'测试用户25','https://i.pravatar.cc/150?img=45','', 'USER'),
('0126','18900000126',@PWD,'测试用户26','https://i.pravatar.cc/150?img=46','', 'USER'),
('0127','18900000127',@PWD,'测试用户27','https://i.pravatar.cc/150?img=47','', 'USER'),
('0128','18900000128',@PWD,'测试用户28','https://i.pravatar.cc/150?img=48','', 'USER'),
('0129','18900000129',@PWD,'测试用户29','https://i.pravatar.cc/150?img=49','', 'USER'),
('0130','18900000130',@PWD,'测试用户30','https://i.pravatar.cc/150?img=50','', 'USER'),
('0131','18900000131',@PWD,'测试用户31','https://i.pravatar.cc/150?img=51','', 'USER'),
('0132','18900000132',@PWD,'测试用户32','https://i.pravatar.cc/150?img=52','', 'USER'),
('0133','18900000133',@PWD,'测试用户33','https://i.pravatar.cc/150?img=53','', 'USER'),
('0134','18900000134',@PWD,'测试用户34','https://i.pravatar.cc/150?img=54','', 'USER'),
('0135','18900000135',@PWD,'测试用户35','https://i.pravatar.cc/150?img=55','', 'USER'),
('0136','18900000136',@PWD,'测试用户36','https://i.pravatar.cc/150?img=56','', 'USER'),
('0137','18900000137',@PWD,'测试用户37','https://i.pravatar.cc/150?img=57','', 'USER'),
('0138','18900000138',@PWD,'测试用户38','https://i.pravatar.cc/150?img=58','', 'USER'),
('0139','18900000139',@PWD,'测试用户39','https://i.pravatar.cc/150?img=59','', 'USER'),
('0140','18900000140',@PWD,'测试用户40','https://i.pravatar.cc/150?img=60','', 'USER'),
('0141','18900000141',@PWD,'测试用户41','https://i.pravatar.cc/150?img=1','', 'USER'),
('0142','18900000142',@PWD,'测试用户42','https://i.pravatar.cc/150?img=2','', 'USER'),
('0143','18900000143',@PWD,'测试用户43','https://i.pravatar.cc/150?img=3','', 'USER'),
('0144','18900000144',@PWD,'测试用户44','https://i.pravatar.cc/150?img=4','', 'USER'),
('0145','18900000145',@PWD,'测试用户45','https://i.pravatar.cc/150?img=5','', 'USER'),
('0146','18900000146',@PWD,'测试用户46','https://i.pravatar.cc/150?img=6','', 'USER'),
('0147','18900000147',@PWD,'测试用户47','https://i.pravatar.cc/150?img=7','', 'USER'),
('0148','18900000148',@PWD,'测试用户48','https://i.pravatar.cc/150?img=8','', 'USER'),
('0149','18900000149',@PWD,'测试用户49','https://i.pravatar.cc/150?img=9','', 'USER'),
('0150','18900000150',@PWD,'测试用户50','https://i.pravatar.cc/150?img=10','', 'USER'),
('0151','18900000151',@PWD,'测试用户51','https://i.pravatar.cc/150?img=11','', 'USER'),
('0152','18900000152',@PWD,'测试用户52','https://i.pravatar.cc/150?img=12','', 'USER'),
('0153','18900000153',@PWD,'测试用户53','https://i.pravatar.cc/150?img=13','', 'USER'),
('0154','18900000154',@PWD,'测试用户54','https://i.pravatar.cc/150?img=14','', 'USER'),
('0155','18900000155',@PWD,'测试用户55','https://i.pravatar.cc/150?img=15','', 'USER'),
('0156','18900000156',@PWD,'测试用户56','https://i.pravatar.cc/150?img=16','', 'USER'),
('0157','18900000157',@PWD,'测试用户57','https://i.pravatar.cc/150?img=17','', 'USER'),
('0158','18900000158',@PWD,'测试用户58','https://i.pravatar.cc/150?img=18','', 'USER'),
('0159','18900000159',@PWD,'测试用户59','https://i.pravatar.cc/150?img=19','', 'USER'),
('0160','18900000160',@PWD,'测试用户60','https://i.pravatar.cc/150?img=20','', 'USER');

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
-- - 0101-0120 评分覆盖高分/低分；0121-0160 为「口味簇」高重叠+尾部错开，使皮尔逊能稳定找到正相关邻居、候选片覆盖 9-30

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

-- ========== 0121-0160：高重叠「口味簇」+ 9-30 错开，用于喂饱协同过滤 Top10 ==========
-- 每人 10 条评分；核心 1-8 条分数一致，皮尔逊在簇内为正；尾部 2 条按用户编号错开到 9-30 号片，供邻居推荐未看影片

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 9, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0121' LIMIT 1), 10, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 11, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0122' LIMIT 1), 12, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 13, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0123' LIMIT 1), 14, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 15, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0124' LIMIT 1), 16, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 17, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0125' LIMIT 1), 18, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 19, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0126' LIMIT 1), 20, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 21, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0127' LIMIT 1), 22, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 23, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0128' LIMIT 1), 24, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 25, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0129' LIMIT 1), 26, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 27, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0130' LIMIT 1), 28, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 29, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0131' LIMIT 1), 30, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 9, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0132' LIMIT 1), 10, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 11, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0133' LIMIT 1), 12, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 13, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0134' LIMIT 1), 14, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 15, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0135' LIMIT 1), 16, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 17, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0136' LIMIT 1), 18, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 19, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0137' LIMIT 1), 20, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 21, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0138' LIMIT 1), 22, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 23, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0139' LIMIT 1), 24, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 25, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0140' LIMIT 1), 26, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 27, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0141' LIMIT 1), 28, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 29, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0142' LIMIT 1), 30, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 9, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0143' LIMIT 1), 10, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 11, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0144' LIMIT 1), 12, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 13, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0145' LIMIT 1), 14, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 15, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0146' LIMIT 1), 16, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 17, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0147' LIMIT 1), 18, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 19, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0148' LIMIT 1), 20, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 21, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0149' LIMIT 1), 22, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 23, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0150' LIMIT 1), 24, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 25, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0151' LIMIT 1), 26, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 27, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0152' LIMIT 1), 28, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 29, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0153' LIMIT 1), 30, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 9, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0154' LIMIT 1), 10, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 11, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0155' LIMIT 1), 12, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 13, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0156' LIMIT 1), 14, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 15, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0157' LIMIT 1), 16, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 17, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0158' LIMIT 1), 18, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 19, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0159' LIMIT 1), 20, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

INSERT INTO `mymovie_interaction`.rating (user_id, movie_id, rating) VALUES
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 1, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 2, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 3, 3),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 4, 5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 5, 2),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 6, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 7, 4),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 8, 3.5),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 21, 4.0),
((SELECT id FROM `mymovie_user`.`user` WHERE username='0160' LIMIT 1), 22, 3.5)
ON DUPLICATE KEY UPDATE rating=VALUES(rating);

-- ---------------------------------------------------------------------------
-- 样例规模与选片（论文/调试）：为何需要约 40 个「高重叠」用户、评哪些片？
-- 1) 协同过滤要皮尔逊>0 且与邻居至少有 2 部共同已评；若每人只评 5 部且片源分散，全库 20 人时
--    常常算不出正相关邻居，或候选去重后不足 10 部。
-- 2) 本脚本增加 40 人（0121-0160）对 1-8 号片打相同分，形成强正相关；另每人再评 2 部 9-30 号片（随用户
--    编号成对错开），使「相似用户高分的、当前用户未评过的」候选在并集中容易达到 RECOMMEND_COUNT(=10)（
--    前提是 mymovie_movie 中存在这些 movie_id）。若用 0001 等老账号测试，其已评 1-5 等与 0121+ 有>=2 部重叠即可成邻。
-- 3) 若仍偏少，可再增加「同一帮人对同一批 1-12 号片」的评分条数，或让 recommend-service 在 CF 结果
--    不足时用热门补齐（另改代码）。


