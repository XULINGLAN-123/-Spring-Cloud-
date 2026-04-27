package com.mymovie.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
public class PublicUserProfileResponse {
    private Long id;
    private String username;
    private String nickname;
    private String avatarUrl;
    private String signature;
    private LocalDateTime createdAt;
}
