package com.elevora.mobile.service.impl;

import com.elevora.mobile.config.AuthProperties;
import com.elevora.mobile.dto.request.CrmAssignmentReference;
import com.elevora.mobile.dto.response.CrmAssignment;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.service.CrmAuthenticationClient;
import com.elevora.mobile.service.CrmTaskAssetService.Assets;
import java.net.URI;
import java.net.http.HttpClient;
import java.time.Duration;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;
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
        this(properties, false);
    }

    @Autowired
    RestCrmAuthenticationClient(AuthProperties properties, Environment environment) {
        this(properties, java.util.Arrays.equals(environment.getActiveProfiles(), new String[]{"local"}));
    }

    private RestCrmAuthenticationClient(AuthProperties properties, boolean localOnly) {
        String baseUrl = properties.crmBaseUrl();
        String serviceToken = properties.crmServiceToken();
        if (!StringUtils.hasText(baseUrl) || !StringUtils.hasText(serviceToken)) {
            client = null;
            return;
        }
        URI uri = URI.create(baseUrl);
        boolean localHttp = localOnly && "http://localhost:8081".equals(baseUrl);
        if ((!localHttp && !"https".equalsIgnoreCase(uri.getScheme())) || uri.getHost() == null || uri.getUserInfo() != null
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
        return call("/internal/mobile-auth/login", new Credentials(email, password), true, Identity.class);
    }

    @Override
    public Identity changeInitialPassword(String email, String password, String newPassword, String confirmation) {
        record InitialPassword(String email, String password, String newPassword, String confirmation) {
            @Override
            public String toString() { return "InitialPassword"; }
        }
        return call("/internal/mobile-auth/login",
                new InitialPassword(email, password, newPassword, confirmation), true, Identity.class);
    }

    @Override
    public Identity currentAccess(long crmOrganizationId, long crmUserId) {
        return call(ACCESS, new AccessRequest(crmOrganizationId, crmUserId), false, Identity.class);
    }

    record Acceptance(long crmOrganizationId, long crmTaskId, long crmUserId, long assignmentId,
                      java.time.OffsetDateTime acceptedAt) {}

    private static final String QR = "/internal/mobile-auth/resolve-qr";

    record Device(long organization, long person, long customerId, long elevatorId,
                         String elevatorCode, String brand, String model, String serial, String capacity,
                         String customerName, String address, String customerAddress,
                         java.util.Set<String> activeTaskKeys, java.util.Set<String> maintenanceNumbers) {
        @Override public String toString() { return "Device"; }
    }

    Device resolveQr(long organization, long person, long version, long passwordVersion, String code) {
        record Request(long organization, long person, long version, long passwordVersion, String code) {
            @Override public String toString() { return "QrRequest"; }
        }
        return call(QR, new Request(organization, person, version, passwordVersion, code), false, Device.class);
    }

    private static final String ACCESS = "/internal/mobile-auth/access";
    private static final String TASK_DRAFT = "/internal/mobile-auth/task-draft";

    void sendDraft(com.elevora.mobile.dto.request.CrmDraftEvent event) {
        record Receipt(long assignmentId, long formId, long version) {}
        var receipt = call(TASK_DRAFT, event, false, Receipt.class);
        if (receipt.assignmentId() != event.assignmentId() || receipt.formId() != event.formId()
                || receipt.version() != event.version()) throw AuthFailure.unavailable();
    }

    void sendWork(com.elevora.mobile.dto.request.CrmWorkEvent event) {
        record Receipt(long eventId) {}
        var receipt = call("/internal/mobile-auth/task-work", event, false, Receipt.class);
        if (receipt.eventId() != event.eventId()) throw AuthFailure.unavailable();
    }

    Acceptance accept(com.elevora.mobile.repository.CrmAssignmentRepository.Owner owner) {
        record Request(long crmOrganizationId, long crmTaskId, long crmUserId, Long assignmentId,
                       long version, long sessionVersion) {}
        return call("/internal/mobile-auth/task-acceptance", new Request(owner.crmOrganizationId(),
                owner.crmTaskId(), owner.crmUserId(), owner.assignmentId(), owner.version(), owner.sessionVersion()),
                false, Acceptance.class);
    }

    CrmAssignment assignment(CrmAssignmentReference reference) {
        return call("/internal/mobile-auth/task-assignment", reference, false, CrmAssignment.class);
    }

    com.elevora.mobile.service.CrmTaskAssetService.Label[] labels(long organization, long person,
            java.util.List<Long> tasks, long version) {
        record Request(long organization, long person, java.util.List<Long> tasks, long version) {}
        return call("/internal/mobile-auth/task-labels", new Request(organization, person, tasks, version),
                false, com.elevora.mobile.service.CrmTaskAssetService.Label[].class);
    }

    Assets assignedTaskAssets(long organization, long user, long task, long version) {
        return call("/internal/mobile-auth/task-assets",
                new AssetRequest(organization, user, task, version), false, Assets.class);
    }

    private record AssetRequest(long crmOrganizationId, long crmUserId, long crmTaskId, long sessionVersion) {}

    private <T> T call(String path, Object body, boolean login, Class<T> responseType) {
        if (client == null) {
            throw AuthFailure.unavailable();
        }
        try {
            var response = client.post().uri(path).contentType(MediaType.APPLICATION_JSON).body(body).retrieve()
                    .onStatus(status -> status.value() != 200, (request, result) -> {
                        int status = result.getStatusCode().value();
                        if (QR.equals(path)) {
                            if (status == 404) throw new AuthFailure(org.springframework.http.HttpStatus.NOT_FOUND);
                            // Internal authentication failures are not mobile user credentials.
                            throw AuthFailure.unavailable();
                        }
                        if (TASK_DRAFT.equals(path)) {
                            var code = org.springframework.http.HttpStatus.resolve(status);
                            if (code != null && code.isError()) throw new AuthFailure(code);
                        }
                        if (login && (status == 428 || status == 422)) {
                            throw new AuthFailure(org.springframework.http.HttpStatus.valueOf(status));
                        }
                        if (login && status == 401) {
                            throw AuthFailure.unauthorized();
                        }
                        if (status == 403) {
                            if (ACCESS.equals(path) && !"denied".equals(result.getHeaders().getFirst("X-Mobile-Access"))) {
                                throw AuthFailure.unavailable();
                            }
                            throw AuthFailure.forbidden();
                        }
                        throw AuthFailure.unavailable();
                    }).body(responseType);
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
