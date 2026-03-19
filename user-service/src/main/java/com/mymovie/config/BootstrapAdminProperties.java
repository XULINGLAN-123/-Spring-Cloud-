package com.mymovie.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;

@Data
@ConfigurationProperties(prefix = "bootstrap.super-admin")
public class BootstrapAdminProperties {
    private boolean enabled = true;
    private String username = "0000";
    private String phone = "13900000000";
    private String nickname = "超级管理员";
    private String password;
}

