package com.mymovie.controller;

import com.mymovie.client.MovieAdminClient;
import com.mymovie.common.Result;
import com.mymovie.dto.AdminMovieRequest;
import com.mymovie.dto.MovieDto;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/admin/movies")
@RequiredArgsConstructor
public class AdminMovieController {

    private final MovieAdminClient movieAdminClient;

    @GetMapping
    public Result<Map<String, Object>> list(@RequestParam(defaultValue = "1") int page,
                                           @RequestParam(defaultValue = "20") int size,
                                           @RequestParam(required = false) String keyword,
                                           Authentication auth) {
        if (auth == null) return Result.error(403, "仅超级管理员可访问");
        return movieAdminClient.list(page, size, keyword);
    }

    @PostMapping
    public Result<MovieDto> create(@Valid @RequestBody AdminMovieRequest req, Authentication auth) {
        if (auth == null) return Result.error(403, "仅超级管理员可访问");
        return movieAdminClient.create(req);
    }

    @PutMapping("/{id}")
    public Result<MovieDto> update(@PathVariable Long id, @Valid @RequestBody AdminMovieRequest req, Authentication auth) {
        if (auth == null) return Result.error(403, "仅超级管理员可访问");
        return movieAdminClient.update(id, req);
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id, Authentication auth) {
        if (auth == null) return Result.error(403, "仅超级管理员可访问");
        return movieAdminClient.delete(id);
    }
}
