package com.mymovie.dto;

import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Data
public class MovieDto {
    private Long id;
    private String title;
    private String director;
    private String casts;
    private String description;
    private String posterUrl;
    private Integer releaseYear;
    private String region;
    private Integer runtimeMinutes;
    private LocalDate releaseDate;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private List<String> genres;
    private Double avgRating;
    private Integer ratingCount;
}
