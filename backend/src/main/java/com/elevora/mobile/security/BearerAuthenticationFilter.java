package com.elevora.mobile.security;

import com.elevora.mobile.dto.response.ProfileResponse;
import com.elevora.mobile.exception.ApiErrors;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.service.AuthService;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.Clock;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.servlet.util.matcher.PathPatternRequestMatcher;
import org.springframework.security.web.util.matcher.RequestMatcher;
import org.springframework.web.filter.OncePerRequestFilter;

public class BearerAuthenticationFilter extends OncePerRequestFilter {
    private static final RequestMatcher LOGOUT = PathPatternRequestMatcher.withDefaults()
            .matcher(org.springframework.http.HttpMethod.POST, "/api/auth/logout");
    public static final RequestMatcher LOGIN = PathPatternRequestMatcher.withDefaults()
            .matcher(org.springframework.http.HttpMethod.POST, "/api/auth/login");
    public static final RequestMatcher REFRESH = PathPatternRequestMatcher.withDefaults()
            .matcher(org.springframework.http.HttpMethod.POST, "/api/auth/refresh");

    private final TokenService tokens;
    private final AuthService auth;
    private final ApiErrors errors;
    private final Clock clock;

    public BearerAuthenticationFilter(TokenService tokens, AuthService auth, ApiErrors errors, Clock clock) {
        this.tokens = tokens;
        this.auth = auth;
        this.errors = errors;
        this.clock = clock;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        return LOGIN.matches(request) || REFRESH.matches(request);
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        var headers = request.getHeaders(HttpHeaders.AUTHORIZATION);
        if (!headers.hasMoreElements()) {
            chain.doFilter(request, response);
            return;
        }
        try {
            String header = headers.nextElement();
            if (headers.hasMoreElements() || !header.regionMatches(true, 0, "Bearer ", 0, 7)) {
                throw AuthFailure.unauthorized();
            }
            boolean logout = LOGOUT.matches(request);
            AccessIdentity identity = tokens.verify(header.substring(7), clock.instant(), logout);
            // A signed session can be revoked even after its user's access changes.
            ProfileResponse profile = logout ? null : auth.verifyAccess(identity);
            var authentication = UsernamePasswordAuthenticationToken.authenticated(
                    identity, null, profile == null ? java.util.List.of() : MobilePermissions.authorities(identity.role()));
            authentication.setDetails(profile);
            var context = SecurityContextHolder.createEmptyContext();
            context.setAuthentication(authentication);
            SecurityContextHolder.setContext(context);
        } catch (AuthFailure failure) {
            errors.write(response, failure.status());
            return;
        } catch (RuntimeException failure) {
            errors.write(response, HttpStatus.INTERNAL_SERVER_ERROR);
            return;
        }
        chain.doFilter(request, response);
    }
}
