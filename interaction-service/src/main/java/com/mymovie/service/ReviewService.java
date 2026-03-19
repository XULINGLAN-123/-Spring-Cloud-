package com.mymovie.service;

import com.mymovie.entity.Review;
import com.mymovie.client.UserClient;
import com.mymovie.mapper.RatingMapper;
import com.mymovie.mapper.ReviewMapper;
import com.mymovie.mapper.WatchStatusMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReviewService {

    private final ReviewMapper reviewMapper;
    private final RatingMapper ratingMapper;
    private final WatchStatusMapper watchStatusMapper;
    private final UserClient userClient;

    public void saveOrUpdate(Long userId, Long movieId, String content) {
        if (content == null || content.trim().isEmpty()) {
            throw new RuntimeException("评论内容不能为空");
        }
        if (content.length() > 2000) {
            throw new RuntimeException("评论不能超过2000字");
        }
        var ws = watchStatusMapper.selectByUserAndMovie(userId, movieId);
        boolean watched = ws == null ? (ratingMapper.selectByUserAndMovie(userId, movieId) != null) : Boolean.TRUE.equals(ws.getWatched());
        if (watched && ratingMapper.selectByUserAndMovie(userId, movieId) == null) {
            throw new RuntimeException("已看过请先评分后再发表评论；没看过请选择“没看过”后可直接评论");
        }
        Review review = new Review();
        review.setUserId(userId);
        review.setMovieId(movieId);
        review.setContent(content.trim());
        reviewMapper.insertOrUpdate(review);
    }

    public List<Review> getByMovieId(Long movieId) {
        List<Review> list = reviewMapper.selectByMovieId(movieId);
        if (list == null || list.isEmpty()) return list;
        Set<Long> userIds = new HashSet<>();
        for (Review r : list) if (r.getUserId() != null) userIds.add(r.getUserId());
        if (userIds.isEmpty()) return list;
        try {
            String csv = userIds.stream().map(String::valueOf).collect(Collectors.joining(","));
            var res = userClient.nicknames(csv);
            if (res != null && res.getCode() == 200 && res.getData() != null) {
                for (Review r : list) {
                    if (r.getUserId() == null) continue;
                    String nn = res.getData().get(r.getUserId());
                    if (nn != null && !nn.isBlank()) r.setNickname(nn);
                }
            }
        } catch (Exception ignored) {
        }
        return list;
    }

    public Review getByUserAndMovie(Long userId, Long movieId) {
        return reviewMapper.selectByUserAndMovie(userId, movieId);
    }

    public List<com.mymovie.dto.CommentedMovieDto> getCommentedMoviesByUserId(Long userId) {
        return reviewMapper.selectCommentedMoviesByUserId(userId);
    }
}

