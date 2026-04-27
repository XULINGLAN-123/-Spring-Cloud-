package com.mymovie.gateway.security;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;

@Component
public class GatewayAuthFilter implements GlobalFilter, Ordered {

    private static final String BEARER_PREFIX = "Bearer ";
    private static final String ROLE_SUPER_ADMIN = "SUPER_ADMIN";

    private final JwtVerifier jwtVerifier;
    private final ObjectMapper objectMapper = new ObjectMapper();

    public GatewayAuthFilter(JwtVerifier jwtVerifier) {
        this.jwtVerifier = jwtVerifier;
    }

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, org.springframework.cloud.gateway.filter.GatewayFilterChain chain) {
        String path = exchange.getRequest().getURI().getPath();
        HttpMethod method = exchange.getRequest().getMethod();

        if (method == HttpMethod.OPTIONS) {
            return chain.filter(exchange);
        }

        if (isPublic(path, method)) {
            return chain.filter(exchange);
        }

        String token = extractBearer(exchange.getRequest().getHeaders());
        if (token == null || token.isBlank() || !jwtVerifier.isValid(token)) {
            return writeJson(exchange, HttpStatus.UNAUTHORIZED, 401, "未登录或登录已过期");
        }

        if (path.startsWith("/api/admin/")) {
            String role = jwtVerifier.getRole(token);
            if (!ROLE_SUPER_ADMIN.equals(role)) {
                return writeJson(exchange, HttpStatus.FORBIDDEN, 403, "无权限");
            }
        }

        // 透传用户信息，后续拆微服务时可直接复用（后端当前仍会自己解析JWT）
        Long userId = jwtVerifier.getUserId(token);
        String username = jwtVerifier.getUsername(token);
        String role = jwtVerifier.getRole(token);

        var mutated = exchange.getRequest().mutate()
                .header("X-User-Id", userId == null ? "" : String.valueOf(userId))
                .header("X-Username", username == null ? "" : username)
                .header("X-Role", role == null ? "" : role)
                .build();

        return chain.filter(exchange.mutate().request(mutated).build());
    }

    @Override
    public int getOrder() {
        return -100;
    }

    private boolean isPublic(String path, HttpMethod method) {
        if (path.startsWith("/api/auth/")) return true;
        if (path.startsWith("/api/movies/") || path.equals("/api/movies")) return true;
        if (path.equals("/api/genres")) return true;
        if (path.equals("/api/recommend")) return true;
        if (path.equals("/api/reviews") && method == HttpMethod.GET) return true;
        if (method == HttpMethod.GET && path.matches("/api/users/\\d+/public")) return true;
        if (method == HttpMethod.GET && path.matches("/api/users/\\d+/commented-movies")) return true;
        return false;
    }

    private String extractBearer(HttpHeaders headers) {
        String auth = headers.getFirst(HttpHeaders.AUTHORIZATION);
        if (auth == null) return null;
        if (!auth.startsWith(BEARER_PREFIX)) return null;
        return auth.substring(BEARER_PREFIX.length());
    }

    private Mono<Void> writeJson(ServerWebExchange exchange,
                                 HttpStatus httpStatus,
                                 int code,
                                 String message) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("code", code);
        body.put("message", message);
        body.put("data", null);
        byte[] bytes = toJsonBytes(body);
        var response = exchange.getResponse();
        response.setStatusCode(httpStatus);
        response.getHeaders().setContentType(MediaType.APPLICATION_JSON);
        return response.writeWith(Mono.just(response.bufferFactory().wrap(bytes)));
    }

    private byte[] toJsonBytes(Object o) {
        try {
            return objectMapper.writeValueAsBytes(o);
        } catch (JsonProcessingException e) {
            return ("{\"code\":500,\"message\":\"JSON序列化失败\",\"data\":null}")
                    .getBytes(StandardCharsets.UTF_8);
        }
    }
}

