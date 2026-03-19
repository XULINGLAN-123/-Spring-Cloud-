package com.mymovie.mapper;

import com.mymovie.entity.Rating;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface RatingMapper {
    Map<String, Object> selectAvgAndCountByMovieId(@Param("movieId") Long movieId);
    int insertOrUpdate(Rating rating);
    Rating selectByUserAndMovie(@Param("userId") Long userId, @Param("movieId") Long movieId);
    List<Rating> selectByUserId(Long userId);
    List<Rating> selectAllRatings();
    List<Map<String, Object>> selectUserRatingMatrix();

    List<Long> selectPopularMovieIds(@Param("limit") int limit);
}

