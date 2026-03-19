package com.mymovie.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class LoginRequest {
    @NotBlank(message = "账号不能为空")
    private String account; // 手机号或用户名(0001)
    @NotBlank(message = "密码不能为空")
    private String password;
}

