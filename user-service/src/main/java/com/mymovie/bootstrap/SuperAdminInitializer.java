package com.mymovie.bootstrap;

import com.mymovie.config.BootstrapAdminProperties;
import com.mymovie.entity.User;
import com.mymovie.mapper.UserMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.security.SecureRandom;

@Component
@RequiredArgsConstructor
public class SuperAdminInitializer implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(SuperAdminInitializer.class);
    private static final SecureRandom RANDOM = new SecureRandom();

    private final BootstrapAdminProperties props;
    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(ApplicationArguments args) {
        if (!props.isEnabled()) return;

        User exists = userMapper.selectFirstByRole("SUPER_ADMIN");
        if (exists != null) {
            String rawPassword = props.getPassword();
            if (rawPassword != null && !rawPassword.isBlank()) {
                String encoded = passwordEncoder.encode(rawPassword);
                userMapper.updateRoleAndPassword(exists.getUsername(), "SUPER_ADMIN", encoded);
                log.warn("已重置超级管理员 {} 的密码为配置值。", exists.getUsername());
            }
            return;
        }

        String username = (props.getUsername() == null || props.getUsername().isBlank()) ? "0000" : props.getUsername().trim();
        String phone = (props.getPhone() == null || props.getPhone().isBlank()) ? "13900000000" : props.getPhone().trim();
        String nickname = (props.getNickname() == null || props.getNickname().isBlank()) ? "超级管理员" : props.getNickname().trim();
        String rawPassword = (props.getPassword() == null || props.getPassword().isBlank())
                ? generatePassword(12)
                : props.getPassword();

        User u0 = userMapper.selectByUsername(username);
        String encoded = passwordEncoder.encode(rawPassword);
        if (u0 != null) {
            userMapper.updateRoleAndPassword(username, "SUPER_ADMIN", encoded);
            log.warn("已将用户 {} 升级为 SUPER_ADMIN。初始密码：{}", username, rawPassword);
            return;
        }

        User user = new User();
        user.setUsername(username);
        user.setPhone(phone);
        user.setPassword(encoded);
        user.setNickname(nickname);
        user.setAvatarUrl("https://i.pravatar.cc/150?img=1");
        user.setSignature("");
        user.setRole("SUPER_ADMIN");
        try {
            userMapper.insert(user);
            log.warn("已自动创建超级管理员账号：{}  初始密码：{}", username, rawPassword);
        } catch (Exception e) {
            log.error("自动创建超级管理员失败：{}", e.getMessage());
        }
    }

    private String generatePassword(int len) {
        final String chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789";
        StringBuilder sb = new StringBuilder(len);
        for (int i = 0; i < len; i++) {
            sb.append(chars.charAt(RANDOM.nextInt(chars.length())));
        }
        return sb.toString();
    }
}

