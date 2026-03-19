package com.mymovie.entity;

import lombok.Data;

import java.time.LocalDateTime;

@Data
public class WatchStatus {
    private Long userId;
    private Long movieId;
    private Boolean watched;
    private LocalDateTime updatedAt;
}

