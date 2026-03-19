package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.dto.CommentedMovieDto;
import com.mymovie.service.ReviewService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/interactions")
@RequiredArgsConstructor
public class InteractionUserController {

    private final ReviewService reviewService;

    @GetMapping("/me/commented-movies")
    public Result<List<CommentedMovieDto>> myCommentedMovies(Authentication auth) {
        if (auth == null) return Result.error(401, "请先登录");
        Long userId = (Long) auth.getPrincipal();
        return Result.success(reviewService.getCommentedMoviesByUserId(userId));
    }
}

