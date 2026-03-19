package com.mymovie.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
public class UserProfileResponse {
    private Long id;
    private String username;
    private String phone;
    private String nickname;
    private String avatarUrl;
    private String signature;
    private String role;
    private LocalDateTime createdAt;
}

