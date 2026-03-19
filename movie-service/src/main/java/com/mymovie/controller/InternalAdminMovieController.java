package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.dto.AdminMovieRequest;
import com.mymovie.entity.Movie;
import com.mymovie.service.MovieService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/internal/admin/movies")
@RequiredArgsConstructor
public class InternalAdminMovieController {

    private final MovieService movieService;

    @GetMapping
    public Result<Map<String, Object>> list(@RequestParam(defaultValue = "1") int page,
                                            @RequestParam(defaultValue = "20") int size,
                                            @RequestParam(required = false) String keyword) {
        List<Movie> list = movieService.getPage(page, size, keyword, null, "DESC");
        long total = movieService.count(keyword, null);
        return Result.success(Map.of("items", list, "total", total, "page", page, "size", size));
    }

    @PostMapping
    public Result<Movie> create(@Valid @RequestBody AdminMovieRequest req) {
        try {
            Movie m = new Movie();
            m.setTitle(req.getTitle());
            m.setDirector(req.getDirector());
            m.setCasts(req.getCasts());
            m.setDescription(req.getDescription());
            m.setPosterUrl(req.getPosterUrl());
            m.setReleaseYear(req.getReleaseYear());
            m.setRegion(req.getRegion());
            m.setRuntimeMinutes(req.getRuntimeMinutes());
            m.setReleaseDate(req.getReleaseDate());
            return Result.success(movieService.create(m, req.getGenres()));
        } catch (RuntimeException e) {
            return Result.error(400, e.getMessage());
        }
    }

    @PutMapping("/{id}")
    public Result<Movie> update(@PathVariable Long id, @Valid @RequestBody AdminMovieRequest req) {
        try {
            Movie m = new Movie();
            m.setId(id);
            m.setTitle(req.getTitle());
            m.setDirector(req.getDirector());
            m.setCasts(req.getCasts());
            m.setDescription(req.getDescription());
            m.setPosterUrl(req.getPosterUrl());
            m.setReleaseYear(req.getReleaseYear());
            m.setRegion(req.getRegion());
            m.setRuntimeMinutes(req.getRuntimeMinutes());
            m.setReleaseDate(req.getReleaseDate());
            return Result.success(movieService.update(m, req.getGenres()));
        } catch (RuntimeException e) {
            return Result.error(400, e.getMessage());
        }
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        try {
            movieService.delete(id);
            return Result.success(null);
        } catch (RuntimeException e) {
            return Result.error(400, e.getMessage());
        }
    }
}
