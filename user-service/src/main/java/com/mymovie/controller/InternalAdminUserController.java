package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.dto.AdminUserUpdateRequest;
import com.mymovie.entity.User;
import com.mymovie.mapper.UserMapper;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/internal/admin/users")
@RequiredArgsConstructor
public class InternalAdminUserController {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;

    @GetMapping
    public Result<Map<String, Object>> list(@RequestParam(defaultValue = "1") int page,
                                            @RequestParam(defaultValue = "20") int size,
                                            @RequestParam(required = false) String keyword) {
        int offset = (page - 1) * size;
        List<User> items = userMapper.selectPage(offset, size, keyword);
        for (User u : items) u.setPassword(null);
        long total = userMapper.count(keyword);
        return Result.success(Map.of("items", items, "total", total, "page", page, "size", size));
    }

    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody AdminUserUpdateRequest req) {
        if (req.getRole() != null && !req.getRole().isBlank()) {
            String role = req.getRole().trim();
            if (!"USER".equals(role) && !"SUPER_ADMIN".equals(role)) {
                return Result.error(400, "role 只能是 USER 或 SUPER_ADMIN");
            }
            userMapper.updateRoleById(id, role);
        }
        if (req.getPassword() != null && !req.getPassword().isBlank()) {
            if (req.getPassword().length() < 6) {
                return Result.error(400, "密码至少6位");
            }
            userMapper.updatePasswordById(id, passwordEncoder.encode(req.getPassword()));
        }
        return Result.success(null);
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        userMapper.deleteById(id);
        return Result.success(null);
    }
}
