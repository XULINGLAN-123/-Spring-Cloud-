package com.mymovie.service;

import org.springframework.stereotype.Service;

import java.security.SecureRandom;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class VerificationCodeService {

    private static final SecureRandom RANDOM = new SecureRandom();
    private static final long EXPIRE_MS = 5 * 60 * 1000; // 5分钟

    private static class CodeEntry {
        final String code;
        final long expireAt;

        CodeEntry(String code, long expireAt) {
            this.code = code;
            this.expireAt = expireAt;
        }
    }

    private final Map<String, CodeEntry> phoneToCode = new ConcurrentHashMap<>();

    public String generateAndStore(String phone) {
        String code = String.format("%06d", RANDOM.nextInt(1_000_000));
        phoneToCode.put(phone, new CodeEntry(code, System.currentTimeMillis() + EXPIRE_MS));
        return code;
    }

    public boolean check(String phone, String code) {
        CodeEntry entry = phoneToCode.get(phone);
        if (entry == null) return false;
        if (System.currentTimeMillis() > entry.expireAt) {
            phoneToCode.remove(phone);
            return false;
        }
        return entry.code.equals(code);
    }

    public boolean verify(String phone, String code) {
        CodeEntry entry = phoneToCode.get(phone);
        if (entry == null) return false;
        if (System.currentTimeMillis() > entry.expireAt) {
            phoneToCode.remove(phone);
            return false;
        }
        boolean ok = entry.code.equals(code);
        if (ok) {
            phoneToCode.remove(phone);
        }
        return ok;
    }
}

