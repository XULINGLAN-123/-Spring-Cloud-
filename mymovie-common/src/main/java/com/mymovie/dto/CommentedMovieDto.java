package com.mymovie.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class CommentedMovieDto {
    private Long movieId;
    private String title;
    private String posterUrl;
    private BigDecimal rating;
    private LocalDateTime commentedAt;
}

