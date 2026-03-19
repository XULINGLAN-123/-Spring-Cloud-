-- 批量导入 sql/movie_data.csv 到 movie 表
USE mymovie_movie;
LOAD DATA INFILE '/var/lib/mysql-files/03-movie_data.csv'
INTO TABLE movie
-- CSV 文件为 UTF-8（含中文），用 utf8mb4 导入避免字符集解码错误
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY '\\'
-- 兼容 Windows(\r\n) 与 Unix(\n) 行尾：统一按 \n 切行，并在字段里剔除可能残留的 \r
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@id,               -- 原 CSV 的 id，不用
 @title,
 @score,
 @rating_count,
 @director,
 @casts,
 @release_year,
 @region,
 @genre,
 @description,
 @detail_url,
 @poster_url,
 @runtime_minutes,
 @release_date
)
SET
  title           = NULLIF(TRIM(REPLACE(@title, '\r', '')), ''),
  director        = NULLIF(TRIM(REPLACE(@director, '\r', '')), ''),
  casts           = NULLIF(TRIM(REPLACE(@casts, '\r', '')), ''),
  genres          = NULLIF(TRIM(REPLACE(@genre, '\r', '')), ''),            -- 已经是用逗号分隔的类型字符串
  description     = NULLIF(REPLACE(@description, '\r', ''), ''),
  poster_url      = NULLIF(TRIM(REPLACE(@poster_url, '\r', '')), ''),       -- 这里就是你说的简化 posterUrl（文件名）
  release_year    = NULLIF(TRIM(REPLACE(@release_year, '\r', '')), ''),
  region          = NULLIF(TRIM(REPLACE(@region, '\r', '')), ''),
  -- runtime_minutes 兼容类似 "145分钟 / 168分钟(加长版)"：提取第一个数字作为片长
  runtime_minutes = CAST(NULLIF(REGEXP_SUBSTR(REPLACE(@runtime_minutes, '\r', ''), '[0-9]+'), '') AS UNSIGNED),
  release_date    = NULLIF(TRIM(REPLACE(@release_date, '\r', '')), '');     -- CSV 里如果是 yyyy-mm-dd 就可以直接塞 DATE 字段