package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.mapper.RatingMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/internal/ratings")
@RequiredArgsConstructor
public class InternalRatingsController {

    private final RatingMapper ratingMapper;

    @GetMapping("/matrix")
    public Result<List<Map<String, Object>>> matrix() {
        return Result.success(ratingMapper.selectUserRatingMatrix());
    }
}

