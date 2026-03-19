package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.entity.Review;
import com.mymovie.service.ReviewService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/reviews")
@RequiredArgsConstructor
public class ReviewController {

    private final ReviewService reviewService;

    @GetMapping
    public Result<List<Review>> listByMovie(@RequestParam Long movieId) {
        return Result.success(reviewService.getByMovieId(movieId));
    }

    @PostMapping
    public Result<Void> add(@RequestParam Long movieId, @RequestParam String content,
                            Authentication auth) {
        if (auth == null) {
            return Result.error(401, "请先登录");
        }
        try {
            Long userId = (Long) auth.getPrincipal();
            reviewService.saveOrUpdate(userId, movieId, content);
            return Result.success(null);
        } catch (RuntimeException e) {
            return Result.error(400, e.getMessage());
        }
    }
}

