package com.elevora.mobile.integration;

import com.elevora.mobile.config.AuthProperties;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.security.AccessIdentity;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.security.TokenService;
import com.elevora.mobile.service.CrmAuthenticationClient;
import com.elevora.mobile.service.CrmAuthenticationClient.Identity;
import java.time.Clock;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.*;
import jakarta.servlet.Filter;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.*;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.*;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.context.WebApplicationContext;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@Import(AuthenticationIntegrationTests.Fixtures.class)
@EnabledIfEnvironmentVariable(named = "AUTH_TEST_DB_URL", matches = ".+")
class AuthenticationIntegrationTests {
    @Autowired WebApplicationContext context;
    @Autowired @Qualifier("springSecurityFilterChain") Filter security;
    @Autowired CrmAuthenticationClient crm;
    @Autowired JdbcTemplate sql;
    @Autowired TokenService tokens;
    @Autowired AuthProperties properties;
    @Autowired ObjectMapper json;
    @Autowired Clock clock;

    private MockMvc mvc;

    @DynamicPropertySource
    static void database(DynamicPropertyRegistry registry) {
        String url = System.getenv("AUTH_TEST_DB_URL");
        if (!url.matches("jdbc:postgresql://(?:localhost|127\\.0\\.0\\.1):[0-9]+/elevora_auth_test")) {
            throw new IllegalArgumentException("Use the isolated local elevora_auth_test database");
        }
        registry.add("spring.datasource.url", () -> url);
        registry.add("spring.datasource.username", () -> System.getenv("AUTH_TEST_DB_USER"));
        registry.add("spring.datasource.password", () -> System.getenv().getOrDefault("AUTH_TEST_DB_PASSWORD", ""));
        registry.add("mobile.auth.jwt-key", AuthenticationIntegrationTests::testSigningKey);
        registry.add("spring.jpa.hibernate.ddl-auto", () -> "validate");
    }

    private static String testSigningKey() {
        byte[] bytes = new byte[32];
        new java.security.SecureRandom().nextBytes(bytes);
        return java.util.Base64.getEncoder().encodeToString(bytes);
    }

    @BeforeEach
    void setup() {
        sql.update("delete from mobil_oturumlar");
        sql.update("delete from mobil_cihazlar");
        sql.update("delete from kullanici_rolleri");
        sql.update("delete from kullanicilar");
        sql.update("delete from organizasyonlar");
        reset(crm);
        mvc = MockMvcBuilders.webAppContextSetup(context).addFilters(security).build();
    }

    @ParameterizedTest
    @EnumSource(MobileRole.class)
    void loginAndMeUseVerifiedProfile(MobileRole role) throws Exception {
        Identity identity = allow(role, 10, 20);
        JsonNode session = login(identity, "device-1");
        assertEquals(role.name(), session.path("user").path("role").asString());
        assertEquals(900, session.path("expiresIn").asInt());
        mvc.perform(get("/api/auth/me").param("userId", "999").param("organizationId", "990")
                        .header("Authorization", bearer(session)))
                .andExpect(status().isOk()).andExpect(jsonPath("$.crmUserId").value(20))
                .andExpect(jsonPath("$.role").value(role.name()));
        String hash = sql.queryForObject("select refresh_token_hash from mobil_oturumlar", String.class);
        assertEquals(tokens.hashRefresh(refreshToken(session)), hash);
        assertNotEquals(refreshToken(session), hash);
        assertEquals(0, sql.queryForObject("""
                select count(*) from information_schema.columns
                where table_schema = 'public' and table_name in ('kullanicilar', 'mobil_oturumlar')
                and (column_name like '%parola%' or column_name like '%password%')
                """, Integer.class));
        assertFalse(session.toString().contains("password"));
    }

    @ParameterizedTest
    @CsvSource({"false,true,true,FIELD_PERSONNEL", "true,false,true,FIELD_PERSONNEL",
                "true,true,false,FIELD_PERSONNEL", "true,true,true,SUPER_ADMIN"})
    void crmDenialsDoNotCreateSessions(boolean active, boolean organizationActive, boolean mobileAllowed, String role)
            throws Exception {
        Identity identity = new Identity(1L, 2L, "Company", "Europe/Istanbul", "Test", "User", uniqueEmail(),
                organizationActive, active, mobileAllowed, role, 1L);
        when(crm.authenticate(identity.email(), "input-only")).thenReturn(identity);
        mvc.perform(loginRequest(identity.email(), "device-1", Map.of())).andExpect(status().isForbidden());
        assertEquals(0, sessionCount());
    }

