package com.mymovie.client;

import com.mymovie.common.Result;
import com.mymovie.dto.AdminUserUpdateRequest;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@FeignClient(name = "mymovie-user-service", contextId = "userAdminClient")
public interface UserAdminClient {

    @GetMapping("/internal/admin/users")
    Result<Map<String, Object>> list(@RequestParam(defaultValue = "1") int page,
                                     @RequestParam(defaultValue = "20") int size,
                                     @RequestParam(required = false) String keyword);

    @PutMapping("/internal/admin/users/{id}")
    Result<Void> update(@PathVariable("id") Long id, @RequestBody AdminUserUpdateRequest req);

    @DeleteMapping("/internal/admin/users/{id}")
    Result<Void> delete(@PathVariable("id") Long id);
}
