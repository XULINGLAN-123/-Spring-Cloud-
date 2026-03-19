package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.mapper.RatingMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/internal/movies")
@RequiredArgsConstructor
public class InternalMovieStatsController {

    private final RatingMapper ratingMapper;

    @GetMapping("/{movieId}/rating-stats")
    public Result<Map<String, Object>> ratingStats(@PathVariable Long movieId) {
        return Result.success(ratingMapper.selectAvgAndCountByMovieId(movieId));
    }

    @GetMapping("/popular")
    public Result<List<Long>> popular(@RequestParam(defaultValue = "15") int limit) {
        return Result.success(ratingMapper.selectPopularMovieIds(limit));
    }
}

