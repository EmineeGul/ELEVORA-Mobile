package com.elevora.mobile.config;

import com.elevora.mobile.exception.ApiErrors;
import com.elevora.mobile.security.BearerAuthenticationFilter;
import com.elevora.mobile.security.TokenService;
import com.elevora.mobile.service.AuthService;
import java.time.Clock;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.authentication.AnonymousAuthenticationFilter;

@Configuration(proxyBeanMethods = false)
@EnableMethodSecurity
public class MobileSecurityConfig {
    @Bean
    Clock authClock() {
        return Clock.systemUTC();
    }

    @Configuration(proxyBeanMethods = false)
    @Profile("!bootstrap")
    @EnableConfigurationProperties(AuthProperties.class)
    static class RuntimeSecurity {
        @Bean
        @org.springframework.core.annotation.Order(1)
        SecurityFilterChain crmAssignments(HttpSecurity http, AuthProperties properties, ApiErrors errors)
                throws Exception {
            configureStateless(http, errors);
            String token = properties.crmServiceToken();
            return http.securityMatcher("/internal/crm/task-assignments",
                            "/internal/crm/field-records", "/internal/crm/field-files/{fileId}",
                            "/internal/crm/reports/{event}/{part}", "/internal/crm/review")
                    .authorizeHttpRequests(rules -> rules.anyRequest().access((authentication, context) -> {
                        var request = context.getRequest();
                        var headers = request.getHeaders("Authorization");
                        boolean valid = "POST".equals(request.getMethod()) && token != null && !token.isBlank()
                                && headers.hasMoreElements()
                                && java.security.MessageDigest.isEqual(
                                        ("Bearer " + token).getBytes(java.nio.charset.StandardCharsets.UTF_8),
                                        headers.nextElement().getBytes(java.nio.charset.StandardCharsets.UTF_8))
                                && !headers.hasMoreElements();
                        return new org.springframework.security.authorization.AuthorizationDecision(valid);
                    })).build();
        }

        @Bean
        PasswordEncoder passwordEncoder() {
            return new BCryptPasswordEncoder();
        }

        @Bean
        SecurityFilterChain mobileSecurity(HttpSecurity http, TokenService tokens, AuthService auth,
                                           ApiErrors errors, Clock clock,
                                           org.springframework.core.env.Environment environment) throws Exception {
            configureStateless(http, errors);
            if (environment.matchesProfiles("production")) {
                http.authorizeHttpRequests(rules -> rules
                        .requestMatchers(org.springframework.http.HttpMethod.GET, "/api/health").permitAll());
            }
            return http.authorizeHttpRequests(requests -> requests
                            .requestMatchers("/internal/**").denyAll()
                            .requestMatchers(BearerAuthenticationFilter.LOGIN, BearerAuthenticationFilter.REFRESH).permitAll()
                            .anyRequest().authenticated())
                    .addFilterBefore(new BearerAuthenticationFilter(tokens, auth, errors, clock),
                            AnonymousAuthenticationFilter.class)
                    .build();
        }
    }

    @Bean
    @Profile("bootstrap")
    SecurityFilterChain bootstrapSecurity(HttpSecurity http, ApiErrors errors) throws Exception {
        configureStateless(http, errors);
        return http.authorizeHttpRequests(requests -> requests.anyRequest().denyAll()).build();
    }

    private static void configureStateless(HttpSecurity http, ApiErrors errors) throws Exception {
        http.csrf(AbstractHttpConfigurer::disable)
                .httpBasic(AbstractHttpConfigurer::disable)
                .formLogin(AbstractHttpConfigurer::disable)
                .logout(AbstractHttpConfigurer::disable)
                .requestCache(AbstractHttpConfigurer::disable)
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .exceptionHandling(handler -> handler
                        .authenticationEntryPoint((request, response, failure) -> errors.write(response, HttpStatus.UNAUTHORIZED))
                        .accessDeniedHandler((request, response, failure) -> errors.write(response, HttpStatus.FORBIDDEN)));
    }
}
