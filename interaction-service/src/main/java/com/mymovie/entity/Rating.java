package com.mymovie.entity;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class Rating {
    private Long id;
    private Long userId;
    private Long movieId;
    private BigDecimal rating;
    private LocalDateTime ratedAt;
}

