package com.mymovie.entity;

import lombok.Data;

import java.time.LocalDateTime;

@Data
public class User {
    private Long id;
    private String username;
    private String phone;
    private String password;
    private String nickname;
    private String avatarUrl;
    private String signature;
    private String role; // USER / SUPER_ADMIN
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}

