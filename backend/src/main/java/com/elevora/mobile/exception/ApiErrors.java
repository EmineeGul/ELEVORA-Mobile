package com.elevora.mobile.exception;

import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.http.*;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.ErrorResponse;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;
import tools.jackson.databind.ObjectMapper;

@RestControllerAdvice
public class ApiErrors {
    private final ObjectMapper json;

    public ApiErrors(ObjectMapper json) {
        this.json = json;
    }

    public record ErrorBody(int status, String code) {}

    public void write(HttpServletResponse response, HttpStatus status) throws IOException {
        response.setStatus(status.value());
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setHeader(HttpHeaders.CACHE_CONTROL, "no-store");
        if (status == HttpStatus.UNAUTHORIZED) {
            response.setHeader(HttpHeaders.WWW_AUTHENTICATE, "Bearer");
        }
        json.writeValue(response.getOutputStream(), body(status));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorBody> handle(Exception error) {
        HttpStatus status;
        if (error instanceof AuthFailure failure) {
            status = failure.status();
        } else if (error instanceof AccessDeniedException) {
            status = HttpStatus.FORBIDDEN;
        } else if (error instanceof MethodArgumentNotValidException || error instanceof HttpMessageNotReadableException) {
            status = HttpStatus.BAD_REQUEST;
        } else if (error instanceof ErrorResponse webError) {
            status = HttpStatus.valueOf(webError.getStatusCode().value());
        } else {
            status = HttpStatus.INTERNAL_SERVER_ERROR;
        }
        var response = ResponseEntity.status(status).cacheControl(CacheControl.noStore());
        if (status == HttpStatus.UNAUTHORIZED) {
            response.header(HttpHeaders.WWW_AUTHENTICATE, "Bearer");
        }
        return response.body(body(status));
    }

    private ErrorBody body(HttpStatus status) {
        return new ErrorBody(status.value(), status.name());
    }
}
