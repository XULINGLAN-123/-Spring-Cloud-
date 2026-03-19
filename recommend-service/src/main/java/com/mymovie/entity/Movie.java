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
    private String casts;
    private String description;
    private String posterUrl;
    private Integer releaseYear;
    private String region;
    private Integer runtimeMinutes;
    private java.time.LocalDate releaseDate;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    @JsonIgnore
    private String genresText;
    private List<String> genres;
    private Double avgRating;
    private Integer ratingCount;
}

