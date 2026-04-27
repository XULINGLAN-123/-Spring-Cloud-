package com.mymovie.controller;

import com.mymovie.client.InteractionClient;
import com.mymovie.client.MovieClient;
import com.mymovie.common.Result;
import com.mymovie.dto.CommentedMovieDto;
import com.mymovie.dto.PublicUserProfileResponse;
import com.mymovie.dto.UpdateProfileRequest;
import com.mymovie.dto.UserProfileResponse;
import com.mymovie.service.UserService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;
    private final InteractionClient interactionClient;
    private final MovieClient movieClient;

    @GetMapping("/{id}/public")
    public Result<PublicUserProfileResponse> publicProfile(@PathVariable("id") Long id) {
        var user = userService.getById(id);
        if (user == null) {
            return Result.error(404, "用户不存在");
        }
        String sig = user.getSignature() == null ? "" : user.getSignature();
        return Result.success(new PublicUserProfileResponse(
                user.getId(), user.getUsername(), user.getNickname(), user.getAvatarUrl(), sig, user.getCreatedAt()));
    }

    @GetMapping("/{id}/commented-movies")
    public Result<List<CommentedMovieDto>> publicCommentedMovies(@PathVariable("id") Long id) {
        if (userService.getById(id) == null) {
            return Result.error(404, "用户不存在");
        }
        try {
            Result<List<CommentedMovieDto>> base = interactionClient.commentedMoviesByUserId(id);
            if (base == null) {
                return Result.error(500, "服务暂不可用");
            }
            if (base.getCode() != 200 || base.getData() == null) {
                return base;
            }
            enrichCommentedMoviesWithPosters(base.getData());
            return base;
        } catch (Exception e) {
            return Result.error(500, "加载评论电影失败");
        }
    }

    @GetMapping("/me")
    public Result<UserProfileResponse> me(Authentication auth) {
        if (auth == null) return Result.error(401, "请先登录");
        Long userId = (Long) auth.getPrincipal();
        var user = userService.getById(userId);
        if (user == null) return Result.error(404, "用户不存在");
        user.setPassword(null);
        return Result.success(new UserProfileResponse(
                user.getId(), user.getUsername(), user.getPhone(), user.getNickname(),
                user.getAvatarUrl(), user.getSignature(), user.getRole(), user.getCreatedAt()
        ));
    }

    @PutMapping("/me")
    public Result<UserProfileResponse> updateMe(@Valid @RequestBody UpdateProfileRequest req,
                                                Authentication auth) {
        if (auth == null) return Result.error(401, "请先登录");
        Long userId = (Long) auth.getPrincipal();
        try {
            var user = userService.updateProfile(userId, req.getNickname(), req.getAvatarUrl(), req.getSignature());
            return Result.success(new UserProfileResponse(
                    user.getId(), user.getUsername(), user.getPhone(), user.getNickname(),
                    user.getAvatarUrl(), user.getSignature(), user.getRole(), user.getCreatedAt()
            ));
        } catch (RuntimeException e) {
            return Result.error(400, e.getMessage());
        }
    }

    @GetMapping("/me/commented-movies")
    public Result<List<CommentedMovieDto>> commentedMovies(Authentication auth, HttpServletRequest request) {
        if (auth == null) return Result.error(401, "请先登录");
        String authorization = request.getHeader("Authorization");
        if (authorization == null || authorization.isBlank()) {
            return Result.error(401, "请先登录");
        }
        Result<List<CommentedMovieDto>> base = interactionClient.myCommentedMovies(authorization);
        if (base == null || base.getCode() != 200 || base.getData() == null || base.getData().isEmpty()) {
            return base;
        }
        enrichCommentedMoviesWithPosters(base.getData());
        return base;
    }

    private void enrichCommentedMoviesWithPosters(List<CommentedMovieDto> data) {
        if (data == null || data.isEmpty()) {
            return;
        }
        List<Long> movieIds = data.stream()
                .map(CommentedMovieDto::getMovieId)
                .filter(id -> id != null)
                .distinct()
                .collect(Collectors.toList());
        if (movieIds.isEmpty()) {
            return;
        }
        try {
            String csv = movieIds.stream().map(String::valueOf).collect(Collectors.joining(","));
            var moviesRes = movieClient.byIds(csv);
            if (moviesRes != null && moviesRes.getCode() == 200 && moviesRes.getData() != null) {
                Map<Long, com.mymovie.dto.MovieBriefDto> map = moviesRes.getData().stream()
                        .filter(m -> m.getId() != null)
                        .collect(Collectors.toMap(com.mymovie.dto.MovieBriefDto::getId, m -> m, (a, b) -> a));
                for (CommentedMovieDto dto : data) {
                    if (dto.getMovieId() == null) {
                        continue;
                    }
                    var m = map.get(dto.getMovieId());
                    if (m == null) {
                        continue;
                    }
                    dto.setTitle(m.getTitle());
                    dto.setPosterUrl(m.getPosterUrl());
                }
            }
        } catch (Exception ignored) {
        }
    }
}

