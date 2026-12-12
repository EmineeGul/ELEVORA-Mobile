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
        PasswordEncoder passwordEncoder() {
            return new BCryptPasswordEncoder();
        }

        @Bean
        SecurityFilterChain mobileSecurity(HttpSecurity http, TokenService tokens, AuthService auth,
                                           ApiErrors errors, Clock clock) throws Exception {
            configureStateless(http, errors);
            return http.authorizeHttpRequests(requests -> requests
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
