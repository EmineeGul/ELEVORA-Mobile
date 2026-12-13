package com.elevora.mobile.integration;

import com.elevora.mobile.config.AuthProperties;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.security.AccessIdentity;
import com.elevora.mobile.security.TokenService;
import com.elevora.mobile.repository.LocalTestAccountRepository;
import com.elevora.mobile.service.impl.LocalTestAccountProvisioner;
import java.time.Clock;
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
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@Import(AuthenticationIntegrationTests.Fixtures.class)
@EnabledIfEnvironmentVariable(named = "AUTH_TEST_DB_URL", matches = ".+")
class AuthenticationIntegrationTests {
    @Autowired WebApplicationContext context;
    @Autowired @Qualifier("springSecurityFilterChain") Filter security;
    @Autowired JdbcTemplate sql;
    @Autowired org.springframework.security.crypto.password.PasswordEncoder passwords;
    @Autowired org.springframework.context.ApplicationContext application;
    @Autowired LocalTestAccountProvisioner provisioning;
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
        registry.add("mobile.auth.crm-base-url", () -> "");
        registry.add("mobile.auth.crm-service-token", () -> "");
    }

    private static String testSigningKey() {
        byte[] bytes = new byte[32];
        new java.security.SecureRandom().nextBytes(bytes);
        return java.util.Base64.getEncoder().encodeToString(bytes);
    }

    @BeforeEach
    void setup() {
        sql.update("delete from bildirimler");
        sql.update("delete from gorevler");
        sql.update("delete from mobil_oturumlar");
        sql.update("delete from mobil_cihazlar");
        sql.update("delete from kullanici_rolleri");
        sql.update("delete from kullanicilar");
        sql.update("delete from organizasyonlar");
        mvc = MockMvcBuilders.webAppContextSetup(context).addFilters(security).build();
    }

    @ParameterizedTest
    @EnumSource(MobileRole.class)
    void loginAndMeUseVerifiedProfile(MobileRole role) throws Exception {
        Identity identity = allow(role);
        JsonNode session = login(identity, "device-1");
        assertEquals(role.name(), session.path("user").path("role").asString());
        assertEquals(900, session.path("expiresIn").asInt());
        mvc.perform(get("/api/auth/me").param("userId", "999").param("organizationId", "990")
                        .header("Authorization", bearer(session)))
                .andExpect(status().isOk()).andExpect(jsonPath("$.crmUserId").doesNotExist())
                .andExpect(jsonPath("$.role").value(role.name()));
        String hash = sql.queryForObject("select refresh_token_hash from mobil_oturumlar", String.class);
        assertEquals(tokens.hashRefresh(refreshToken(session)), hash);
        assertNotEquals(refreshToken(session), hash);
        String storedPassword = sql.queryForObject("select parola_hash from kullanicilar where id = ?",
                String.class, identity.userId());
        assertNotEquals("input-only", storedPassword);
        assertTrue(passwords.matches("input-only", storedPassword));
        assertTrue(application.getBeansOfType(com.elevora.mobile.service.CrmAuthenticationClient.class).isEmpty());
        assertTrue(properties.crmBaseUrl().isBlank());
        assertTrue(properties.crmServiceToken().isBlank());
        assertFalse(session.toString().contains("password"));
    }

    @ParameterizedTest
    @CsvSource({"false,true,true,FIELD_PERSONNEL", "true,false,true,FIELD_PERSONNEL",
                "true,true,false,FIELD_PERSONNEL", "true,true,true,SUPER_ADMIN"})
    void localDenialsDoNotCreateSessions(boolean active, boolean organizationActive, boolean mobileAllowed, String role)
            throws Exception {
        Identity identity = createUser(active, organizationActive, mobileAllowed, role);
        mvc.perform(loginRequest(identity.email(), "device-1", Map.of())).andExpect(status().isForbidden());
        assertEquals(0, sessionCount());
    }

    @Test
    void wrongPasswordAndUnknownEmailAreUnauthorized() throws Exception {
        Identity user = allow(MobileRole.FIELD_PERSONNEL);
        mvc.perform(loginRequest(user.email(), "device-1", Map.of("password", "wrong-fixture-password")))
                .andExpect(status().isUnauthorized());
        mvc.perform(loginRequest(uniqueEmail(), "device-1", Map.of())).andExpect(status().isUnauthorized());
        assertEquals(0, sessionCount());
    }

    @Test
    void provisioningReusesLocalAccountsWithoutRewritingCredentials() throws Exception {
        provisioning.provision("original-admin".toCharArray(), "original-field".toCharArray());
        provisioning.provision("changed-admin".toCharArray(), "changed-field".toCharArray());
        assertEquals(1, sql.queryForObject("select count(*) from organizasyonlar", Integer.class));
        assertEquals(2, sql.queryForObject("select count(*) from kullanicilar", Integer.class));
        assertEquals(2, sql.queryForObject("select count(*) from kullanici_rolleri", Integer.class));
        mvc.perform(loginRequest("jwt-test@crm.example.invalid", "device-1", Map.of("password", "original-admin")))
                .andExpect(status().isOk()).andExpect(jsonPath("$.user.role").value("COMPANY_ADMIN"));
        mvc.perform(loginRequest("aycrmjwttestorganization@gmail.com", "device-1", Map.of("password", "original-field")))
                .andExpect(status().isOk()).andExpect(jsonPath("$.user.role").value("FIELD_PERSONNEL"));
    }

    @Test
    void missingTamperedExpiredAndCrossTenantAccessAreRejected() throws Exception {
        JsonNode session = login(allow(MobileRole.COMPANY_ADMIN), "device-1");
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
        Identity staff = allow(MobileRole.FIELD_PERSONNEL);
        JsonNode session = json.readTree(mvc.perform(loginRequest(staff.email(), "device-1",
                        Map.of("role", "COMPANY_ADMIN", "organizationId", 99)))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsByteArray());
        long tenant = session.path("user").path("organizationId").asLong();
        mvc.perform(get("/test/management/{tenant}", tenant).header("Authorization", bearer(session)))
                .andExpect(status().isForbidden());
        JsonNode admin = login(allow(MobileRole.COMPANY_ADMIN), "device-1");
        long adminTenant = admin.path("user").path("organizationId").asLong();
        mvc.perform(get("/test/field/{tenant}", adminTenant).header("Authorization", bearer(admin)))
                .andExpect(status().isOk());
        mvc.perform(get("/test/management/{tenant}", tenant).header("Authorization", bearer(admin)))
                .andExpect(status().isForbidden());
    }

    @Test
    void refreshRotatesAndLogoutRevokesOnlyItsSession() throws Exception {
        Identity identity = allow(MobileRole.FIELD_PERSONNEL);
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
        Identity identity = allow(MobileRole.COMPANY_ADMIN);
        JsonNode session = login(identity, "device-1");
        CountDownLatch start = new CountDownLatch(1);
        var pool = Executors.newFixedThreadPool(2);
        try {
            Callable<Integer> request = () -> {
                assertTrue(start.await(10, TimeUnit.SECONDS));
                return mvc.perform(refresh(refreshToken(session))).andReturn().getResponse().getStatus();
            };
            var first = pool.submit(request);
            var second = pool.submit(request);
            start.countDown();
            assertEquals(java.util.Set.of(200, 401),
                    java.util.Set.of(first.get(10, TimeUnit.SECONDS), second.get(10, TimeUnit.SECONDS)));
        } finally {
            pool.shutdownNow();
        }
    }

    @Test
    void roleAndActiveChangesAreAppliedToCurrentSessions() throws Exception {
        Identity identity = allow(MobileRole.COMPANY_ADMIN);
        JsonNode session = login(identity, "device-1");
        sql.update("""
                update kullanici_rolleri set rol_id = (select id from roller where rol_kodu = 'FIELD_PERSONNEL')
                where kullanici_id = ?
                """, identity.userId());
        mvc.perform(get("/api/auth/me").header("Authorization", bearer(session))).andExpect(status().isUnauthorized());
        JsonNode reissued = json.readTree(mvc.perform(refresh(refreshToken(session))).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsByteArray());
        assertEquals("FIELD_PERSONNEL", reissued.path("user").path("role").asString());
        sql.update("update kullanicilar set aktif_mi = false where id = ?", identity.userId());
        mvc.perform(refresh(refreshToken(reissued))).andExpect(status().isForbidden());
        mvc.perform(get("/api/auth/me").header("Authorization", bearer(reissued))).andExpect(status().isForbidden());
    }

    @Test
    void invalidBodyReturns400AndRepeatedAttempts429() throws Exception {
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("BAD_REQUEST"));
        String email = uniqueEmail();
        for (int i = 0; i < 10; i++) {
            mvc.perform(loginRequest(email, "device-1", Map.of())).andExpect(status().isUnauthorized());
        }
        mvc.perform(loginRequest(email, "device-1", Map.of())).andExpect(status().isTooManyRequests());
    }


    @Test
    void dashboardRequiresFieldRoleAndUsesAnEmptySummary() throws Exception {
        mvc.perform(get("/api/dashboard/summary")).andExpect(status().isUnauthorized());
        var admin = login(allow(MobileRole.COMPANY_ADMIN), "dashboard-admin");
        mvc.perform(get("/api/dashboard/summary").header("Authorization", bearer(admin)))
                .andExpect(status().isForbidden());
        var field = login(allow(MobileRole.FIELD_PERSONNEL), "dashboard-field");
        mvc.perform(get("/api/dashboard/summary").header("Authorization", bearer(field)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.total").value(0))
                .andExpect(jsonPath("$.urgent").isEmpty())
                .andExpect(jsonPath("$.today").isEmpty())
                .andExpect(jsonPath("$.maintenance").isEmpty())
                .andExpect(jsonPath("$.unread").value(0));
    }

    @Test
    void dashboardScopesAndOrdersRealPostgresRowsWithoutCrm() throws Exception {
        var field = allow(MobileRole.FIELD_PERSONNEL);
        var outsider = allow(MobileRole.FIELD_PERSONNEL);
        var session = login(field, "dashboard");
        long organization = organizationOf(field);
        long otherOrganization = organizationOf(outsider);
        long colleague = sql.queryForObject("""
                insert into kullanicilar (organizasyon_id, ad, soyad, eposta)
                values (?, 'Test', 'Colleague', ?) returning id
                """, Long.class, organization, uniqueEmail());
        var localNow = clock.instant().atZone(java.time.ZoneId.of("Europe/Istanbul"));
        var morning = localNow.toLocalDate().atStartOfDay(localNow.getZone()).plusHours(8).toOffsetDateTime();
        var tomorrow = morning.plusDays(1);
        task(organization, field.userId(), 1, "atandi", "yuksek", "ariza", morning);
        task(organization, field.userId(), 2, "devam_ediyor", "orta", "kontrol", morning);
        task(organization, field.userId(), 3, "tamamlandi", "kritik", "ariza", morning.plusHours(1));
        task(organization, field.userId(), 4, "onay_bekliyor", "orta", "kontrol", morning.plusHours(2));
        task(organization, field.userId(), 5, "iptal_edildi", "kritik", "bakim", tomorrow);
        task(organization, field.userId(), 6, "acik", "kritik", "bakim", tomorrow);
        task(organization, colleague, 7, "acik", "kritik", "bakim", morning);
        task(otherOrganization, outsider.userId(), 8, "acik", "kritik", "bakim", morning);
        task(organization, field.userId(), 9, "acik", "orta", "ariza", tomorrow);
        notification(organization, field.userId(), false);
        notification(organization, field.userId(), true);
        notification(organization, colleague, false);
        notification(otherOrganization, outsider.userId(), false);

        mvc.perform(get("/api/dashboard/summary").param("userId", String.valueOf(outsider.userId()))
                    .param("organizationId", String.valueOf(otherOrganization)).header("Authorization", bearer(session)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.total").value(4))
                .andExpect(jsonPath("$.pending").value(2))
                .andExpect(jsonPath("$.inProgress").value(1))
                .andExpect(jsonPath("$.completed").value(1))
                .andExpect(jsonPath("$.unread").value(1))
                .andExpect(jsonPath("$.urgentCount").value(2))
                .andExpect(jsonPath("$.urgent[0].number").value("TEST-6"))
                .andExpect(jsonPath("$.urgent[1].number").value("TEST-1"))
                .andExpect(jsonPath("$.today[0].number").value("TEST-1"))
                .andExpect(jsonPath("$.today[1].number").value("TEST-2"))
                .andExpect(jsonPath("$.today[2].number").value("TEST-3"))
                .andExpect(jsonPath("$.today[3]").doesNotExist())
                .andExpect(jsonPath("$.today[0].scheduled").value(morning.toLocalDate() + "T08:00:00"))
                .andExpect(jsonPath("$.maintenance[0].number").value("TEST-6"))
                .andExpect(jsonPath("$.maintenance[1]").doesNotExist());
    }

    private long organizationOf(Identity identity) {
        return sql.queryForObject("select organizasyon_id from kullanicilar where id = ?", Long.class, identity.userId());
    }

    private void task(long organization, long user, int number, String status, String priority,
                      String type, java.time.OffsetDateTime scheduled) {
        sql.update("""
                insert into gorevler (organizasyon_id, atanan_kullanici_id, crm_gorev_id, gorev_no, baslik,
                    crm_durumu, oncelik, gorev_turu, planlanan_baslangic, crm_version, son_senkronizasyon_tarihi)
                values (?, ?, ?, ?, 'Test Fixture', ?, ?, ?, ?, 0, now())
                """, organization, user, number, "TEST-" + number, status, priority, type, scheduled);
    }

    private void notification(long organization, long user, boolean read) {
        sql.update("""
                insert into bildirimler (organizasyon_id, kullanici_id, bildirim_turu, baslik, mesaj,
                    olay_kimligi, okundu_mu, okunma_tarihi)
                values (?, ?, 'GOREV_ATAMA', 'Test Fixture', 'Test Fixture', ?, ?, case when ? then now() end)
                """, organization, user, java.util.UUID.randomUUID(), read, read);
    }

    private Identity allow(MobileRole role) {
        return createUser(true, true, true, role.name());
    }

    private Identity createUser(boolean active, boolean organizationActive, boolean mobileAllowed, String role) {
        long organization = sql.queryForObject("""
                insert into organizasyonlar (firma_adi, aktif_mi, zaman_dilimi)
                values ('Company', ?, 'Europe/Istanbul') returning id
                """, Long.class, organizationActive);
        String email = uniqueEmail();
        long user = sql.queryForObject("""
                insert into kullanicilar (organizasyon_id, ad, soyad, eposta, parola_hash, aktif_mi, mobil_erisim_aktif_mi)
                values (?, 'Test', 'User', ?, ?, ?, ?) returning id
                """, Long.class, organization, email, passwords.encode("input-only"), active, mobileAllowed);
        sql.update("""
                insert into kullanici_rolleri (organizasyon_id, kullanici_id, rol_id)
                select ?, ?, id from roller where rol_kodu = ?
                """, organization, user, role);
        return new Identity(user, email);
    }

    private record Identity(long userId, String email) {}

    private JsonNode login(Identity identity, String device) throws Exception {
        return json.readTree(mvc.perform(loginRequest(identity.email(), device, Map.of())).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsByteArray());
    }

    private RequestBuilder loginRequest(String email, String device, Map<String, Object> extra) {
        var body = new HashMap<String, Object>(Map.of("email", email, "password", "input-only", "deviceId", device,
                "platform", "ANDROID"));
        body.putAll(extra);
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
        @Bean LocalTestAccountProvisioner provisioning(org.springframework.jdbc.core.simple.JdbcClient sql,
                                                       org.springframework.security.crypto.password.PasswordEncoder encoder) {
            return new LocalTestAccountProvisioner(new LocalTestAccountRepository(sql), encoder);
        }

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
