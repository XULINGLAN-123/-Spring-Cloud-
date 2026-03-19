package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.entity.Genre;
import com.mymovie.mapper.MovieMapper;
import com.mymovie.service.MovieService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

@RestController
@RequestMapping("/api/genres")
@RequiredArgsConstructor
public class GenreController {

    private final MovieMapper movieMapper;

    @GetMapping
    public Result<List<Genre>> list() {
        List<String> rows = movieMapper.selectAllGenresText();
        Set<String> unique = new LinkedHashSet<>();
        if (rows != null) {
            for (String t : rows) {
                for (String g : MovieService.parseGenres(t)) unique.add(g);
            }
        }
        List<Genre> out = new ArrayList<>();
        int id = 1;
        for (String name : unique) {
            Genre g = new Genre();
            g.setId(id++);
            g.setName(name);
            out.add(g);
        }
        return Result.success(out);
    }
}

