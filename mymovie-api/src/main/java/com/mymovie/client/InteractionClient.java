package com.mymovie.client;

import com.mymovie.common.Result;
import com.mymovie.dto.CommentedMovieDto;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.List;
import java.util.Map;

@FeignClient(name = "mymovie-interaction-service", contextId = "interactionClient")
public interface InteractionClient {

    @GetMapping("/api/interactions/me/commented-movies")
    Result<List<CommentedMovieDto>> myCommentedMovies(@RequestHeader("Authorization") String authorization);

    @GetMapping("/internal/ratings/matrix")
    Result<List<Map<String, Object>>> ratingMatrix();

    @GetMapping("/internal/movies/popular")
    Result<List<Long>> popularMovieIds(@RequestParam("limit") int limit);

    @GetMapping("/internal/movies/{movieId}/rating-stats")
    Result<Map<String, Object>> getRatingStats(@PathVariable("movieId") Long movieId);

    @GetMapping("/internal/users/{userId}/commented-movies")
    Result<List<CommentedMovieDto>> commentedMoviesByUserId(@PathVariable("userId") Long userId);
}
