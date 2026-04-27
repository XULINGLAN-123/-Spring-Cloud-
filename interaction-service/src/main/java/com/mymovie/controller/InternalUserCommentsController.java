package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.dto.CommentedMovieDto;
import com.mymovie.service.ReviewService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/internal/users")
@RequiredArgsConstructor
public class InternalUserCommentsController {

    private final ReviewService reviewService;

    @GetMapping("/{userId}/commented-movies")
    public Result<List<CommentedMovieDto>> commentedMovies(@PathVariable Long userId) {
        return Result.success(reviewService.getCommentedMoviesByUserId(userId));
    }
}
