package com.mymovie.client;

import com.mymovie.common.Result;
import com.mymovie.dto.MovieBriefDto;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.List;

@FeignClient(name = "mymovie-movie-service", contextId = "movieClient")
public interface MovieClient {

    @GetMapping("/internal/movies/by-ids")
    Result<List<MovieBriefDto>> byIds(@RequestParam("ids") String idsCsv);
}
