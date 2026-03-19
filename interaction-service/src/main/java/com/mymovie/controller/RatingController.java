package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.entity.Rating;
import com.mymovie.service.RatingService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api/ratings")
@RequiredArgsConstructor
public class RatingController {

    private final RatingService ratingService;

    @PostMapping
    public Result<Void> rate(@RequestParam Long movieId, @RequestParam BigDecimal rating,
                             Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        if (rating.compareTo(BigDecimal.ONE) < 0 || rating.compareTo(BigDecimal.valueOf(5)) > 0) {
            return Result.error(400, "评分需在1-5之间");
        }
        ratingService.saveOrUpdate(userId, movieId, rating);
        return Result.success(null);
    }

    @GetMapping("/my")
    public Result<List<Rating>> myRatings(Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        return Result.success(ratingService.getByUserId(userId));
    }
}

