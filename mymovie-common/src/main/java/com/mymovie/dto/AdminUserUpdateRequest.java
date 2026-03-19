package com.mymovie.dto;

import lombok.Data;

@Data
public class AdminUserUpdateRequest {
    private String role;
    private String password;
}
