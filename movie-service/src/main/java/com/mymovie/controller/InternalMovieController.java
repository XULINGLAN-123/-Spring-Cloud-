package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.dto.MovieBriefDto;
import com.mymovie.entity.Movie;
import com.mymovie.service.MovieService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/internal/movies")
@RequiredArgsConstructor
public class InternalMovieController {

    private final MovieService movieService;

    @GetMapping("/by-ids")
    public Result<List<MovieBriefDto>> byIds(@RequestParam("ids") String idsCsv) {
        List<Long> ids = com.mymovie.util.Ids.parseCsv(idsCsv);
        List<Movie> movies = movieService.getByIds(ids);
        List<MovieBriefDto> out = movies.stream().map(this::toBrief).collect(Collectors.toList());
        return Result.success(out);
    }

    private MovieBriefDto toBrief(Movie m) {
        MovieBriefDto dto = new MovieBriefDto();
        dto.setId(m.getId());
        dto.setTitle(m.getTitle());
        dto.setPosterUrl(m.getPosterUrl());
        dto.setReleaseYear(m.getReleaseYear());
        dto.setGenres(m.getGenres());
        return dto;
    }
}

