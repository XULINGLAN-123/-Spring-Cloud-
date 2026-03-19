package com.mymovie.controller;

import com.mymovie.common.Result;
import com.mymovie.mapper.UserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/internal/users")
@RequiredArgsConstructor
public class InternalUserController {

    private final UserMapper userMapper;

    @GetMapping("/nicknames")
    public Result<Map<Long, String>> nicknames(@RequestParam("ids") String idsCsv) {
        List<Long> ids = com.mymovie.util.Ids.parseCsv(idsCsv);
        if (ids.isEmpty()) return Result.success(Map.of());
        List<Map<String, Object>> rows = userMapper.selectNicknamesByIds(ids);
        Map<Long, String> out = new HashMap<>();
        for (Map<String, Object> r : rows) {
            Object idObj = r.get("id");
            if (!(idObj instanceof Number)) continue;
            Long id = ((Number) idObj).longValue();
            String nickname = r.get("nickname") == null ? null : String.valueOf(r.get("nickname"));
            String username = r.get("username") == null ? null : String.valueOf(r.get("username"));
            String chosen = (nickname == null || nickname.isBlank()) ? username : nickname;
            if (chosen != null) out.put(id, chosen);
        }
        return Result.success(out);
    }
}

