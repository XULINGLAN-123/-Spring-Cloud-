package com.mymovie.mapper;

import com.mymovie.dto.CommentedMovieDto;
import com.mymovie.entity.Review;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface ReviewMapper {
    int insertOrUpdate(Review review);
    List<Review> selectByMovieId(@Param("movieId") Long movieId);
    Review selectByUserAndMovie(@Param("userId") Long userId, @Param("movieId") Long movieId);
    List<CommentedMovieDto> selectCommentedMoviesByUserId(@Param("userId") Long userId);
}

