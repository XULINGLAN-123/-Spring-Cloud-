package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.dto.PageResult;
import com.mymovie.entity.Movie;
import com.mymovie.service.MovieService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/movies")
@RequiredArgsConstructor
public class MovieController {

    private final MovieService movieService;

    @GetMapping
    public Result<PageResult<Movie>> list(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "15") int size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String genre,
            @RequestParam(required = false) String order) {
        List<Movie> list = movieService.getPage(page, size, keyword, genre, order);
        long total = movieService.count(keyword, genre);
        return Result.success(new PageResult<>(list, total, page, size));
    }

    @GetMapping("/{id}")
    public Result<Movie> detail(@PathVariable Long id) {
        Movie movie = movieService.getById(id);
        if (movie == null) {
            return Result.error(404, "电影不存在");
        }
        return Result.success(movie);
    }
}

