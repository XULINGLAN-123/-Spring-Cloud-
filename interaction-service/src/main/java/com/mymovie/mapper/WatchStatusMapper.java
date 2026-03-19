package com.mymovie.mapper;

import com.mymovie.entity.WatchStatus;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface WatchStatusMapper {
    WatchStatus selectByUserAndMovie(@Param("userId") Long userId, @Param("movieId") Long movieId);
    int insertOrUpdate(@Param("userId") Long userId, @Param("movieId") Long movieId, @Param("watched") boolean watched);
}

