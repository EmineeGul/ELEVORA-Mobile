package com.elevora.mobile.exception;

import org.springframework.http.HttpStatus;

public class AuthFailure extends RuntimeException {
    private final HttpStatus status;

    public AuthFailure(HttpStatus status) {
        this.status = status;
    }

    public HttpStatus status() { return status; }

    public static AuthFailure unauthorized() { return new AuthFailure(HttpStatus.UNAUTHORIZED); }
    public static AuthFailure forbidden() { return new AuthFailure(HttpStatus.FORBIDDEN); }
    public static AuthFailure unavailable() { return new AuthFailure(HttpStatus.SERVICE_UNAVAILABLE); }
}
