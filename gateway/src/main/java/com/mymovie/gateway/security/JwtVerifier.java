package com.mymovie.gateway.security;

import com.mymovie.gateway.config.JwtProperties;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;

@Component
public class JwtVerifier {

    private final JwtProperties jwtProperties;

    public JwtVerifier(JwtProperties jwtProperties) {
        this.jwtProperties = jwtProperties;
    }

    public Claims parse(String token) {
        return Jwts.parser()
                .verifyWith(getSignKey())
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public boolean isValid(String token) {
        try {
            parse(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public Long getUserId(String token) {
        Claims claims = parse(token);
        return claims == null ? null : Long.parseLong(claims.getSubject());
    }

    public String getRole(String token) {
        Claims claims = parse(token);
        Object role = claims == null ? null : claims.get("role");
        return role == null ? null : String.valueOf(role);
    }

    public String getUsername(String token) {
        Claims claims = parse(token);
        Object username = claims == null ? null : claims.get("username");
        return username == null ? null : String.valueOf(username);
    }

    private SecretKey getSignKey() {
        byte[] keyBytes = jwtProperties.getSecret().getBytes(StandardCharsets.UTF_8);
        return Keys.hmacShaKeyFor(keyBytes);
    }
}

