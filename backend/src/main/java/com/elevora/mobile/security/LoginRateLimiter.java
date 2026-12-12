package com.elevora.mobile.security;

import com.elevora.mobile.exception.AuthFailure;
import java.time.Clock;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

@Component
@Profile("!bootstrap")
public class LoginRateLimiter {
    private static final int MAX_KEYS = 16384;
    private final Clock clock;
    private final Map<String, Integer> sources = new HashMap<>();
    private final Map<String, Integer> accounts = new HashMap<>();
    private long minute = Long.MIN_VALUE;

    public LoginRateLimiter(Clock clock) {
        this.clock = clock;
    }

    public synchronized void check(String source, String email) {
        long currentMinute = clock.instant().getEpochSecond() / 60;
        if (minute != currentMinute) {
            sources.clear();
            accounts.clear();
            minute = currentMinute;
        }
        String account = email.toLowerCase(Locale.ROOT);
        if (sources.size() >= MAX_KEYS || accounts.size() >= MAX_KEYS
                || sources.getOrDefault(source, 0) >= 30 || accounts.getOrDefault(account, 0) >= 10) {
            throw new AuthFailure(HttpStatus.TOO_MANY_REQUESTS);
        }
        sources.merge(source, 1, Integer::sum);
        accounts.merge(account, 1, Integer::sum);
    }
}
