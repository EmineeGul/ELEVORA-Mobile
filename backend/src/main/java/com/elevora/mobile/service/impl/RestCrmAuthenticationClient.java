package com.elevora.mobile.service.impl;

import com.elevora.mobile.config.AuthProperties;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.service.CrmAuthenticationClient;
import java.net.URI;
import java.net.http.HttpClient;
import java.time.Duration;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.client.*;

@Component
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class RestCrmAuthenticationClient implements CrmAuthenticationClient {
    private final RestClient client;

    public RestCrmAuthenticationClient(AuthProperties properties) {
        String baseUrl = properties.crmBaseUrl();
        String serviceToken = properties.crmServiceToken();
        if (!StringUtils.hasText(baseUrl) || !StringUtils.hasText(serviceToken)) {
            client = null;
            return;
        }
        URI uri = URI.create(baseUrl);
        if (!"https".equalsIgnoreCase(uri.getScheme()) || uri.getHost() == null || uri.getUserInfo() != null
                || uri.getQuery() != null || uri.getFragment() != null) {
            throw new IllegalStateException("CRM base URL must use HTTPS");
        }
        var factory = new JdkClientHttpRequestFactory(HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(2)).followRedirects(HttpClient.Redirect.NEVER).build());
        factory.setReadTimeout(Duration.ofSeconds(3));
        client = RestClient.builder().baseUrl(baseUrl).requestFactory(factory)
                .defaultHeaders(headers -> headers.setBearerAuth(serviceToken)).build();
    }

    @Override
    public Identity authenticate(String email, String password) {
        return call("/internal/mobile-auth/login", new Credentials(email, password), true);
    }

    @Override
    public Identity currentAccess(long crmOrganizationId, long crmUserId) {
        return call("/internal/mobile-auth/access", new AccessRequest(crmOrganizationId, crmUserId), false);
    }

    private Identity call(String path, Object body, boolean login) {
        if (client == null) {
            throw AuthFailure.unavailable();
        }
        try {
            var response = client.post().uri(path).contentType(MediaType.APPLICATION_JSON).body(body).retrieve()
                    .onStatus(status -> status.value() != 200, (request, result) -> {
                        int status = result.getStatusCode().value();
                        if (login && status == 401) {
                            throw AuthFailure.unauthorized();
                        }
                        if (status == 403) {
                            throw AuthFailure.forbidden();
                        }
                        throw AuthFailure.unavailable();
                    }).body(Identity.class);
            if (response == null) {
                throw AuthFailure.unavailable();
            }
            return response;
        } catch (RestClientException ex) {
            throw AuthFailure.unavailable();
        }
    }

    private record Credentials(String email, String password) {
        @Override
        public String toString() { return "Credentials"; }
    }

    private record AccessRequest(long crmOrganizationId, long crmUserId) {}
}
