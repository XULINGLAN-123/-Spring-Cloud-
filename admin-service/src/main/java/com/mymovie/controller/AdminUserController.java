package com.mymovie.controller;

import com.mymovie.client.UserAdminClient;
import com.mymovie.common.Result;
import com.mymovie.dto.AdminUserUpdateRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/admin/users")
@RequiredArgsConstructor
public class AdminUserController {

    private final UserAdminClient userAdminClient;

    @GetMapping
    public Result<Map<String, Object>> list(@RequestParam(defaultValue = "1") int page,
                                            @RequestParam(defaultValue = "20") int size,
                                            @RequestParam(required = false) String keyword,
                                            Authentication auth) {
        if (auth == null) return Result.error(403, "仅超级管理员可访问");
        return userAdminClient.list(page, size, keyword);
    }

    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id,
                              @Valid @RequestBody AdminUserUpdateRequest req,
                              Authentication auth) {
        if (auth == null) return Result.error(403, "仅超级管理员可访问");
        Long me = (Long) auth.getPrincipal();
        if (me != null && me.equals(id) && req.getRole() != null && !"SUPER_ADMIN".equals(req.getRole())) {
            return Result.error(400, "不能取消自己的超级管理员权限");
        }
        return userAdminClient.update(id, req);
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id, Authentication auth) {
        if (auth == null) return Result.error(403, "仅超级管理员可访问");
        Long me = (Long) auth.getPrincipal();
        if (me != null && me.equals(id)) {
            return Result.error(400, "不能删除自己");
        }
        return userAdminClient.delete(id);
    }
}
