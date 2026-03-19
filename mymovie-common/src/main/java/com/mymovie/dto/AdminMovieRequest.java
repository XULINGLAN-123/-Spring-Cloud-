package com.mymovie.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

import java.time.LocalDate;
import java.util.List;

@Data
public class AdminMovieRequest {
    @NotBlank(message = "标题不能为空")
    private String title;

    private String director;
    private String casts;
    private String description;
    private String posterUrl;
    private Integer releaseYear;
    private String region;
    private Integer runtimeMinutes;
    private LocalDate releaseDate;

    private List<String> genres;
}
