package com.mymovie.client;

import com.mymovie.common.Result;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.Map;

@FeignClient(name = "mymovie-user-service", contextId = "userClient")
public interface UserClient {

    @GetMapping("/internal/users/nicknames")
    Result<Map<Long, String>> nicknames(@RequestParam("ids") String idsCsv);
}
