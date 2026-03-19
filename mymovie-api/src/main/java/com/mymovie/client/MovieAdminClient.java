package com.mymovie.client;

import com.mymovie.common.Result;
import com.mymovie.dto.AdminMovieRequest;
import com.mymovie.dto.MovieDto;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@FeignClient(name = "mymovie-movie-service", contextId = "movieAdminClient")
public interface MovieAdminClient {

    @GetMapping("/internal/admin/movies")
    Result<Map<String, Object>> list(@RequestParam(defaultValue = "1") int page,
                                      @RequestParam(defaultValue = "20") int size,
                                      @RequestParam(required = false) String keyword);

    @PostMapping("/internal/admin/movies")
    Result<MovieDto> create(@RequestBody AdminMovieRequest req);

    @PutMapping("/internal/admin/movies/{id}")
    Result<MovieDto> update(@PathVariable("id") Long id, @RequestBody AdminMovieRequest req);

    @DeleteMapping("/internal/admin/movies/{id}")
    Result<Void> delete(@PathVariable("id") Long id);
}
