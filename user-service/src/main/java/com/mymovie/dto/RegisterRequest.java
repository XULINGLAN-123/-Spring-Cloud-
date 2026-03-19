package com.mymovie.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class RegisterRequest {
    @NotBlank(message = "手机号不能为空")
    private String phone;

    @NotBlank(message = "验证码不能为空")
    private String code;

    @NotBlank(message = "昵称不能为空")
    @Size(min = 1, max = 50)
    private String nickname;

    @NotBlank(message = "密码不能为空")
    @Size(min = 6)
    private String password;
}

