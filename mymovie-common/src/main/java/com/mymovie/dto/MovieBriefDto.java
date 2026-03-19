package com.mymovie.dto;

import lombok.Data;

import java.util.List;

@Data
public class MovieBriefDto {
    private Long id;
    private String title;
    private String posterUrl;
    private Integer releaseYear;
    private List<String> genres;
}

