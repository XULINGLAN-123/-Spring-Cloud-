package com.mymovie.service;

import com.mymovie.entity.User;
import com.mymovie.mapper.UserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;

    public User getById(Long id) {
        return userMapper.selectById(id);
    }

    public User getByUsername(String username) {
        return userMapper.selectByUsername(username);
    }

    public User getByPhone(String phone) {
        return userMapper.selectByPhone(phone);
    }

    public synchronized String generateNextUsername() {
        int max = userMapper.selectMaxNumericUsername();
        int next = max + 1;
        if (next > 9999) {
            throw new RuntimeException("用户名已达上限(9999)");
        }
        return String.format("%04d", next);
    }

    public User registerByPhone(String phone, String password, String nickname) {
        if (userMapper.selectByPhone(phone) != null) {
            throw new RuntimeException("该手机号已注册");
        }
        String username = generateNextUsername();
        if (userMapper.selectByUsername(username) != null) {
            throw new RuntimeException("用户名分配失败，请重试");
        }

        User user = new User();
        user.setUsername(username);
        user.setPhone(phone);
        user.setPassword(passwordEncoder.encode(password));
        user.setNickname(nickname);
        user.setAvatarUrl(defaultAvatarUrl());
        user.setSignature("");
        user.setRole("USER");
        userMapper.insert(user);
        user.setPassword(null);
        return user;
    }

    public boolean checkPassword(User user, String rawPassword) {
        return passwordEncoder.matches(rawPassword, user.getPassword());
    }

    public User updateProfile(Long userId, String nickname, String avatarUrl, String signature) {
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }
        if (nickname == null || nickname.trim().isEmpty()) {
            throw new RuntimeException("昵称不能为空");
        }
        user.setNickname(nickname.trim());
        user.setAvatarUrl((avatarUrl == null || avatarUrl.trim().isEmpty()) ? user.getAvatarUrl() : avatarUrl.trim());
        user.setSignature(signature == null ? "" : signature.trim());
        userMapper.updateProfile(user);
        user.setPassword(null);
        return user;
    }

    private String defaultAvatarUrl() {
        return "https://i.pravatar.cc/150?img=11";
    }
}

