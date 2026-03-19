package com.mymovie.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
public class Movie {
    private Long id;
    private String title;
    private String director;
    /**
     * 主演信息，使用“演员1 / 演员2 ...”的纯文本存储
     */
    private String casts;
    private String description;
    private String posterUrl;
    private Integer releaseYear;
    private String region;
    private Integer runtimeMinutes;
    private java.time.LocalDate releaseDate;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    /**
     * 数据库存储的类型文本（逗号分隔），例如："剧情,悬疑"
     */
    @JsonIgnore
    private String genresText;
    private List<String> genres;  // 关联的类型名称列表
    private Double avgRating;     // 平均评分（详情页用）
    private Integer ratingCount;  // 评分人数（详情页用）
}

