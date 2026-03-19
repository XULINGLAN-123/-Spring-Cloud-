-- 重置示例账号密码为 123456（BCrypt）
SET NAMES utf8mb4;
USE mymovie;

-- BCrypt("123456") 示例值（salt 随机，不要求与历史一致，只要 matches 即可）
SET @PWD = '$2a$10$EblZqNptyYvcLm/VwDCVAuBjzZOI7khzdyGPBr08PpIi0na624b8.';

UPDATE `user`
SET password = @PWD
WHERE username IN ('0000', '0001', '0002', '0003');