    @Test
    void invalidCredentialsAndMissingCrmFailClosed() throws Exception {
        String email = uniqueEmail();
        when(crm.authenticate(email, "input-only")).thenThrow(AuthFailure.unauthorized())
                .thenThrow(AuthFailure.unavailable());
        mvc.perform(loginRequest(email, "device-1", Map.of())).andExpect(status().isUnauthorized());
        mvc.perform(loginRequest(email, "device-1", Map.of())).andExpect(status().isServiceUnavailable());
        assertEquals(0, sessionCount());
    }

    @Test
    void missingTamperedExpiredAndCrossTenantAccessAreRejected() throws Exception {
        JsonNode session = login(allow(MobileRole.COMPANY_ADMIN, 10, 20), "device-1");
        var identity = tokens.verify(session.path("accessToken").asString(), clock.instant());
        mvc.perform(get("/api/auth/me")).andExpect(status().isUnauthorized());
        String jwt = session.path("accessToken").asString();
        int signatureStart = jwt.lastIndexOf('.') + 1;
        String tampered = jwt.substring(0, signatureStart) + (jwt.charAt(signatureStart) == 'A' ? 'B' : 'A')
                + jwt.substring(signatureStart + 1);
        authorize(tampered, 401);
        authorize(tokens.issue(identity, clock.instant().minus(properties.accessTtl()).minusSeconds(1)), 401);
        var differentTenant = new AccessIdentity(identity.userId(), identity.organizationId() + 1,
                identity.role(), identity.sessionId());
        authorize(tokens.issue(differentTenant, clock.instant()), 401);
    }

    @Test
    void forgedLoginRoleAndTenantCannotGrantManagement() throws Exception {
        Identity staff = allow(MobileRole.FIELD_PERSONNEL, 10, 20);
        JsonNode session = json.readTree(mvc.perform(loginRequest(staff.email(), "device-1",
                        Map.of("role", "COMPANY_ADMIN", "organizationId", 99)))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsByteArray());
        long tenant = session.path("user").path("organizationId").asLong();
        mvc.perform(get("/test/management/{tenant}", tenant).header("Authorization", bearer(session)))
                .andExpect(status().isForbidden());
        JsonNode admin = login(allow(MobileRole.COMPANY_ADMIN, 11, 21), "device-1");
        long adminTenant = admin.path("user").path("organizationId").asLong();
        mvc.perform(get("/test/field/{tenant}", adminTenant).header("Authorization", bearer(admin)))
                .andExpect(status().isOk());
        mvc.perform(get("/test/management/{tenant}", tenant).header("Authorization", bearer(admin)))
                .andExpect(status().isForbidden());
    }

    @Test
    void refreshRotatesAndLogoutRevokesOnlyItsSession() throws Exception {
        Identity identity = allow(MobileRole.FIELD_PERSONNEL, 10, 20);
        JsonNode first = login(identity, "device-1");
        JsonNode second = login(identity, "device-2");
        JsonNode refreshed = json.readTree(mvc.perform(refresh(refreshToken(first))).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsByteArray());
        assertNotEquals(refreshToken(first), refreshToken(refreshed));
        mvc.perform(refresh(refreshToken(first))).andExpect(status().isUnauthorized());
        mvc.perform(post("/api/auth/logout").header("Authorization", bearer(refreshed)))
                .andExpect(status().isNoContent());
        mvc.perform(get("/api/auth/me").header("Authorization", bearer(refreshed))).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/auth/me").header("Authorization", bearer(second))).andExpect(status().isOk());
        mvc.perform(refresh(refreshToken(refreshed))).andExpect(status().isUnauthorized());
    }

    @Test
    void overlappingRefreshAllowsExactlyOneWinner() throws Exception {
        Identity identity = allow(MobileRole.COMPANY_ADMIN, 10, 20);
        JsonNode session = login(identity, "device-1");
        CountDownLatch crmEntered = new CountDownLatch(1);
        CountDownLatch allowCrmResponse = new CountDownLatch(1);
        when(crm.currentAccess(10, 20)).thenAnswer(call -> {
            crmEntered.countDown();
            assertTrue(allowCrmResponse.await(10, TimeUnit.SECONDS));
            return identity;
        });
        var pool = Executors.newFixedThreadPool(2);
        try {
            Callable<Integer> request = () -> mvc.perform(refresh(refreshToken(session))).andReturn().getResponse().getStatus();
            var first = pool.submit(request);
            assertTrue(crmEntered.await(10, TimeUnit.SECONDS));
            var second = pool.submit(request);
            assertThrows(TimeoutException.class, () -> second.get(250, TimeUnit.MILLISECONDS));
            allowCrmResponse.countDown();
            assertEquals(200, first.get(10, TimeUnit.SECONDS));
            assertEquals(401, second.get(10, TimeUnit.SECONDS));
            verify(crm, times(1)).currentAccess(10, 20);
        } finally {
            allowCrmResponse.countDown();
            pool.shutdownNow();
        }
    }

