package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.service.WatchStatusService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/watchStatus")
@RequiredArgsConstructor
public class WatchStatusController {

    private final WatchStatusService watchStatusService;

    @GetMapping
    public Result<Map<String, Object>> get(@RequestParam Long movieId, Authentication auth) {
        if (auth == null) {
            return Result.error(401, "请先登录");
        }
        Long userId = (Long) auth.getPrincipal();
        Boolean watched = watchStatusService.getWatched(userId, movieId);
        Map<String, Object> data = new HashMap<>();
        data.put("movieId", movieId);
        data.put("watched", watched);
        return Result.success(data);
    }

    @PostMapping
    public Result<Void> set(@RequestParam Long movieId, @RequestParam boolean watched, Authentication auth) {
        if (auth == null) {
            return Result.error(401, "请先登录");
        }
        Long userId = (Long) auth.getPrincipal();
        watchStatusService.setWatched(userId, movieId, watched);
        return Result.success(null);
    }
}

