package com.mymovie.service;

import com.mymovie.entity.WatchStatus;
import com.mymovie.mapper.WatchStatusMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class WatchStatusService {

    private final WatchStatusMapper watchStatusMapper;

    public Boolean getWatched(Long userId, Long movieId) {
        WatchStatus ws = watchStatusMapper.selectByUserAndMovie(userId, movieId);
        return ws == null ? null : ws.getWatched();
    }

    public void setWatched(Long userId, Long movieId, boolean watched) {
        watchStatusMapper.insertOrUpdate(userId, movieId, watched);
    }
}

