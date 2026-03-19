package com.mymovie.service;

import com.mymovie.entity.Rating;
import com.mymovie.mapper.RatingMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;

@Service
@RequiredArgsConstructor
public class RatingService {

    private final RatingMapper ratingMapper;

    public void saveOrUpdate(Long userId, Long movieId, BigDecimal rating) {
        Rating r = new Rating();
        r.setUserId(userId);
        r.setMovieId(movieId);
        r.setRating(rating);
        ratingMapper.insertOrUpdate(r);
    }

    public Rating getByUserAndMovie(Long userId, Long movieId) {
        return ratingMapper.selectByUserAndMovie(userId, movieId);
    }

    public List<Rating> getByUserId(Long userId) {
        return ratingMapper.selectByUserId(userId);
    }
}

