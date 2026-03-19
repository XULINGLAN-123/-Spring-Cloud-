package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.dto.AuthResponse;
import com.mymovie.dto.LoginRequest;
import com.mymovie.dto.RegisterRequest;
import com.mymovie.entity.User;
import com.mymovie.service.UserService;
import com.mymovie.service.VerificationCodeService;
import com.mymovie.auth.util.JwtUtil;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final UserService userService;
    private final VerificationCodeService verificationCodeService;
    private final JwtUtil jwtUtil;

    @PostMapping("/sendCode")
    public Result<String> sendCode(@RequestParam String phone) {
        if (phone == null || phone.trim().isEmpty()) {
            return Result.error(400, "手机号不能为空");
        }
        if (userService.getByPhone(phone.trim()) != null) {
            return Result.error(400, "该手机号已注册");
        }
        String code = verificationCodeService.generateAndStore(phone.trim());
        return Result.success(code);
    }

    @PostMapping("/checkCode")
    public Result<Void> checkCode(@RequestParam String phone, @RequestParam String code) {
        if (phone == null || phone.trim().isEmpty()) {
            return Result.error(400, "手机号不能为空");
        }
        if (code == null || code.trim().isEmpty()) {
            return Result.error(400, "验证码不能为空");
        }
        boolean ok = verificationCodeService.check(phone.trim(), code.trim());
        if (!ok) {
            return Result.error(400, "验证码错误或已过期");
        }
        return Result.success(null);
    }

    @PostMapping("/register")
    public Result<AuthResponse> register(@Valid @RequestBody RegisterRequest req) {
        try {
            String phone = req.getPhone().trim();
            boolean ok = verificationCodeService.verify(phone, req.getCode().trim());
            if (!ok) {
                return Result.error(400, "验证码错误或已过期");
            }
            User user = userService.registerByPhone(phone, req.getPassword(), req.getNickname());
            String token = jwtUtil.generateToken(user.getId(), user.getUsername(), user.getRole());
            return Result.success(new AuthResponse(token, user.getId(), user.getUsername(), user.getRole()));
        } catch (RuntimeException e) {
            return Result.error(400, e.getMessage());
        }
    }

    @PostMapping("/login")
    public Result<AuthResponse> login(@Valid @RequestBody LoginRequest req) {
        String account = req.getAccount().trim();
        User user = account.matches("^\\d{11}$")
                ? userService.getByPhone(account)
                : userService.getByUsername(account);
        if (user == null || !userService.checkPassword(user, req.getPassword())) {
            return Result.error(401, "账号或密码错误");
        }
        String token = jwtUtil.generateToken(user.getId(), user.getUsername(), user.getRole());
        return Result.success(new AuthResponse(token, user.getId(), user.getUsername(), user.getRole()));
    }
}