    @Test
    void crmOutageAndVersionChangePreventUseOfLiveSession() throws Exception {
        Identity identity = allow(MobileRole.COMPANY_ADMIN, 10, 20);
        JsonNode session = login(identity, "device-1");
        when(crm.currentAccess(10, 20)).thenThrow(AuthFailure.unavailable());
        mvc.perform(refresh(refreshToken(session))).andExpect(status().isServiceUnavailable());
        mvc.perform(get("/api/auth/me").header("Authorization", bearer(session))).andExpect(status().isServiceUnavailable());
        Identity updated = new Identity(10L, 20L, "Company", "Europe/Istanbul", "Test", "User", identity.email(),
                true, true, true, "FIELD_PERSONNEL", 2L);
        doReturn(updated).when(crm).currentAccess(10, 20);
        mvc.perform(refresh(refreshToken(session))).andExpect(status().isUnauthorized());
        when(crm.authenticate(identity.email(), "input-only")).thenReturn(updated);
        JsonNode newLogin = login(updated, "device-1");
        assertEquals("FIELD_PERSONNEL", newLogin.path("user").path("role").asString());
        mvc.perform(get("/api/auth/me").header("Authorization", bearer(session))).andExpect(status().isUnauthorized());
        assertEquals(1, sql.queryForObject("select count(*) from mobil_oturumlar where iptal_tarihi is not null", Integer.class));
    }

    @Test
    void invalidBodyReturns400AndRepeatedAttempts429() throws Exception {
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("BAD_REQUEST"));
        String email = uniqueEmail();
        when(crm.authenticate(email, "input-only")).thenThrow(AuthFailure.unauthorized());
        for (int i = 0; i < 10; i++) {
            mvc.perform(loginRequest(email, "device-1", Map.of())).andExpect(status().isUnauthorized());
        }
        mvc.perform(loginRequest(email, "device-1", Map.of())).andExpect(status().isTooManyRequests());
        verify(crm, times(10)).authenticate(email, "input-only");
    }

    private Identity allow(MobileRole role, long organization, long user) {
        Identity identity = new Identity(organization, user, "Company", "Europe/Istanbul", "Test", "User",
                uniqueEmail(), true, true, true, role.name(), 1L);
        when(crm.authenticate(identity.email(), "input-only")).thenReturn(identity);
        when(crm.currentAccess(organization, user)).thenReturn(identity);
        return identity;
    }

    private JsonNode login(Identity identity, String device) throws Exception {
        return json.readTree(mvc.perform(loginRequest(identity.email(), device, Map.of())).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsByteArray());
    }

    private RequestBuilder loginRequest(String email, String device, Map<String, Object> extra) {
        var body = new HashMap<>(extra);
        body.putAll(Map.of("email", email, "password", "input-only", "deviceId", device, "platform", "ANDROID"));
        return post("/api/auth/login").with(request -> {
                    request.setRemoteAddr("test-" + email);
                    return request;
                }).contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsBytes(body));
    }

    private RequestBuilder refresh(String refreshToken) {
        return post("/api/auth/refresh").contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsBytes(Map.of("refreshToken", refreshToken)));
    }

    private void authorize(String jwt, int expected) throws Exception {
        mvc.perform(get("/api/auth/me").header("Authorization", "Bearer " + jwt)).andExpect(status().is(expected));
    }

    private int sessionCount() { return sql.queryForObject("select count(*) from mobil_oturumlar", Integer.class); }
    private String uniqueEmail() { return java.util.UUID.randomUUID() + "@example.test"; }
    private String bearer(JsonNode node) { return "Bearer " + node.path("accessToken").asString(); }
    private String refreshToken(JsonNode node) { return node.path("refreshToken").asString(); }

    @TestConfiguration(proxyBeanMethods = false)
    static class Fixtures {
        @Bean @Primary CrmAuthenticationClient crmStub() { return mock(CrmAuthenticationClient.class); }
        @Bean PolicyEndpoints policyEndpoints() { return new PolicyEndpoints(); }
    }

    @RestController
    static class PolicyEndpoints {
        @GetMapping("/test/management/{tenant}")
        @PreAuthorize("hasAuthority('COMPANY_MANAGEMENT') and @tenantContext.owns(#tenant)")
        public void management(@PathVariable long tenant) {}

        @GetMapping("/test/field/{tenant}")
        @PreAuthorize("hasAuthority('FIELD_WORK') and @tenantContext.owns(#tenant)")
        public void field(@PathVariable long tenant) {}
    }
}
