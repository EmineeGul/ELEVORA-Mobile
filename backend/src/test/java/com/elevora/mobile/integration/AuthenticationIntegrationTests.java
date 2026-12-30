package com.elevora.mobile.integration;
import static org.hamcrest.Matchers.matchesPattern;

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
    @org.springframework.test.context.bean.override.mockito.MockitoSpyBean
    com.elevora.mobile.service.impl.LocalMobileIdentityProvider identities;

    @Test
    void repeatedLogoutOnlyClosesTheSignedSession() throws Exception {
        var user = allow(MobileRole.FIELD_PERSONNEL);
        var first = login(user, "device-one");
        var second = login(user, "device-two");
        for (int attempt = 0; attempt < 2; attempt++) {
            mvc.perform(post("/api/auth/logout").header("Authorization", bearer(first)))
                    .andExpect(status().isNoContent());
        }
        authorize(first.path("accessToken").asString(), 401);
        mvc.perform(refresh(refreshToken(first))).andExpect(status().isUnauthorized());
        authorize(second.path("accessToken").asString(), 200);
        mvc.perform(post("/api/auth/logout")).andExpect(status().isUnauthorized());
    }

    @Test
    void reuseSurvivesOuterRollbackAndCannotReviveOnLogin() throws Exception {
        var user = allow(MobileRole.FIELD_PERSONNEL);
        var first = login(user, "device-one");
        var other = login(user, "device-two");
        var auth = application.getBean(com.elevora.mobile.service.AuthService.class);
        var rotated = auth.refresh(refreshToken(first));
        mvc.perform(refresh(tokens.newRefreshToken())).andExpect(status().isUnauthorized());
        authorize(rotated.accessToken(), 200);
        var tx = new org.springframework.transaction.support.TransactionTemplate(
                application.getBean(org.springframework.transaction.PlatformTransactionManager.class));
        tx.executeWithoutResult(status -> {
            assertThrows(com.elevora.mobile.exception.AuthFailure.class, () -> auth.refresh(refreshToken(first)));
            status.setRollbackOnly();
        });
        assertEquals(1, sql.queryForObject("select count(*) from mobil_oturumlar where iptal_nedeni='REFRESH_TOKEN_REUSE'", Integer.class));
        authorize(rotated.accessToken(), 401);
        mvc.perform(refresh(rotated.refreshToken())).andExpect(status().isUnauthorized());
        var fresh = login(user, "device-one");
        authorize(rotated.accessToken(), 401);
        authorize(fresh.path("accessToken").asString(), 200);
        authorize(other.path("accessToken").asString(), 200);
    }

    @ParameterizedTest
    @ValueSource(strings = {"organization", "password", "personnel", "company", "temporary"})
    void crmAccessSnapshot(String scenario) throws Exception {
        var user = allow(MobileRole.FIELD_PERSONNEL);
        var session = login(user, "device-one");
        var access = session.path("accessToken").asString();
        sql.update("update mobil_oturumlar set crm_oturum_surumu=1, crm_parola_oturum_surumu=1 where kullanici_id=?", user.userId());
        var changed = new java.util.concurrent.atomic.AtomicBoolean(true);
        org.mockito.Mockito.doAnswer(call -> {
            var current = (com.elevora.mobile.service.MobileIdentityProvider.Identity) call.callRealMethod();
            if (changed.get() && scenario.equals("temporary")) throw com.elevora.mobile.exception.AuthFailure.unavailable();
            return new com.elevora.mobile.service.MobileIdentityProvider.Identity(
                    current.user(), current.organization(), current.role(),
                    changed.get() && scenario.equals("organization") ? 2L : 1L,
                    changed.get() && scenario.equals("password") ? 2L : 1L);
        }).when(identities).currentAccess(org.mockito.ArgumentMatchers.anyLong(), org.mockito.ArgumentMatchers.anyLong());
        if (scenario.equals("personnel")) sql.update("update kullanicilar set mobil_erisim_aktif_mi=false where id=?", user.userId());
        if (scenario.equals("company")) sql.update("update organizasyonlar set aktif_mi=false where id=(select organizasyon_id from kullanicilar where id=?)", user.userId());
        if (scenario.equals("temporary")) {
            authorize(access, 503);
            mvc.perform(refresh(refreshToken(session))).andExpect(status().isServiceUnavailable());
            changed.set(false);
            authorize(access, 200);
            mvc.perform(refresh(refreshToken(session))).andExpect(status().isOk());
            return;
        }
        if (scenario.equals("password")) {
            mvc.perform(refresh(refreshToken(session))).andExpect(status().isUnauthorized());
        } else {
            authorize(access, scenario.equals("organization") ? 401 : 403);
        }
        assertEquals(1, sql.queryForObject("select count(*) from mobil_oturumlar where iptal_nedeni='CRM_ACCESS_CHANGED'", Integer.class));
        changed.set(false);
        authorize(access, 401);
    }

    private MockMvc mvc;
    private static final java.nio.file.Path fileRoot=java.nio.file.Path.of(System.getProperty("java.io.tmpdir"),
            "elevora-test-"+java.util.UUID.randomUUID());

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
        registry.add("mobile.auth.provider", () -> "local");
        registry.add("mobile.auth.access-ttl", () -> "PT15M");
        registry.add("mobile.auth.refresh-ttl", () -> "P7D");
        registry.add("spring.jpa.hibernate.ddl-auto", () -> "validate");
        registry.add("mobile.auth.crm-base-url", () -> "");
        registry.add("mobile.auth.crm-service-token", () -> "");
        registry.add("mobile.files.root", fileRoot::toString);
    }

    private static String testSigningKey() {
        byte[] bytes = new byte[32];
        new java.security.SecureRandom().nextBytes(bytes);
        return java.util.Base64.getEncoder().encodeToString(bytes);
    }

    @BeforeEach
    void setup() {
        sql.update("delete from bildirimler");
        for(String table : java.util.List.of("malzeme_gecmisi","parca_fotograflari","parca_serileri",
                "parca_degisimleri","malzeme_ihtiyaclari","kullanilan_malzemeler","gorev_malzeme_durumu","malzeme_katalogu"))
            sql.update("delete from "+table);
        sql.update("delete from gorev_islem_gecmisi");
        sql.update("delete from saha_fotograflari");
        sql.update("delete from saha_belgeleri");
        sql.update("delete from onay_islemleri");
        sql.update("delete from musteri_imzalari");
        sql.update("delete from servis_raporlari");
        sql.update("delete from bakim_formlari");
        sql.update("delete from ariza_mudahale_formlari");
        sql.update("delete from kontrol_listesi_cevaplari");
        sql.update("delete from kontrol_listesi_maddeleri");
        sql.update("delete from kontrol_listeleri");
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
                .andExpect(status().isForbidden());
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
        assertEquals(1, sql.update("update gorevler set bitis_tarihi=? where organizasyon_id=? and atanan_kullanici_id=? and gorev_no='TEST-3'",
                morning.plusHours(1), organization, field.userId()));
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
                .andExpect(jsonPath("$.maintenance[1].number").value("TEST-9"))
                .andExpect(jsonPath("$.maintenance[1].type").value("ariza"))
                .andExpect(jsonPath("$.maintenance[2]").doesNotExist());
    }

    @Test
    void taskListRejectsUnauthenticatedAndUnauthorizedSessions() throws Exception {
        mvc.perform(get("/api/tasks")).andExpect(status().isUnauthorized());
        var admin = login(allow(MobileRole.COMPANY_ADMIN), "tasks-admin");
        mvc.perform(get("/api/tasks").header("Authorization", bearer(admin))).andExpect(status().isForbidden());
        var person = allow(MobileRole.FIELD_PERSONNEL);
        var session = login(person, "tasks-field");
        sql.update("update kullanicilar set aktif_mi = false where id = ?", person.userId());
        mvc.perform(get("/api/tasks").header("Authorization", bearer(session))).andExpect(status().isForbidden());
        sql.update("update kullanicilar set aktif_mi = true where id = ?", person.userId());
        sql.update("update organizasyonlar set aktif_mi = false where id = ?", organizationOf(person));
        mvc.perform(get("/api/tasks").header("Authorization", bearer(session))).andExpect(status().isForbidden());
    }

    @Test
    void taskListSearchFiltersAndPagesOnlyAssignedRows() throws Exception {
        var person = allow(MobileRole.FIELD_PERSONNEL);
        var outsider = allow(MobileRole.FIELD_PERSONNEL);
        var session = login(person, "tasks");
        long organization = organizationOf(person);
        long colleague = sql.queryForObject("""
                insert into kullanicilar (organizasyon_id, ad, soyad, eposta)
                values (?, 'Test', 'Colleague', ?) returning id
                """, Long.class, organization, uniqueEmail());
        var today = clock.instant().atZone(java.time.ZoneId.of("Europe/Istanbul")).toLocalDate();
        var morning = today.atStartOfDay(java.time.ZoneId.of("Europe/Istanbul")).plusHours(8).toOffsetDateTime();
        task(organization, person.userId(), 1, "tamamlandi", "kritik", "ariza", morning);
        task(organization, person.userId(), 2, "atandi", "yuksek", "ariza", morning);
        task(organization, person.userId(), 3, "devam_ediyor", "kritik", "bakim", morning.plusDays(1));
        task(organization, person.userId(), 4, "onay_bekliyor", "orta", "kontrol", morning);
        task(organization, person.userId(), 5, "duzeltme_bekliyor", "orta", "bakim", morning);
        task(organization, person.userId(), 6, "iptal_edildi", "kritik", "bakim", morning);
        task(organization, colleague, 7, "acik", "kritik", "bakim", morning);
        task(organizationOf(outsider), outsider.userId(), 8, "acik", "kritik", "bakim", morning);
        sql.update("""
                update gorevler set baslik = 'İŞİK Çağrı', crm_musteri_id = 42, crm_asansor_id = 987,
                    aciklama = 'Bakım Arıza Güvenlik Değişim Ölçüm Şirket Çalışma İstanbul',
                    son_tarih = now() - interval '1 day'
                where organizasyon_id = ? and gorev_no = 'TEST-3'
                """, organization);
        sql.update("update gorevler set crm_musteri_id = 43 where gorev_no in ('TEST-7','TEST-8')");
        sql.update("update gorevler set aciklama = 'Bakım' where gorev_no in ('TEST-7','TEST-8')");
        var auth = bearer(session);
        mvc.perform(get("/api/tasks").header("Authorization", auth).param("size", "1")
                    .param("search", "   ").param("userId", String.valueOf(colleague)))
                .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(6))
                .andExpect(jsonPath("$.hasNext").value(true)).andExpect(jsonPath("$.totalPages").value(6))
                .andExpect(jsonPath("$.counts.pending").value(2)).andExpect(jsonPath("$.counts.approval").value(1))
                .andExpect(jsonPath("$.items[0].number").value("TEST-3"))
                .andExpect(jsonPath("$.items[0].overdue").value(true))
                .andExpect(jsonPath("$.items[0].progress").doesNotExist());
        mvc.perform(get("/api/tasks").header("Authorization", auth).param("size", "1").param("page", "1"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].number").value("TEST-2"));
        for (String search : new String[]{"test-3", "ışık çağrı", "987", "42", " bakım ", "bakim", "BAKIM",
                "ariza", "ARIZA", "guvenlik", "degisim", "olcum", "sirket", "calisma", "istanbul",
                "isik", "ISIK CAGRI", "güven", "degis", "O\u0308lc\u0327u\u0308m"}) {
            mvc.perform(get("/api/tasks").header("Authorization", auth).param("search", search))
                    .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(1))
                    .andExpect(jsonPath("$.items[0].number").value("TEST-3"));
        }
        for (String status : new String[]{"inProgress", "approval", "completed", "cancelled", "correction"}) {
            mvc.perform(get("/api/tasks").header("Authorization", auth).param("status", status))
                    .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(1))
                    .andExpect(jsonPath("$.counts.all").value(6));
        }
        mvc.perform(get("/api/tasks").header("Authorization", auth).param("status", "dashboardPending")
                    .param("range", "today").param("dashboardToday", "true"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(3));
        mvc.perform(get("/api/tasks").header("Authorization", auth).param("type", "bakim")
                    .param("priority", "kritik").param("customerId", "42")
                    .param("dateFrom", today.plusDays(1).toString()).param("dateTo", today.plusDays(1).toString()))
                .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(1));
        mvc.perform(get("/api/tasks").header("Authorization", auth).param("sort", "scheduled").param("size", "1"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].number").value("TEST-1"));
        mvc.perform(get("/api/tasks/customers").header("Authorization", auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$[0]").value(42))
                .andExpect(jsonPath("$[1]").doesNotExist());
        long list = sql.queryForObject("""
                insert into kontrol_listeleri (organizasyon_id, gorev_id, baslik, liste_turu, sablon_surumu)
                select organizasyon_id, id, 'Bakım listesi', 'bakim', 1 from gorevler
                where organizasyon_id = ? and gorev_no = 'TEST-3' returning id
                """, Long.class, organization);
        long item = sql.queryForObject("""
                insert into kontrol_listesi_maddeleri
                    (organizasyon_id, kontrol_listesi_id, baslik, cevap_turu, sira_no)
                values (?, ?, 'Kapı', 'BOOLEAN', 1) returning id
                """, Long.class, organization, list);
        sql.update("""
                insert into kontrol_listesi_maddeleri
                    (organizasyon_id, kontrol_listesi_id, baslik, cevap_turu, sira_no)
                values (?, ?, 'Motor', 'METIN', 2)
                """, organization, list);
        sql.update("""
                insert into kontrol_listesi_cevaplari
                    (organizasyon_id, kontrol_maddesi_id, kullanici_id, cevap, tamamlanma_tarihi)
                values (?, ?, ?, 'false'::jsonb, now())
                """, organization, item, person.userId());
        sql.update("""
                update gorevler set son_tarih = now() - interval '1 day'
                where organizasyon_id = ? and gorev_no = 'TEST-4'
                """, organization);
        mvc.perform(get("/api/tasks").header("Authorization", auth).param("status", "inProgress"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].progress.total").value(2))
                .andExpect(jsonPath("$.items[0].progress.answered").value(1));
        mvc.perform(get("/api/tasks/{id}", taskId(organization, 3)).header("Authorization", auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$.task.progress.total").value(2))
                .andExpect(jsonPath("$.task.progress.answered").value(1))
                .andExpect(jsonPath("$.checklist[0]").value("Kapı"));
        mvc.perform(get("/api/tasks").header("Authorization", auth).param("status", "approval"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].overdue").value(false));
        for (String[] invalid : new String[][]{{"size", "101"}, {"page", "-1"}, {"sort", "created"},
                {"status", "unknown"}, {"dateFrom", today.toString()}}) {
            mvc.perform(get("/api/tasks").header("Authorization", auth).param(invalid[0], invalid[1]))
                    .andExpect(status().isBadRequest());
        }
    }

    @Test
    void taskDetailAndHistoryUseTheCurrentAssignment() throws Exception {
        var person = allow(MobileRole.FIELD_PERSONNEL);
        var other = allow(MobileRole.FIELD_PERSONNEL);
        var administrator = login(allow(MobileRole.COMPANY_ADMIN), "detail-admin");
        var auth = bearer(login(person, "detail-field"));
        long organization = organizationOf(person);
        long colleague = sql.queryForObject("""
                insert into kullanicilar (organizasyon_id, ad, soyad, eposta)
                values (?, 'Test', 'Colleague', ?) returning id
                """, Long.class, organization, uniqueEmail());
        var scheduled = java.time.OffsetDateTime.parse("2026-12-13T08:00:00Z");
        task(organization, person.userId(), 1, "atandi", "kritik", "bakim", scheduled);
        task(organization, colleague, 2, "atandi", "orta", "ariza", scheduled);
        task(organizationOf(other), other.userId(), 3, "atandi", "orta", "bakim", scheduled);
        long id = taskId(organization, 1);
        sql.update("update gorevler set aciklama = repeat('a', 700), crm_musteri_id = 42 where id = ?", id);
        sql.update("""
            insert into saha_fotograflari (organizasyon_id, gorev_id, kullanici_id, fotograf_kategorisi,
                    dosya_adi, mime_type, dosya_boyutu, depolama_referansi, dosya_checksum)
            values (?, ?, ?, 'BAKIM', 'test.png', 'image/png', 1024, 'fixture-private', repeat('a', 64)),
                   (?, ?, ?, 'BAKIM', 'other.png', 'image/png', 1024, 'other-private', repeat('b', 64))
            """, organization, id, person.userId(), organization, id, colleague);
        task(organization, person.userId(), 4, "duzeltme_bekliyor", "orta", "kontrol", scheduled);
        long correction = taskId(organization, 4);
        sql.update("""
            insert into onay_islemleri (organizasyon_id, gorev_id, gonderen_kullanici_id, form_surumu,
                onay_durumu, degerlendirme_aciklamasi, degerlendirme_tarihi, gonderim_icerigi)
            values (?, ?, ?, 1, 'CRM_IADE', 'Kontrolü doğrulayın.', now(), '{}'::jsonb)
            """, organization, correction, person.userId());
        for (int event = 0; event < 21; event++) {
            sql.update("""
                insert into gorev_islem_gecmisi (organizasyon_id, gorev_id, kullanici_id, islem_turu,
                    aciklama, islem_tarihi) values (?, ?, ?, 'GOREV_GUNCELLENDI', ?, ?)
                """, organization, id, person.userId(), "İşlem " + event, scheduled.plusMinutes(event));
        }
        mvc.perform(get("/api/tasks/{id}", id)).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/tasks/{id}", id).header("Authorization", bearer(administrator)))
                .andExpect(status().isForbidden());
        for (long inaccessible : new long[]{taskId(organization, 2), taskId(organizationOf(other), 3), Long.MAX_VALUE}) {
            mvc.perform(get("/api/tasks/{id}", inaccessible).header("Authorization", auth))
                    .andExpect(status().isNotFound());
            mvc.perform(get("/api/tasks/{id}/history", inaccessible).header("Authorization", auth))
                    .andExpect(status().isNotFound());
        }
        mvc.perform(get("/api/tasks/{id}", id).header("Authorization", auth))
                .andDo(result -> assertNull(result.getResolvedException(),
                        () -> String.valueOf(result.getResolvedException())))
                .andExpect(status().isOk()).andExpect(jsonPath("$.task.id").value(id))
                .andExpect(jsonPath("$.task.description").value("a".repeat(700)))
                .andExpect(jsonPath("$.task.priority").value("kritik"))
                .andExpect(jsonPath("$.task.scheduled").value("2026-12-13T11:00:00"))
                .andExpect(jsonPath("$.task.customerId").value(42))
                .andExpect(jsonPath("$.task.elevatorId").doesNotExist())
                .andExpect(jsonPath("$.photos[0].name").value("test.png"))
                .andExpect(jsonPath("$.photos[1]").doesNotExist())
                .andExpect(jsonPath("$.photos[0].storageReference").doesNotExist())
                .andExpect(jsonPath("$.history.items[0].description").value("İşlem 20"))
                .andExpect(jsonPath("$.history.hasNext").value(true));
        mvc.perform(get("/api/tasks/{id}/history", id).param("page", "1").header("Authorization", auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].description").value("İşlem 0"))
                .andExpect(jsonPath("$.hasNext").value(false));
        mvc.perform(get("/api/tasks/{id}", correction).header("Authorization", auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$.action").value("CORRECT"))
                .andExpect(jsonPath("$.correction").value("Kontrolü doğrulayın."));
        assertEquals(21, sql.queryForObject("select count(*) from gorev_islem_gecmisi where gorev_id = ?",
                Integer.class, id));
    }

    private long taskId(long organization, int number) {
        return sql.queryForObject("select id from gorevler where organizasyon_id = ? and crm_gorev_id = ?",
                Long.class, organization, number);
    }

    @Test
    void taskStartSerializesRequestsAndUpdatesDashboardAndList() throws Exception {
        var person = allow(MobileRole.FIELD_PERSONNEL);
        long organization = organizationOf(person);
        var auth = bearer(login(person, "start-field"));
        var scheduled = clock.instant().atOffset(java.time.ZoneOffset.UTC);
        task(organization, person.userId(), 1, "atandi", "kritik", "bakim", scheduled);
        task(organization, person.userId(), 2, "atandi", "orta", "ariza", scheduled);
        long first = taskId(organization, 1);
        mvc.perform(get("/api/tasks/{id}", first).header("Authorization", auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$.action").value("START"));
        mvc.perform(post("/api/tasks/{id}/start", first).header("Authorization", auth)
                        .contentType(MediaType.APPLICATION_JSON).content("{\"status\":\"tamamlandi\"}"))
                .andExpect(status().isBadRequest());
        var executor = Executors.newFixedThreadPool(2);
        try {
            var barrier = new CyclicBarrier(2);
            Callable<Integer> request = () -> {
                barrier.await(10, TimeUnit.SECONDS);
                return mvc.perform(post("/api/tasks/{id}/start", first).header("Authorization", auth))
                        .andReturn().getResponse().getStatus();
            };
            var a = executor.submit(request);
            var b = executor.submit(request);
            var responses = java.util.List.of(a.get(15, TimeUnit.SECONDS), b.get(15, TimeUnit.SECONDS));
            assertTrue(responses.containsAll(java.util.List.of(200, 409)), responses.toString());
        } finally {
            executor.shutdownNow();
        }
        var started = sql.queryForObject("select baslama_tarihi from gorevler where id = ?",
                java.time.OffsetDateTime.class, first);
        assertNotNull(started);
        assertTrue(java.time.Duration.between(started.toInstant(), clock.instant()).abs().toSeconds() < 15);
        assertEquals("atandi", sql.queryForObject("select crm_durumu from gorevler where id = ?", String.class, first));
        mvc.perform(get("/api/tasks/{id}", first).header("Authorization", auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$.task.status").value("devam_ediyor"))
                .andExpect(jsonPath("$.planning.startedAt").isString())
                .andExpect(jsonPath("$.history.items[0].operation").value("GOREV_BASLATILDI"))
                .andExpect(jsonPath("$.history.items[1]").doesNotExist())
                .andExpect(jsonPath("$.action").value("CONTINUE"));
        mvc.perform(post("/api/tasks/{id}/start", first).header("Authorization", auth))
                .andExpect(status().isConflict());
        assertEquals(started, sql.queryForObject("select baslama_tarihi from gorevler where id = ?",
                java.time.OffsetDateTime.class, first));
        mvc.perform(get("/api/tasks").header("Authorization", auth).param("status", "pending"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.counts.inProgress").value(1))
                .andExpect(jsonPath("$.items[0].number").value("TEST-2"))
                .andExpect(jsonPath("$.items[1]").doesNotExist());
        mvc.perform(get("/api/dashboard/summary").header("Authorization", auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$.inProgress").value(1));
        mvc.perform(post("/api/tasks/{id}/start", taskId(organization, 2)).header("Authorization", auth))
                .andExpect(status().isOk());
    }

    @Test
    void taskStartRejectsForbiddenTransitionsAndRollsBackIfHistoryFails() throws Exception {
        var person = allow(MobileRole.FIELD_PERSONNEL);
        var outsider = allow(MobileRole.FIELD_PERSONNEL);
        long organization = organizationOf(person);
        var auth = bearer(login(person, "start-rollback"));
        long colleague = sql.queryForObject("""
                insert into kullanicilar (organizasyon_id, ad, soyad, eposta)
                values (?, 'Test', 'Colleague', ?) returning id
                """, Long.class, organization, uniqueEmail());
        task(organization, colleague, 10, "atandi", "orta", "bakim", null);
        task(organizationOf(outsider), outsider.userId(), 11, "atandi", "orta", "bakim", null);
        for (long inaccessible : new long[]{taskId(organization, 10), taskId(organizationOf(outsider), 11)}) {
            mvc.perform(post("/api/tasks/{id}/start", inaccessible).header("Authorization", auth))
                    .andExpect(status().isNotFound());
        }
        int number = 1;
        for (String status : new String[]{"acik", "iptal_edildi", "onay_bekliyor", "tamamlandi", "kapatildi"}) {
            task(organization, person.userId(), number, status, "orta", "kontrol", null);
            mvc.perform(post("/api/tasks/{id}/start", taskId(organization, number)).header("Authorization", auth))
                    .andExpect(status().isConflict());
            number++;
        }
        task(organization, person.userId(), number, "atandi", "orta", "bakim", null);
        long id = taskId(organization, number);
        sql.execute("alter table gorev_islem_gecmisi add constraint reject_fixture_start check (islem_turu <> 'GOREV_BASLATILDI')");
        try {
            mvc.perform(post("/api/tasks/{id}/start", id).header("Authorization", auth))
                    .andExpect(status().isInternalServerError());
            assertEquals("TASLAK", sql.queryForObject("select mobil_durumu from gorevler where id = ?", String.class, id));
            assertNull(sql.queryForObject("select baslama_tarihi from gorevler where id = ?",
                    java.time.OffsetDateTime.class, id));
        } finally {
            sql.execute("alter table gorev_islem_gecmisi drop constraint reject_fixture_start");
        }
    }

    @Test
    void maintenancePersistsDraftAndRetainsCriticalIssueHistory() throws Exception {
        var technician = allow(MobileRole.FIELD_PERSONNEL);
        var authorization = bearer(login(technician, "maintenance-device"));
        long org = organizationOf(technician);
        task(org, technician.userId(), 810, "atandi", "orta", "bakim", null);
        task(org, technician.userId(), 811, "atandi", "orta", "bakim", null);
        long id = taskId(org, 810);
        long otherTask = taskId(org, 811);
        long list = maintenanceList(org, id);
        long required = maintenanceItem(org, list, "Kapı kontrolü", true);
        long foreignItem = maintenanceItem(org, maintenanceList(org, otherTask), "Başka görev", false);
        String endpoint = "/api/tasks/" + id + "/maintenance";

        mvc.perform(post(endpoint).header("Authorization", authorization)).andExpect(status().isConflict());
        startMaintenance(id, authorization);
        startMaintenance(otherTask, authorization);
        var startedAt = sql.queryForObject("select baslama_tarihi from gorevler where id = ?",
                java.time.OffsetDateTime.class, id);
        var opens = runConcurrently(() -> mvc.perform(post(endpoint).header("Authorization", authorization))
                .andReturn().getResponse().getStatus());
        assertEquals(java.util.List.of(200, 200), opens.stream().sorted().toList());
        assertEquals(1, sql.queryForObject("select count(*) from bakim_formlari where gorev_id = ?", Integer.class, id));
        mvc.perform(get(endpoint).header("Authorization", authorization))
                .andExpect(status().isOk()).andExpect(jsonPath("$.startedAt").isString())
                .andExpect(jsonPath("$.categories[0].items[0].id").value(required))
                .andExpect(jsonPath("$.progress.percent").value(0));
        mvc.perform(get(endpoint + "/readiness").header("Authorization", authorization))
                .andExpect(status().isOk()).andExpect(jsonPath("$.errors").isNotEmpty());

        var forbidden = bearer(login(allow(MobileRole.FIELD_PERSONNEL), "different-device"));
        mvc.perform(post(endpoint).header("Authorization", forbidden)).andExpect(status().isNotFound());
        mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                .content(maintenanceDraft(0, foreignItem, "SUITABLE", ""))).andExpect(status().isBadRequest());
        mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                .content(maintenanceDraft(0, required, "INVALID", ""))).andExpect(status().isBadRequest());
        mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                .content(maintenanceDraft(0, required, "NOT_APPLICABLE", "")))
                .andExpect(status().isOk()).andExpect(jsonPath("$.progress.percent").value(0))
                .andExpect(jsonPath("$.task.task.progress.answered").value(0));

        String unresolved = maintenanceDraft(1, required, "NONCONFORMING",
                ",\"explanation\":\"Kapı sorunu\",\"severity\":\"CRITICAL\",\"intervention\":\"TEMPORARY\"");
        String unsafe = unresolved.replace("\"operations\":", "\"assessment\":\"UNSAFE\",\"operations\":");
        String suitable = unsafe.replace("UNSAFE", "SUITABLE");
        mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                .content(suitable)).andExpect(status().is(422));
        var saves = runConcurrently(() -> mvc.perform(put(endpoint + "/draft").header("Authorization", authorization)
                .contentType(MediaType.APPLICATION_JSON).content(unsafe)).andReturn().getResponse().getStatus());
        assertEquals(java.util.List.of(200, 409), saves.stream().sorted().toList());
        mvc.perform(get(endpoint + "/readiness").header("Authorization", authorization))
                .andExpect(status().isOk()).andExpect(jsonPath("$.errors").isEmpty());
        mvc.perform(get(endpoint).header("Authorization", authorization)).andExpect(status().isOk())
                .andExpect(jsonPath("$.issues[0].answer.explanation").value("Kapı sorunu"))
                .andExpect(jsonPath("$.draft.notes").value("Saha notu"))
                .andExpect(jsonPath("$.progress.nonconforming").value(1));
        mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                .content(maintenanceDraft(2, required, "SUITABLE", ""))).andExpect(status().is(422));

        String resolved = maintenanceDraft(2, required, "NONCONFORMING",
                ",\"explanation\":\"Kapı sorunu\",\"severity\":\"CRITICAL\",\"intervention\":\"RESOLVED\","
                        + "\"resolution\":\"Müdahale kaydı\",\"retested\":true")
                .replace("\"operations\":", "\"assessment\":\"SUITABLE\",\"operations\":");
        mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                .content(resolved)).andExpect(status().isOk());
        assertEquals(1, sql.queryForObject("""
                select count(*) from gorev_islem_gecmisi
                where gorev_id = ? and islem_turu = 'BAKIM_UYGUNSUZLUK_GECMISI'
                """, Integer.class, id));
        assertEquals(startedAt, sql.queryForObject("select baslama_tarihi from gorevler where id = ?",
                java.time.OffsetDateTime.class, id));
        assertEquals("CALISILIYOR", sql.queryForObject("select mobil_durumu from gorevler where id = ?", String.class, id));
        mvc.perform(post("/api/tasks/" + otherTask + "/maintenance").header("Authorization", authorization))
                .andExpect(status().isOk()).andExpect(jsonPath("$.draft.answers").isEmpty());
    }

    @Test
    void maintenanceWithoutListCanPrepareSummaryAfterAssessment() throws Exception {
        var technician = allow(MobileRole.FIELD_PERSONNEL);
        var authorization = bearer(login(technician, "empty-maintenance-device"));
        long org = organizationOf(technician);
        task(org, technician.userId(), 820, "atandi", "orta", "bakim", null);
        long id = taskId(org, 820);
        startMaintenance(id, authorization);
        String endpoint = "/api/tasks/" + id + "/maintenance";
        mvc.perform(post(endpoint).header("Authorization", authorization))
                .andExpect(status().isOk()).andExpect(jsonPath("$.categories").isEmpty());
        mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"version":0,"answers":[],"operations":[],"assessment":"SUITABLE","notes":"Taslak"}
                        """)).andExpect(status().isOk()).andExpect(jsonPath("$.draft.notes").value("Taslak"));
        mvc.perform(get(endpoint + "/readiness").header("Authorization", authorization))
                .andExpect(status().isOk()).andExpect(jsonPath("$.errors").isEmpty());
        sql.update("update gorevler set crm_durumu = 'onay_bekliyor' where id = ?", id);
        mvc.perform(get(endpoint).header("Authorization", authorization))
                .andExpect(status().isOk()).andExpect(jsonPath("$.editable").value(false));
        mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"version":1,"answers":[],"operations":[]}
                        """)).andExpect(status().isConflict());
    }

    @Test
    void maintenanceRollsBackFormIfAnswerWriteFails() throws Exception {
        var technician = allow(MobileRole.FIELD_PERSONNEL);
        var authorization = bearer(login(technician, "maintenance-rollback"));
        long org = organizationOf(technician);
        task(org, technician.userId(), 830, "atandi", "orta", "bakim", null);
        long id = taskId(org, 830);
        long item = maintenanceItem(org, maintenanceList(org, id), "Zorunlu madde", false);
        startMaintenance(id, authorization);
        String endpoint = "/api/tasks/" + id + "/maintenance";
        mvc.perform(post(endpoint).header("Authorization", authorization)).andExpect(status().isOk());
        mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                .content(maintenanceDraft(0, item, "NOT_APPLICABLE", ""))).andExpect(status().isBadRequest());
        sql.execute("alter table kontrol_listesi_cevaplari add constraint reject_maintenance_fixture check (false)");
        try {
            mvc.perform(put(endpoint + "/draft").header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
                    .content(maintenanceDraft(0, item, "SUITABLE", ""))).andExpect(status().isInternalServerError());
            mvc.perform(get(endpoint).header("Authorization", authorization)).andExpect(status().isOk())
                    .andExpect(jsonPath("$.draft.version").value(0)).andExpect(jsonPath("$.draft.answers").isEmpty());
        } finally {
            sql.execute("alter table kontrol_listesi_cevaplari drop constraint reject_maintenance_fixture");
        }
    }

    private java.util.List<Integer> runConcurrently(Callable<Integer> request) throws Exception {
        var executor = Executors.newFixedThreadPool(2);
        try {
            var ready = new CyclicBarrier(2);
            Callable<Integer> coordinated = () -> {
                ready.await(10, TimeUnit.SECONDS);
                return request.call();
            };
            var first = executor.submit(coordinated);
            var second = executor.submit(coordinated);
            return java.util.List.of(first.get(20, TimeUnit.SECONDS), second.get(20, TimeUnit.SECONDS));
        } finally {
            executor.shutdownNow();
        }
    }

    @ParameterizedTest
    @ValueSource(strings={"bakim","ariza","kontrol"})
    void taskFilesAreScopedAndRetrySafe(String type) throws Exception {
        var person = allow(MobileRole.FIELD_PERSONNEL);
        String auth = bearer(login(person,"file-device"));
        long org = organizationOf(person);
        task(org, person.userId(), 901, "atandi", "orta", type, null);
        long id = taskId(org,901);
        long item = maintenanceItem(org, maintenanceList(org,id), "Kontrol", true);
        String base = "/api/tasks/" + id;
        String path = base + "/attachments";
        startMaintenance(id,auth);
        mvc.perform(post(base + (type.equals("bakim") ? "/maintenance" : "/fault-service"))
                .header("Authorization",auth)).andExpect(status().isOk());
        mvc.perform(get(path)).andExpect(status().isUnauthorized());
        var bytes = new java.io.ByteArrayOutputStream();
        boolean pdf = type.equals("kontrol");
        if (pdf) {
            try (var doc = new org.apache.pdfbox.pdmodel.PDDocument()) {
                doc.addPage(new org.apache.pdfbox.pdmodel.PDPage());
                doc.save(bytes);
            }
        } else javax.imageio.ImageIO.write(new java.awt.image.BufferedImage(4,4,1),"png",bytes);
        String key = java.util.UUID.randomUUID().toString();
        String file = null;
        for (int i=0;i<2;i++) {
            var response = mvc.perform(multipart(path).file(new org.springframework.mock.web.MockMultipartFile(
                    "file",pdf?"a.pdf":"a.png",pdf?"application/pdf":"image/png",bytes.toByteArray()))
                    .param("requestId",key).param("category","DIGER").param("itemId",Long.toString(item))
                    .header("Authorization",auth)).andExpect(status().isOk()).andReturn().getResponse();
            file = path + "/" + json.readTree(response.getContentAsByteArray()).get("id").asString();
        }
        mvc.perform(get(path).header("Authorization",auth)).andExpect(jsonPath("$.files.length()").value(1));
        mvc.perform(get(file+"/content").header("Authorization",auth)).andExpect(content().bytes(bytes.toByteArray()));
        var foreign = bearer(login(allow(MobileRole.FIELD_PERSONNEL),"external-files"));
        for (var req : java.util.List.of(get(path),get(file+"/content"),delete(file),
                patch(file).contentType(MediaType.APPLICATION_JSON).content("{\"category\":\"DIGER\"}"))) {
            mvc.perform(req.header("Authorization",foreign)).andExpect(status().isNotFound());
        }
        mvc.perform(get(file+"/preview").header("Authorization",auth)).andExpect(content().contentType("image/png"));
        mvc.perform(patch(file).header("Authorization",auth).contentType(MediaType.APPLICATION_JSON)
                .content("{\"category\":\"DIGER\",\"description\":\"test\",\"itemId\":"+item+"}"))
                .andExpect(status().isNoContent());
        if (!pdf) {
            sql.update("update kontrol_listesi_maddeleri set kanit_zorunlu=true where id=?",item);
            mvc.perform(delete(file).header("Authorization",auth)).andExpect(status().isConflict());
            sql.update("update kontrol_listesi_maddeleri set kanit_zorunlu=false where id=?",item);
        }
        mvc.perform(delete(file).header("Authorization",auth)).andExpect(status().isNoContent());
        mvc.perform(get(base+"/report").header("Authorization",auth))
                .andExpect(jsonPath("$.content.attachments").isEmpty());
        mvc.perform(get(file+"/content").header("Authorization",auth)).andExpect(status().isNotFound());
        var cleanup = application.getBean(com.elevora.mobile.service.impl.AttachmentCleanup.class);
        cleanup.purge();
        String table = pdf ? "saha_belgeleri" : "saha_fotograflari";
        assertEquals(0,sql.queryForObject("select count(*) from "+table+" where temizleme is not null",Integer.class));
        sql.update("update "+table+" set silinme=now()-interval '31 days' where gorev_id=?",id);
        cleanup.purge();
        assertEquals(1,sql.queryForObject("select count(*) from "+table+" where temizleme is not null",Integer.class));
    }

    private ResultActions material(String path,String auth,String body) throws Exception {
        return mvc.perform(put(path).header("Authorization",auth).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    @Test void concurrentSerialInstallAndRetry() throws Exception {
        var person=allow(MobileRole.FIELD_PERSONNEL);
        var auth=bearer(login(person,"material-device"));
        long org=organizationOf(person);
        long cat=sql.queryForObject("""
            insert into malzeme_katalogu(organizasyon_id,kod,ad,kategori,birim,bolunebilir,seri_takibi)
            values(?,'TEST','Röle','Elektrik','Adet',false,true) returning id
            """,Long.class,org);
        String[] paths=new String[2];
        for(int i=0;i<2;i++){
            long task=nativeTask(org,person.userId(),"bakim","MAT-"+i);
            sql.update("update gorevler set crm_asansor_id=? where id=?",i+1,task);
            startMaintenance(task,auth);
            paths[i]="/api/tasks/"+task+"/materials";
            mvc.perform(post("/api/tasks/"+task+"/maintenance").header("Authorization",auth)).andExpect(status().isOk());
            mvc.perform(get(paths[i]).header("Authorization",auth)).andExpect(jsonPath("$.catalog[0].id").value(cat));
        }
        String command="""
            {"requestId":"%s","kind":"PART","version":0,"catalogId":%d,"quantity":1,"unit":"Adet",
             "condition":"Arızalı","oldName":"Röle","reason":"Arıza","disposition":"İade edilecek","serials":["A1"]}
            """.formatted(java.util.UUID.randomUUID(),cat);
        var next=new java.util.concurrent.atomic.AtomicInteger();
        var results=runConcurrently(()->material(paths[next.getAndIncrement()],auth,command).andReturn().getResponse().getStatus());
        assertEquals(java.util.List.of(200,409),results.stream().sorted().toList());
        assertEquals(1,sql.queryForObject("select count(*) from kullanilan_malzemeler",Integer.class));
        long task=sql.queryForObject("select gorev_id from parca_serileri",Long.class);
        long id=sql.queryForObject("select kullanim_id from parca_serileri",Long.class);
        String path="/api/tasks/"+task+"/materials";
        material(path,auth,command).andExpect(status().isOk()).andExpect(jsonPath("$.version").value(1))
                .andExpect(jsonPath("$.rows.length()").value(1));
        var outsider=bearer(login(allow(MobileRole.FIELD_PERSONNEL),"material-outsider"));
        mvc.perform(get(path).header("Authorization",outsider)).andExpect(status().isNotFound());
        material(path,outsider,command).andExpect(status().isNotFound());
        String no="""
            {"requestId":"%s","version":1,"kind":"STATUS","used":false}
            """.formatted(java.util.UUID.randomUUID());
        material(path,auth,no).andExpect(status().isConflict());
        String remove="""
            {"requestId":"%s","kind":"PART","version":1,"id":%d,"catalogId":%d,"remove":true}
            """.formatted(java.util.UUID.randomUUID(),id,cat);
        material(path,auth,remove).andExpect(status().isOk()).andExpect(jsonPath("$.rows.length()").value(0));
        material(paths[0].equals(path)?paths[1]:paths[0],auth,command).andExpect(status().isOk());
        assertEquals(2,sql.queryForObject("select count(*) from parca_serileri",Integer.class));
        assertEquals(1,sql.queryForObject("select count(*) from parca_serileri where sokulme is null",Integer.class));
        assertEquals(3,sql.queryForObject("select count(*) from malzeme_gecmisi",Integer.class));
    }

    @Test void materialStatusNeedsAndDecimals() throws Exception {
        var person=allow(MobileRole.FIELD_PERSONNEL);
        long org=organizationOf(person);
        String auth=bearer(login(person,"usage-device"));
        long task=nativeTask(org,person.userId(),"ariza","MAT-FAULT");
        startMaintenance(task,auth);
        String base="/api/tasks/"+task;
        mvc.perform(post(base+"/fault-service").header("Authorization",auth)).andExpect(status().isOk());
        String path=base+"/materials";
        long cat=sql.queryForObject("""
            insert into malzeme_katalogu(organizasyon_id,kod,ad,kategori,birim,bolunebilir,seri_takibi)
            values(?,'C','Kablo','Elektrik','Metre',true,false) returning id
            """,Long.class,org);
        String usage="""
            {"requestId":"%s","version":0,"catalogId":%d,"quantity":"1.125","unit":"Metre","kind":"USE"}
            """.formatted(java.util.UUID.randomUUID(),cat);
        material(path,auth,usage.replace("Metre","Adet")).andExpect(status().isBadRequest());
        material(path,auth,usage.replace("1.125","0")).andExpect(status().isBadRequest());
        var same=runConcurrently(()->material(path,auth,usage).andReturn().getResponse().getStatus());
        assertEquals(java.util.List.of(200,200),same);
        long id=sql.queryForObject("select id from kullanilan_malzemeler",Long.class);
        String need="""
            {"requestId":"%s","version":1,"catalogId":%d,"quantity":2,"unit":"Metre","kind":"NEED",
             "reason":"Kablo gerekli","priority":"Normal"}
            """.formatted(java.util.UUID.randomUUID(),cat);
        material(path,auth,need).andExpect(status().isOk()).andExpect(jsonPath("$.rows.length()").value(2));
        mvc.perform(get(base+"/report").header("Authorization",auth))
                .andExpect(jsonPath("$.content.quantitiesByUnit.Metre").value(1.125))
                .andExpect(jsonPath("$.content.materials.length()").value(2));
        assertEquals(1,sql.queryForObject("select count(*) from kullanilan_malzemeler",Integer.class));
        String remove="""
            {"requestId":"%s","version":2,"catalogId":%d,"id":%d,"kind":"USE","remove":true}
            """.formatted(java.util.UUID.randomUUID(),cat,id);
        material(path,auth,remove).andExpect(status().isOk());
        String no="""
            {"requestId":"%s","version":3,"kind":"STATUS","used":false}
            """.formatted(java.util.UUID.randomUUID());
        material(path,auth,no).andExpect(status().isOk()).andExpect(jsonPath("$.used").value(false));
        mvc.perform(get(base+"/report").header("Authorization",auth))
                .andExpect(jsonPath("$.content.quantitiesByUnit").isEmpty());
        material(path,auth,usage.replaceFirst("[a-f0-9-]{36}",java.util.UUID.randomUUID().toString())
                .replace("\"version\":0","\"version\":4")).andExpect(status().isConflict());
    }

    @Test void replacementPhotosAndVersionStayScoped() throws Exception {
        var person=allow(MobileRole.FIELD_PERSONNEL);
        long org=organizationOf(person);
        var auth=bearer(login(person,"parts-device"));
        long task=nativeTask(org,person.userId(),"kontrol","PART-PHOTO");
        long other=nativeTask(org,person.userId(),"kontrol","OTHER-PHOTO");
        startMaintenance(task,auth);
        String path="/api/tasks/"+task+"/materials";
        mvc.perform(post("/api/tasks/"+task+"/fault-service").header("Authorization",auth)).andExpect(status().isOk());
        long cat=sql.queryForObject("""
            insert into malzeme_katalogu(organizasyon_id,kod,ad,kategori,birim,bolunebilir,seri_takibi)
            values(?,'S','Sensör','Kapı','Adet',false,true) returning id
            """,Long.class,org);
        String addPhoto="""
            insert into saha_fotograflari(organizasyon_id,gorev_id,kullanici_id,fotograf_kategorisi,dosya_adi,
              mime_type,dosya_boyutu,depolama_referansi,dosya_checksum)
            values(?,?,?,'PARCA','test.png','image/png',40,'fixture',repeat('a',64)) returning dosya_id::text
            """;
        var own=sql.queryForObject(addPhoto,String.class,org,task,person.userId());
        var foreign=sql.queryForObject(addPhoto,String.class,org,other,person.userId());
        String part="""
            {"requestId":"%s","version":0,"kind":"PART","catalogId":%d,"unit":"Adet","quantity":2,
             "oldName":"Sensör","condition":"Diğer","other":"Hasar","disposition":"İade edilecek",
             "newPhoto":"%s","reason":"Test","serials":["A","B"]}
            """.formatted(java.util.UUID.randomUUID(),cat,own);
        material(path,auth,part.replace(own,foreign)).andExpect(status().isBadRequest());
        material(path,auth,part.replace("Hasar"," ")).andExpect(status().isBadRequest());
        material(path,auth,part.replace("Test"," ")).andExpect(status().isBadRequest());
        material(path,auth,part.replace("\"B\"","\"a\"")).andExpect(status().isConflict());
        material(path,auth,part.replace(",\"B\"","")).andExpect(status().isBadRequest());
        material(path,auth,part).andExpect(status().isOk()).andExpect(jsonPath("$.rows[0].part.newPhoto").value(own));
        mvc.perform(get("/api/tasks/"+task+"/report").header("Authorization",auth))
                .andExpect(jsonPath("$.content.materials.length()").value(1))
                .andExpect(jsonPath("$.content.materials[0].code").value("S"))
                .andExpect(jsonPath("$.content.quantitiesByUnit.Adet").value(2.0))
                .andExpect(jsonPath("$.content.attachments.length()").value(1))
                .andExpect(jsonPath("$.content.attachments[0].key").doesNotExist());
        long id=sql.queryForObject("select id from kullanilan_malzemeler",Long.class);
        String edit=part.replaceFirst("[a-f0-9-]{36}",java.util.UUID.randomUUID().toString())
                .replace("\"version\":0","\"version\":1,\"id\":"+id).replace("Test","Yeni");
        material(path,auth,edit).andExpect(status().isOk()).andExpect(jsonPath("$.rows[0].part.reason").value("Yeni"));
        material(path,auth,edit.replaceFirst("[a-f0-9-]{36}",java.util.UUID.randomUUID().toString()))
                .andExpect(status().isConflict());
        assertEquals(2,sql.queryForObject("select count(*) from parca_serileri",Integer.class));
        assertEquals(1,sql.queryForObject("select count(*) from parca_fotograflari",Integer.class));
        String remove="""
            {"requestId":"%s","kind":"PART","version":2,"id":%d,"catalogId":%d,"remove":true}
            """.formatted(java.util.UUID.randomUUID(),id,cat);
        material(path,auth,remove).andExpect(status().isOk());
        assertEquals(2,sql.queryForObject("select count(*) from saha_fotograflari where silinme is null",Integer.class));
    }

    @Test void concurrentUploadsRespectTaskLimit() throws Exception {
        var person=allow(MobileRole.FIELD_PERSONNEL);
        var auth=bearer(login(person,"quota-device"));
        long org=organizationOf(person);
        long task=nativeTask(org,person.userId(),"bakim","FILE-LIMIT");
        startMaintenance(task,auth);
        String base="/api/tasks/"+task;
        mvc.perform(post(base+"/maintenance").header("Authorization",auth)).andExpect(status().isOk());
        sql.update("""
            insert into saha_fotograflari(organizasyon_id,gorev_id,kullanici_id,fotograf_kategorisi,dosya_adi,
              mime_type,dosya_boyutu,depolama_referansi,dosya_checksum)
            select ?,?,?,'DIGER','a.png','image/png',40,'fixture-'||n,repeat('a',64) from generate_series(1,49) n
            """,org,task,person.userId());
        var bytes=new java.io.ByteArrayOutputStream();
        javax.imageio.ImageIO.write(new java.awt.image.BufferedImage(2,2,1),"png",bytes);
        var results=runConcurrently(()->mvc.perform(multipart(base+"/attachments").file(
                new org.springframework.mock.web.MockMultipartFile("file","a.png","image/png",bytes.toByteArray()))
                .param("requestId",java.util.UUID.randomUUID().toString()).param("category","DIGER")
                .header("Authorization",auth)).andReturn().getResponse().getStatus());
        assertEquals(java.util.List.of(200,413),results.stream().sorted().toList());
        assertEquals(50,sql.queryForObject("select count(*) from saha_fotograflari",Integer.class));
    }

    @Test void fileLinksAndClosedFormsAreCheckedAtWriteTime() throws Exception {
        var person=allow(MobileRole.FIELD_PERSONNEL);
        var auth=bearer(login(person,"file-checks"));
        long org=organizationOf(person);
        long first=nativeTask(org,person.userId(),"bakim","CHECK-1");
        long second=nativeTask(org,person.userId(),"bakim","CHECK-2");
        long item=maintenanceItem(org,maintenanceList(org,second),"Başka görev",false);
        for(long task:new long[]{first,second}){
            startMaintenance(task,auth);
            mvc.perform(post("/api/tasks/"+task+"/maintenance").header("Authorization",auth)).andExpect(status().isOk());
        }
        var out=new java.io.ByteArrayOutputStream();
        javax.imageio.ImageIO.write(new java.awt.image.BufferedImage(2,2,1),"png",out);
        String base="/api/tasks/"+first;
        String path=base+"/attachments";
        var image=new org.springframework.mock.web.MockMultipartFile("file","a.png","image/png",out.toByteArray());
        String key=java.util.UUID.randomUUID().toString();
        for(String wrong:new String[]{"PARCA","INVALID"})
            mvc.perform(multipart(path).file(image).param("requestId",key).param("category",wrong)
                    .header("Authorization",auth)).andExpect(status().isBadRequest());
        mvc.perform(multipart(path).file(image).param("requestId",key).param("category","BAKIM")
                .param("itemId",Long.toString(item)).header("Authorization",auth)).andExpect(status().isBadRequest());
        var manager=application.getBean(org.springframework.transaction.PlatformTransactionManager.class);
        var rolledBack=new org.springframework.transaction.support.TransactionTemplate(manager).execute(tx->{
            try {
                var upload=mvc.perform(multipart(path).file(image).param("requestId",key).param("category","BAKIM")
                        .header("Authorization",auth)).andExpect(status().isOk()).andReturn().getResponse();
                tx.setRollbackOnly();
                return java.util.UUID.fromString(json.readTree(upload.getContentAsByteArray()).get("id").asString());
            } catch(Exception failure){throw new IllegalStateException(failure);}
        });
        var store=application.getBean(com.elevora.mobile.service.AttachmentStorage.class);
        assertThrows(org.springframework.web.server.ResponseStatusException.class,
                ()->store.read(rolledBack,com.elevora.mobile.validation.FileContent.hash(out.toByteArray())));
        assertEquals(0,sql.queryForObject("select count(*) from saha_fotograflari",Integer.class));
        var response=mvc.perform(multipart(path).file(image).param("requestId",key).param("category","BAKIM")
                .param("description", "Işık ölçümü – Çığ Şİ")
                .header("Authorization",auth)).andExpect(status().isOk()).andReturn().getResponse();
        mvc.perform(get(path).header("Authorization",auth))
                .andExpect(jsonPath("$.files[0].description").value("Işık ölçümü – Çığ Şİ"));
        String id=json.readTree(response.getContentAsByteArray()).get("id").asString();
        mvc.perform(get("/api/tasks/"+second+"/attachments/"+id+"/content").header("Authorization",auth))
                .andExpect(status().isNotFound());
        sql.update("update gorevler set crm_durumu='onay_bekliyor' where id=?",first);
        mvc.perform(get(path).header("Authorization",auth)).andExpect(jsonPath("$.editable").value(false));
        mvc.perform(multipart(path).file(image).param("requestId",key).param("category","BAKIM")
                .header("Authorization",auth)).andExpect(status().isConflict());
        mvc.perform(delete(path+"/"+id).header("Authorization",auth)).andExpect(status().isConflict());
        mvc.perform(patch(path+"/"+id).header("Authorization",auth).contentType(MediaType.APPLICATION_JSON)
                .content("{\"category\":\"DIGER\"}")).andExpect(status().isConflict());
        material(base+"/materials",auth,"{\"requestId\":\""+key+"\",\"kind\":\"STATUS\",\"version\":0,\"used\":false}")
                .andExpect(status().isConflict());
        assertEquals(1,sql.queryForObject("select count(*) from saha_fotograflari where silinme is null",Integer.class));
    }

    private void startMaintenance(long id, String authorization) throws Exception {
        mvc.perform(post("/api/tasks/" + id + "/start").header("Authorization", authorization))
                .andExpect(status().isOk());
    }

    @Test
    void reportChecksConcurrentEditsUnicodeEvidenceAndStaleDeclaration() throws Exception {
        var tech=allow(MobileRole.FIELD_PERSONNEL);
        long org=organizationOf(tech);
        var token=bearer(login(tech,"report-field"));
        long id=nativeTask(org,tech.userId(),"bakim","REPORT-LOCK");
        long item=maintenanceItem(org,maintenanceList(org,id),"Kapı",true);
        String url="/api/tasks/"+id;
        startMaintenance(id,token);
        mvc.perform(post(url+"/maintenance").header("Authorization",token)).andExpect(status().isOk());
        String form=maintenanceDraft(0,item,"SUITABLE","").replace("\"operations\"","\"assessment\":\"SUITABLE\",\"operations\"");
        mvc.perform(put(url+"/maintenance/draft").header("Authorization",token)
                .contentType(MediaType.APPLICATION_JSON).content(form)).andExpect(status().isOk());
        submit(id,token,1).andExpect(status().is(422));
        sql.update("update kontrol_listesi_maddeleri set kanit_zorunlu=true where id=?",item);
        String path=url+"/report";
        mvc.perform(get(path)).andExpect(status().isUnauthorized());
        var raw=mvc.perform(get(path).header("Authorization",token)).andExpect(status().isOk())
                .andExpect(jsonPath("$.readiness.sections['Zorunlu fotoğraflar']").value(false))
                .andExpect(jsonPath("$.detail.workTime.running").value(true)).andReturn().getResponse();
        assertEquals(0,sql.queryForObject("select count(*) from servis_raporlari where gorev_id=?",Integer.class,id));
        String hash=json.readTree(raw.getContentAsByteArray()).get("sourceHash").asString();
        var input=new java.util.HashMap<String,Object>();
        input.put("sourceHash",hash);
        input.put("lockVersion",0);
        input.put("description","ü".repeat(2001));
        input.put("suggestions",java.util.List.of("SERVICE","MONITOR"));
        input.put("recommendations","");
        input.put("declared",true);
        material(path+"/draft",token,json.writeValueAsString(input)).andExpect(status().isBadRequest());
        input.put("description","  Türkçe Çığ İı  ");
        input.put("suggestions",java.util.List.of("NONE","SERVICE"));
        material(path+"/draft",token,json.writeValueAsString(input)).andExpect(status().is(422));
        input.put("suggestions",java.util.List.of("SERVICE","MONITOR"));
        String body=json.writeValueAsString(input);
        var results=runConcurrently(()->material(path+"/draft",token,body).andReturn().getResponse().getStatus());
        assertEquals(java.util.List.of(200,409),results.stream().sorted().toList());
        mvc.perform(get(path).header("Authorization",token))
                .andExpect(jsonPath("$.draft.description").value("  Türkçe Çığ İı  "))
                .andExpect(jsonPath("$.draft.declaredAt").exists())
                .andExpect(jsonPath("$.draft.number").value(matchesPattern("SR-[0-9]{4}-[0-9]{6,}")))
                .andExpect(jsonPath("$.readiness.percent").value(83));
        submit(id,token,1).andExpect(status().is(422));
        mvc.perform(put(url+"/maintenance/draft").header("Authorization",token)
                .contentType(MediaType.APPLICATION_JSON).content(form.replace("\"version\":0","\"version\":1")
                .replace("Saha notu","Güncel not"))).andExpect(status().isOk());
        mvc.perform(get(path).header("Authorization",token))
                .andExpect(jsonPath("$.draft.declaredAt").doesNotExist());
        input.put("lockVersion",1);
        material(path+"/draft",token,json.writeValueAsString(input)).andExpect(status().isConflict());
        assertEquals(0,sql.queryForObject("select count(*) from onay_islemleri where gorev_id=?",Integer.class,id));
    }

    private ResultActions submit(long task, String token, int version) throws Exception {
        var draft = sql.queryForList("select rapor_surumu,kilit_surumu,icerik_ozeti from servis_raporlari where gorev_id=?",task);
        String extra = draft.isEmpty() ? "" : ",\"reportVersion\":"+draft.get(0).get("rapor_surumu")
                +",\"lockVersion\":"+draft.get(0).get("kilit_surumu")+",\"contentHash\":\""+draft.get(0).get("icerik_ozeti")+"\"";
        extra+=",\"deliveryVersion\":"+sql.queryForObject("select coalesce(max(kayit_surumu),0) from musteri_imzalari where gorev_id=?",Long.class,task);
        return mvc.perform(post("/api/tasks/" + task + "/submit").header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content("{\"version\":" + version + extra + "}"));
    }

    private Map<String,Object> deliveryInput(long task,String token) throws Exception {
        var r=json.readTree(mvc.perform(get("/api/tasks/"+task+"/report").header("Authorization",token))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsByteArray());
        var d=r.get("draft");
        var input=new HashMap<String,Object>();
        input.put("accepted",false);
        input.put("report",Map.of("version",r.get("content").get("formVersion"),"reportVersion",d.get("version"),
                "lockVersion",d.get("lockVersion"),"contentHash",d.get("contentHash"),"deliveryVersion",
                sql.queryForObject("select coalesce(max(kayit_surumu),0) from musteri_imzalari where gorev_id=?",Long.class,task)));
        input.put("fields",Map.of("unsigned",true,"reason","Müşteri adreste bulunamadı","explanation","İkinci girişim"));
        return input;
    }

    private ResultActions deliver(long task,String token,String action,Map<String,Object> input) throws Exception {
        String url="/api/tasks/"+task+"/delivery/"+action;
        return mvc.perform(("draft".equals(action)?put(url):post(url)).header("Authorization",token)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsBytes(input)));
    }

    private String testImage(boolean ink,int width) throws Exception {
        return testImage(ink,width,175);
    }

    private String testImage(boolean ink,int width,int span) throws Exception {
        var image=new java.awt.image.BufferedImage(width,160,java.awt.image.BufferedImage.TYPE_INT_RGB);
        var g=image.createGraphics();
        g.setColor(java.awt.Color.WHITE);
        g.fillRect(0,0,width,160);
        if (ink) {
            g.setColor(java.awt.Color.BLUE.darker());
            if (span<16) g.drawLine(10,10,10+span,10+span);
            else g.drawPolyline(new int[]{10,85,120,175},new int[]{60,100,40,80},4);
        }
        g.dispose();
        var bytes=new java.io.ByteArrayOutputStream();
        javax.imageio.ImageIO.write(image,"png",bytes);
        return java.util.Base64.getEncoder().encodeToString(bytes.toByteArray());
    }

    @Test
    void deliveryValidatesSignatureAccessAndReportHistory() throws Exception {
        var tech=allow(MobileRole.FIELD_PERSONNEL);
        var token=bearer(login(tech,"delivery"));
        var org=organizationOf(tech);
        var other=bearer(login(createUserInOrganization(org,true,true,"FIELD_PERSONNEL"),"other"));
        var outside=bearer(login(allow(MobileRole.COMPANY_ADMIN),"external"));
        long id=nativeTask(org,tech.userId(),"bakim","DELIVERY");
        long item=maintenanceItem(org,maintenanceList(org,id),"Kapı",true);
        String path="/api/tasks/"+id;
        startMaintenance(id,token);
        mvc.perform(post(path+"/maintenance").header("Authorization",token)).andExpect(status().isOk());
        var draft=maintenanceDraft(0,item,"SUITABLE","").replace("\"operations\"","\"assessment\":\"SUITABLE\",\"operations\"");
        mvc.perform(put(path+"/maintenance/draft").header("Authorization",token)
                .contentType(MediaType.APPLICATION_JSON).content(draft)).andExpect(status().isOk());
        prepareReport(id,token);
        submit(id,token,1).andExpect(status().is(422));
        var input=deliveryInput(id,token);
        deliver(id,other,"draft",input).andExpect(status().isNotFound());
        deliver(id,outside,"draft",input).andExpect(status().isForbidden());
        input.put("fields",Map.of("unsigned",true,"reason","Diğer"));
        deliver(id,token,"unsigned",input).andExpect(status().is(422));
        deliver(id,token,"draft",input).andExpect(status().isOk()).andExpect(jsonPath("$.version").value(1));
        deliver(id,token,"draft",input).andExpect(status().isConflict());
        input=deliveryInput(id,token);
        deliver(id,token,"draft",input).andExpect(status().isOk()).andExpect(jsonPath("$.version").value(2));
        submit(id,token,1).andExpect(status().is(422));
        input=deliveryInput(id,token);
        input.put("declarationVersion","1.0");
        input.put("png",testImage(true,300));
        input.put("fields",Map.of("unsigned",false,"authority","Bina Yöneticisi"));
        input.put("accepted",true);
        deliver(id,token,"signature",input).andExpect(status().is(422));
        input.put("fields",Map.of("unsigned",false,"name","Çığ ŞĞÜ","authority","Bina Yöneticisi","comment","İşlem görüldü"));
        input.put("accepted",false);
        deliver(id,token,"signature",input).andExpect(status().is(422));
        input.put("accepted",true);
        var damaged=java.util.Base64.getDecoder().decode(testImage(true,300));
        damaged[29]^=1;
        for (String bad:java.util.List.of("", "bm90LXBuZw==",testImage(false,300),testImage(true,2049),
                testImage(true,300,0),testImage(true,300,5),java.util.Base64.getEncoder().encodeToString(damaged),
                java.util.Base64.getEncoder().encodeToString(new byte[524289]))) {
            input.put("png",bad);
            deliver(id,token,"signature",input).andExpect(status().is(422));
        }
        input.put("png",testImage(true,300));
        var rollbackRequest=Map.copyOf(input);
        var transaction=new org.springframework.transaction.support.TransactionTemplate(
                application.getBean(org.springframework.transaction.PlatformTransactionManager.class));
        transaction.executeWithoutResult(tx->{
            try {
                deliver(id,token,"signature",rollbackRequest).andExpect(status().isOk());
                tx.setRollbackOnly();
            } catch (Exception ex) { throw new AssertionError(ex); }
        });
        var failure=assertThrows(org.springframework.web.server.ResponseStatusException.class,()->
            transaction.executeWithoutResult(tx->{
                try {
                    deliver(id,token,"signature",rollbackRequest).andExpect(status().isOk());
                    String ref=sql.queryForObject("select imza_depolama_referansi from musteri_imzalari where gorev_id=? and durum='SIGNED'",String.class,id);
                    java.nio.file.Files.write(fileRoot.resolve("signatures").resolve(ref),new byte[]{0});
                } catch (Exception ex) { throw new AssertionError(ex); }
            }));
        assertEquals(503,failure.getStatusCode().value());
        try (var files=java.nio.file.Files.list(fileRoot.resolve("signatures"))) {
            assertEquals(0L,files.count());
        }
        assertEquals(0,sql.queryForObject("select count(*) from musteri_imzalari where durum='SIGNED'",Integer.class));
        var response=deliver(id,token,"signature",input).andExpect(status().isOk())
                .andExpect(jsonPath("$.fields.name").value("Çığ ŞĞÜ"))
                .andExpect(jsonPath("$.ready").value(true)).andReturn().getResponse();
        long key=json.readTree(response.getContentAsByteArray()).get("id").asLong();
        String image=path+"/delivery/signatures/"+key+"/image";
        mvc.perform(get(image).header("Authorization",token)).andExpect(status().isOk())
                .andExpect(jsonPath("$.png").value(input.get("png")));
        for (String denied:java.util.List.of(other,outside))
            mvc.perform(get(image).header("Authorization",denied)).andExpect(status().isNotFound());
        mvc.perform(get("/api/tasks/"+(id+1)+"/delivery/signatures/"+key+"/image").header("Authorization",token))
                .andExpect(status().isNotFound());
        var hash=sql.queryForObject("select imza_checksum from musteri_imzalari where id=?",String.class,key);
        sql.update("update musteri_imzalari set imza_checksum=repeat('0',64) where id=?",key);
        mvc.perform(get(image).header("Authorization",token)).andExpect(status().isServiceUnavailable());
        submit(id,token,1).andExpect(status().isServiceUnavailable());
        sql.update("update musteri_imzalari set imza_checksum=? where id=?",hash,key);
        var r=json.readTree(mvc.perform(get(path+"/report").header("Authorization",token)).andExpect(status().isOk())
                .andExpect(jsonPath("$.detail.workTime.running").value(true)).andReturn().getResponse().getContentAsByteArray());
        var unchanged=Map.of("sourceHash",r.get("sourceHash"),"lockVersion",r.get("draft").get("lockVersion"),
            "description","İşlem ölçüldü. Çığ ŞĞÜ","suggestions",java.util.List.of(),"recommendations","","declared",true);
        var same=mvc.perform(put(path+"/report/draft").header("Authorization",token).contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsBytes(unchanged))).andExpect(status().isOk()).andReturn().getResponse();
        mvc.perform(get(path+"/delivery/readiness").header("Authorization",token))
                .andExpect(jsonPath("$.ready").value(true)).andExpect(jsonPath("$.id").value((int)key));
        var update=new HashMap<String,Object>(unchanged);
        update.put("description","Güncel açıklama");
        update.put("lockVersion",json.readTree(same.getContentAsByteArray()).get("draft").get("lockVersion"));
        var once=new java.util.concurrent.atomic.AtomicBoolean();
        var raceInput=new HashMap<>(input);
        raceInput.put("report",deliveryInput(id,token).get("report"));
        raceInput.put("png",testImage(true,310));
        var results=runConcurrently(()->once.compareAndSet(false,true)?
                mvc.perform(put(path+"/report/draft").header("Authorization",token).contentType(MediaType.APPLICATION_JSON)
                    .content(json.writeValueAsBytes(update))).andExpect(status().isOk()).andReturn().getResponse().getStatus():
                deliver(id,token,"signature",raceInput).andReturn().getResponse().getStatus());
        assertTrue(results.stream().allMatch(code->code==200 || code==409));
        mvc.perform(get(path+"/delivery/readiness").header("Authorization",token)).andExpect(jsonPath("$.changed").value(true))
                .andExpect(jsonPath("$.ready").value(false));
        assertEquals("İşlem ölçüldü. Çığ ŞĞÜ",sql.queryForObject(
                "select rapor_kopyasi->'serviceReport'->>'description' from musteri_imzalari where id=? and gecersiz_zamani is not null",String.class,key));
        submit(id,token,1).andExpect(status().is(422));
        input.put("report",deliveryInput(id,token).get("report"));
        deliver(id,token,"signature",input).andExpect(status().is(422));
        input.put("png",testImage(true,320));
        var saved=deliver(id,token,"signature",input).andExpect(status().isOk()).andReturn().getResponse();
        long newId=json.readTree(saved.getContentAsByteArray()).get("id").asLong();
        var manager=bearer(login(createUserInOrganization(org,true,true,"COMPANY_ADMIN"),"delivery-manager"));
        String signedPath=path+"/delivery/signatures/"+newId+"/image";
        mvc.perform(get(signedPath).header("Authorization",manager)).andExpect(status().isNotFound());
        submit(id,token,1).andExpect(status().isOk()).andExpect(jsonPath("$.workTime.running").value(false));
        mvc.perform(get(signedPath).header("Authorization",manager)).andExpect(status().isOk());
        mvc.perform(get("/api/tasks/history?signature=SIGNED").header("Authorization",token))
            .andExpect(jsonPath("$.items[0].signature").value("SIGNED"));
        long secondTask=nativeTask(org,tech.userId(),"bakim","SECOND");
        long secondItem=maintenanceItem(org,maintenanceList(org,secondTask),"Kapı",true);
        startMaintenance(secondTask,token);
        String maintenance="/api/tasks/"+secondTask+"/maintenance";
        mvc.perform(post(maintenance).header("Authorization",token)).andExpect(status().isOk());
        mvc.perform(put(maintenance+"/draft").header("Authorization",token).contentType(MediaType.APPLICATION_JSON)
                .content(maintenanceDraft(0,secondItem,"SUITABLE","").replace("\"operations\"","\"assessment\":\"SUITABLE\",\"operations\"")))
                .andExpect(status().isOk());
        prepareReport(secondTask,token);
        var replay=new HashMap<>(input);
        replay.put("report",deliveryInput(secondTask,token).get("report"));
        deliver(secondTask,token,"signature",replay).andExpect(status().is(422));
        assertEquals(0,sql.queryForObject("select count(*) from musteri_imzalari where gorev_id=?",Integer.class,secondTask));
        mvc.perform(get(path+"/delivery").header("Authorization",token)).andExpect(jsonPath("$.status").value("SIGNED"))
                .andExpect(jsonPath("$.ready").value(false));
        deliver(id,token,"draft",deliveryInput(id,token)).andExpect(status().isConflict());
        long approval=sql.queryForObject("select id from onay_islemleri where gorev_id=?",Long.class,id);
        mvc.perform(post("/api/tasks/approvals/"+approval+"/revision").header("Authorization",manager)
                .contentType(MediaType.APPLICATION_JSON).content("{\"explanation\":\"Kontrol\"}")).andExpect(status().isNoContent());
        mvc.perform(post(path+"/revision/start").header("Authorization",token)).andExpect(status().isOk());
        prepareReport(id,token);
        submit(id,token,3).andExpect(status().is(422));
        assertEquals("REPORT_CHANGED",sql.queryForObject("select gecersiz_nedeni from musteri_imzalari where id=?",String.class,newId));
        mvc.perform(get("/api/tasks/history?signature=INVALID").header("Authorization",token))
            .andExpect(jsonPath("$.items[0].id").value((int)id));
        mvc.perform(get(path+"/reports/"+approval).header("Authorization",token))
            .andExpect(jsonPath("$.signature").value("SIGNED"))
            .andExpect(jsonPath("$.content.delivery").doesNotExist());
        deliver(id,token,"unsigned",deliveryInput(id,token)).andExpect(status().is(422));
        var revisedSignature=new HashMap<>(input);
        revisedSignature.put("report",deliveryInput(id,token).get("report"));
        revisedSignature.put("png",testImage(true,330));
        deliver(id,token,"signature",revisedSignature).andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("SIGNED"));
        submit(id,token,3).andExpect(status().isOk());
        long again=sql.queryForObject("select max(id) from onay_islemleri where gorev_id=?",Long.class,id);
        mvc.perform(post("/api/tasks/approvals/"+again+"/revision").header("Authorization",manager)
                .contentType(MediaType.APPLICATION_JSON).content("{\"explanation\":\"İkinci inceleme\"}")).andExpect(status().isNoContent());
        mvc.perform(get(path+"/approval-history").header("Authorization",token))
            .andExpect(jsonPath("$.items[0].note").value("Kontrol"))
            .andExpect(jsonPath("$.items[1].note").value("İkinci inceleme"));
        deliver(id,token,"draft",input).andExpect(status().isConflict());
    }

    @Test
    void personalHistoryFiltersCountsAndPages() throws Exception {
        var tech=allow(MobileRole.FIELD_PERSONNEL);
        long org=organizationOf(tech);
        String token=bearer(login(tech,"personal"));
        long one=nativeTask(org,tech.userId(),"bakim","İŞ-ÇAĞRI");
        long two=nativeTask(org,tech.userId(),"ariza","SECOND");
        sql.update("update gorevler set crm_durumu='iptal_edildi',crm_musteri_id=82,crm_asansor_id=73 where id=?",one);
        sql.update("update gorevler set crm_durumu='kapatildi' where id=?",two);
        var other=createUserInOrganization(org,true,true,"FIELD_PERSONNEL");
        long third=nativeTask(org,other.userId(),"ariza","OTHER");
        sql.update("update gorevler set crm_durumu='tamamlandi' where id=?",third);
        String path="/api/tasks/history";
        mvc.perform(get(path+"/statistics").header("Authorization",token)).andExpect(status().isOk())
            .andExpect(jsonPath("$.all").value(2)).andExpect(jsonPath("$.completed").value(1))
            .andExpect(jsonPath("$.cancelled").value(1));
        mvc.perform(get(path+"/options?field=customerId").header("Authorization",token)).andExpect(jsonPath("$[0]").value(82));
        mvc.perform(get(path+"?status=cancelled&search=is-cagri&type=bakim&customerId=82&elevatorId=73&sort=priority")
            .header("Authorization",token)).andExpect(jsonPath("$.items[0].id").value((int)one)).andExpect(jsonPath("$.total").value(1));
        mvc.perform(get(path+"?dateFrom=2000-01-01&dateTo=2000-01-02").header("Authorization",token))
            .andExpect(jsonPath("$.total").value(0));
        mvc.perform(get(path+"?dateFrom=2026-01-02&dateTo=2026-01-01").header("Authorization",token)).andExpect(status().isBadRequest());
        mvc.perform(get(path+"?size=51").header("Authorization",token)).andExpect(status().isBadRequest());
        for(String sort:java.util.List.of("oldest","newest","updated","priority")) {
            var ids=new java.util.HashSet<Long>();
            for(int page=0;page<=1;page++){
                var response=mvc.perform(get(path+"?size=1&page="+page+"&sort="+sort).header("Authorization",token))
                    .andExpect(status().isOk()).andExpect(jsonPath("$.hasNext").value(page==0)).andReturn().getResponse();
                ids.add(json.readTree(response.getContentAsByteArray()).at("/items/0/id").asLong());
            }
            assertEquals(java.util.Set.of(one,two),ids);
        }
        mvc.perform(get(path+"?revision=old").header("Authorization",token)).andExpect(status().isConflict());
        mvc.perform(get("/api/tasks/"+one+"/history?timeline=true").header("Authorization",token))
            .andExpect(jsonPath("$.items.length()").value(0));
        mvc.perform(post("/api/tasks/"+one+"/revision/start").header("Authorization",token)).andExpect(status().isConflict());
    }

    private String pdfText(String path,String token) throws Exception {
        var bytes=mvc.perform(get(path).header("Authorization",token)).andExpect(status().isOk())
            .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.content().contentType("application/pdf"))
            .andReturn().getResponse().getContentAsByteArray();
        try(var pdf=org.apache.pdfbox.Loader.loadPDF(bytes)){
            return new org.apache.pdfbox.text.PDFTextStripper().getText(pdf);
        }
    }

    private void declareReport(long task, String token) throws Exception {
        prepareReport(task,token);
        deliver(task,token,"unsigned",deliveryInput(task,token)).andExpect(status().isOk())
                .andExpect(jsonPath("$.ready").value(true)).andExpect(jsonPath("$.signedAt").doesNotExist())
                .andExpect(jsonPath("$.deliveredAt").doesNotExist());
    }

    private void prepareReport(long task, String token) throws Exception {
        String path="/api/tasks/"+task+"/report";
        var response=mvc.perform(get(path).header("Authorization",token)).andExpect(status().isOk())
                .andExpect(jsonPath("$.editable").value(true)).andExpect(jsonPath("$.draft.declaredAt").doesNotExist())
                .andReturn().getResponse();
        var data=json.readTree(response.getContentAsByteArray());
        var body=json.writeValueAsString(java.util.Map.of("sourceHash",data.get("sourceHash").asString(),
                "lockVersion",data.get("draft").get("lockVersion").asLong(),"description","İşlem ölçüldü. Çığ ŞĞÜ",
                "suggestions",java.util.List.of(),"recommendations","","declared",true));
        mvc.perform(put(path+"/draft").header("Authorization",token).contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isOk()).andExpect(jsonPath("$.readiness.percent").value(100))
                .andExpect(jsonPath("$.detail.workTime.running").value(true));
        mvc.perform(put(path+"/draft").header("Authorization",token).contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isConflict());
        mvc.perform(get(path+"/preview").header("Authorization",token))
                .andExpect(jsonPath("$.draft.description").value("İşlem ölçüldü. Çığ ŞĞÜ"));
    }

    @Test
    void workflowLocksSnapshotsAndPreservesWorkingTime() throws Exception {
        var tech = allow(MobileRole.FIELD_PERSONNEL);
        long org = organizationOf(tech);
        var token = bearer(login(tech, "workflow-field"));
        var manager = bearer(login(createUserInOrganization(org,true,true,"COMPANY_ADMIN"), "workflow-admin"));
        var outside = bearer(login(allow(MobileRole.COMPANY_ADMIN), "outside"));
        var colleague = bearer(login(createUserInOrganization(org,true,true,"FIELD_PERSONNEL"), "colleague"));
        long id = nativeTask(org,tech.userId(),"bakim","WORKFLOW");
        sql.update("update gorevler set planlanan_baslangic=now() where id=?",id);
        long item = maintenanceItem(org,maintenanceList(org,id),"Kapı",true);
        String url = "/api/tasks/" + id;
        startMaintenance(id,token);
        sql.update("update gorevler set aktif_baslangic=now()-interval '2 minutes' where id=?",id);
        mvc.perform(post(url+"/pause").header("Authorization",token)).andExpect(status().isOk())
                .andExpect(jsonPath("$.workTime.paused").value(true));
        long paused = sql.queryForObject("select birikmis_sure_ms from gorevler where id=?",Long.class,id);
        assertTrue(paused >= 119000);
        assertEquals(0, sql.queryForObject("select count(*) from onay_islemleri where gorev_id=?", Integer.class, id));
        submit(id,token,0).andExpect(status().isConflict());
        mvc.perform(get(url).header("Authorization",token)).andExpect(jsonPath("$.workTime.paused").value(true))
                .andExpect(jsonPath("$.workTime.milliseconds").value((int) paused));
        mvc.perform(post(url+"/pause").header("Authorization",token)).andExpect(status().isConflict());
        mvc.perform(post(url+"/resume").header("Authorization",token)).andExpect(status().isOk())
                .andExpect(jsonPath("$.workTime.running").value(true));
        mvc.perform(post(url+"/maintenance").header("Authorization",token)).andExpect(status().isOk());
        submit(id,token,0).andExpect(status().is(422));
        String draft = maintenanceDraft(0,item,"SUITABLE","").replace("\"operations\"", "\"assessment\":\"SUITABLE\",\"operations\"");
        mvc.perform(put(url+"/maintenance/draft").header("Authorization",token)
                .contentType(MediaType.APPLICATION_JSON).content(draft)).andExpect(status().isOk());
        declareReport(id,token);
        mvc.perform(get(url+"/report").header("Authorization",colleague)).andExpect(status().isNotFound());
        mvc.perform(get(url+"/report").header("Authorization",outside)).andExpect(status().isNotFound());
        mvc.perform(post(url+"/submit").header("Authorization",token).contentType(MediaType.APPLICATION_JSON)
                .content("{\"version\":1,\"reportVersion\":0,\"lockVersion\":1,\"contentHash\":\"old\"}"))
                .andExpect(status().isConflict());
        mvc.perform(get(url+"/report/readiness").header("Authorization",token))
                .andExpect(jsonPath("$.percent").value(100));
        submit(id,colleague,1).andExpect(status().isNotFound());
        submit(id,outside,1).andExpect(status().isForbidden());
        submit(id,token,0).andExpect(status().isConflict());
        sql.execute("alter table bildirimler add constraint reject_workflow_fixture check (bildirim_turu <> 'ONAY_BEKLIYOR')");
        try {
            submit(id,token,1).andExpect(status().isInternalServerError());
            assertEquals(0,sql.queryForObject("select count(*) from onay_islemleri where gorev_id=?",Integer.class,id));
            mvc.perform(get(url).header("Authorization",token)).andExpect(jsonPath("$.workTime.running").value(true));
        } finally {
            sql.execute("alter table bildirimler drop constraint reject_workflow_fixture");
        }
        var results = runConcurrently(() -> submit(id,token,1).andReturn().getResponse().getStatus());
        assertEquals(java.util.List.of(200,409),results.stream().sorted().toList());
        mvc.perform(get(url+"/report").header("Authorization",token)).andExpect(status().isOk())
                .andExpect(jsonPath("$.editable").value(false)).andExpect(jsonPath("$.historical").value(true))
                .andExpect(jsonPath("$.draft.version").value(1));
        assertEquals(1,sql.queryForObject("select count(*) from bildirimler where gorev_id=?",Integer.class,id));
        mvc.perform(get("/api/dashboard/summary").header("Authorization",token))
                .andExpect(jsonPath("$.pending").value(1)).andExpect(jsonPath("$.inProgress").value(0))
                .andExpect(jsonPath("$.completed").value(0));
        mvc.perform(get(url+"/materials").header("Authorization",token)).andExpect(jsonPath("$.editable").value(false));
        mvc.perform(get(url+"/attachments").header("Authorization",token)).andExpect(jsonPath("$.editable").value(false));
        String approvals = "/api/tasks/approvals";
        mvc.perform(get(approvals).header("Authorization",manager)).andExpect(status().isOk())
                .andExpect(jsonPath("$[0].content.delivery.status").value("UNSIGNED"))
                .andExpect(jsonPath("$[0].content.delivery.declaration").doesNotExist())
                .andExpect(jsonPath("$[0].content.delivery.deliveredAt").doesNotExist())
                .andExpect(jsonPath("$[0].content.draft.version").value(1));
        mvc.perform(get(approvals).header("Authorization",token)).andExpect(status().isForbidden());
        long first = sql.queryForObject("select id from onay_islemleri where gorev_id=?",Long.class,id);
        String reports=url+"/reports/";
        String pdf=reports+first+"/pdf";
        String list="/api/tasks/history";
        mvc.perform(get(list+"?status=pending&signature=UNSIGNED&search=SR-").header("Authorization",token))
            .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(1));
        String pending=pdfText(pdf+"?decision=YEREL_BEKLIYOR",token);
        assertTrue(pending.contains("Yönetici Onayı Bekleniyor") && pending.contains("İşlem ölçüldü. Çığ ŞĞÜ"));
        for(String denied:java.util.List.of(outside,colleague)) {
            for(String endpoint:java.util.List.of(pdf,reports+first,url+"/approval-history",url+"/history?timeline=true"))
                mvc.perform(get(endpoint).header("Authorization",denied)).andExpect(status().isNotFound());
        }
        mvc.perform(get(reports+(first+900)+"/pdf").header("Authorization",token)).andExpect(status().isNotFound());
        mvc.perform(post(approvals+"/"+first+"/approve").header("Authorization",token)).andExpect(status().isForbidden());
        mvc.perform(post(approvals+"/"+first+"/approve").header("Authorization",outside)).andExpect(status().isNotFound());
        mvc.perform(post(approvals+"/"+first+"/revision").header("Authorization",manager)
                .contentType(MediaType.APPLICATION_JSON).content("{\"explanation\":\" \"}")).andExpect(status().isBadRequest());
        mvc.perform(post(approvals+"/"+first+"/revision").header("Authorization",manager)
                .contentType(MediaType.APPLICATION_JSON).content("{\"explanation\":\"Kontrol\"}")).andExpect(status().isNoContent());
        mvc.perform(get(url).header("Authorization",token)).andExpect(jsonPath("$.workTime.running").value(false))
                .andExpect(jsonPath("$.correction").value("Kontrol"));
        mvc.perform(get(list+"?status=correction").header("Authorization",token))
            .andExpect(jsonPath("$.items[0].note").value("Kontrol")).andExpect(jsonPath("$.items[0].fresh").value(true));
        mvc.perform(get(pdf+"?decision=YEREL_BEKLIYOR").header("Authorization",token)).andExpect(status().isConflict());
        mvc.perform(post(url+"/revision/start").header("Authorization",colleague)).andExpect(status().isNotFound());
        mvc.perform(post(url+"/revision/start").header("Authorization",token)).andExpect(status().isOk())
                .andExpect(jsonPath("$.workTime.running").value(true));
        mvc.perform(get(list+"?status=correction").header("Authorization",token))
            .andExpect(jsonPath("$.items[0].status").value("devam_ediyor"));
        declareReport(id,token);
        submit(id,token,3).andExpect(status().isOk()).andExpect(jsonPath("$.workTime.running").value(false));
        long second = sql.queryForObject("select max(id) from onay_islemleri where gorev_id=?",Long.class,id);
        assertTrue(second > first);
        assertEquals("1",sql.queryForObject("select gonderim_icerigi->'serviceReport'->>'version' from onay_islemleri where id=?",String.class,first));
        assertEquals("2",sql.queryForObject("select gonderim_icerigi->'serviceReport'->>'version' from onay_islemleri where id=?",String.class,second));
        long elapsed = sql.queryForObject("select birikmis_sure_ms from gorevler where id=?",Long.class,id);
        assertTrue(elapsed >= paused);
        mvc.perform(post(approvals+"/"+first+"/approve").header("Authorization",manager)).andExpect(status().isNotFound());
        mvc.perform(post(approvals+"/"+second+"/approve").header("Authorization",manager)).andExpect(status().isNoContent());
        mvc.perform(get(url).header("Authorization",token)).andExpect(jsonPath("$.task.status").value("tamamlandi"))
                .andExpect(jsonPath("$.workTime.milliseconds").value((int) elapsed));
        mvc.perform(get(url+"/report").header("Authorization",token)).andExpect(jsonPath("$.editable").value(false));
        deliver(id,token,"draft",deliveryInput(id,token)).andExpect(status().isConflict());
        material(url+"/report/draft",token,"""
            {"lockVersion":2,"sourceHash":"stale","description":"","recommendations":"","suggestions":[],"declared":false}
            """).andExpect(status().isConflict());
        mvc.perform(post(url+"/start").header("Authorization",token)).andExpect(status().isConflict());
        assertEquals(4,sql.queryForObject("select count(*) from bildirimler where gorev_id=?",Integer.class,id));
        mvc.perform(get("/api/dashboard/summary").header("Authorization",token))
                .andExpect(jsonPath("$.pending").value(0)).andExpect(jsonPath("$.completed").value(1));
        mvc.perform(get(list+"?status=completed").header("Authorization",token))
            .andExpect(jsonPath("$.total").value(1)).andExpect(jsonPath("$.counts.all").value(1));
        mvc.perform(get(url+"/approval-history").header("Authorization",token))
            .andExpect(jsonPath("$.items[0].decision").value("YEREL_IADE"))
            .andExpect(jsonPath("$.items[1].decision").value("YEREL_ONAY"));
        mvc.perform(get(reports+first).header("Authorization",token))
            .andExpect(jsonPath("$.content.serviceReport.version").value(1));
        var events=json.readTree(mvc.perform(get(url+"/history?timeline=true").header("Authorization",token))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsByteArray()).get("items");
        java.time.Instant last=java.time.Instant.EPOCH;
        int sent=0;
        for(var event:events) {
            var time=java.time.OffsetDateTime.parse(event.get("moment").asString()).toInstant();
            assertFalse(time.isBefore(last));
            last=time;
            if(event.get("kind").asString().endsWith("GONDERILDI")) sent++;
        }
        assertEquals(2,sent);
        String old=pdfText(pdf,token);
        assertTrue(old.contains("Düzeltme İstendi") && old.contains("Sürüm 1") && !old.contains("Tarafından Onaylandı"));
        String approved=pdfText(reports+second+"/pdf",token);
        // Reuse only synthetic responses, without credentials, in Flutter contract tests.
        var contract=new HashMap<String,JsonNode>();
        for(String endpoint:java.util.List.of(list,url+"/approval-history",reports+second)) {
            var response=mvc.perform(get(endpoint).header("Authorization",token)).andExpect(status().isOk())
                .andReturn().getResponse();
            contract.put(endpoint,json.readTree(response.getContentAsByteArray()));
        }
        java.nio.file.Files.write(java.nio.file.Path.of("target","approval-history-contract.json"),
            json.writeValueAsBytes(contract));
        assertTrue(approved.contains("Yönetici Tarafından Onaylandı") && approved.contains("Sürüm 2"));
        var replacement=createUserInOrganization(org,true,true,"FIELD_PERSONNEL");
        String next=bearer(login(replacement,"transfer"));
        sql.update("update gorevler set atanan_kullanici_id=? where id=?",replacement.userId(),id);
        for(String unauthorized:java.util.List.of(token,next)) {
            mvc.perform(get(pdf).header("Authorization",unauthorized)).andExpect(status().isNotFound());
            mvc.perform(get(reports+first).header("Authorization",unauthorized)).andExpect(status().isNotFound());
        }
        mvc.perform(get(url+"/approval-history").header("Authorization",next)).andExpect(jsonPath("$.items.length()").value(0));
        mvc.perform(get(url).header("Authorization",next)).andExpect(jsonPath("$.task.approval").doesNotExist())
            .andExpect(jsonPath("$.history.items").isEmpty());
        mvc.perform(get(list).header("Authorization",token)).andExpect(jsonPath("$.total").value(0));
        mvc.perform(get(list).header("Authorization",next)).andExpect(jsonPath("$.items[0].report").doesNotExist());
    }

    private long maintenanceList(long org, long task) {
        return sql.queryForObject("""
                insert into kontrol_listeleri (organizasyon_id, gorev_id, baslik, liste_turu, sablon_surumu)
                values (?, ?, 'Bakım test listesi', 'BAKIM', 1) returning id
                """, Long.class, org, task);
    }

    private long maintenanceItem(long org, long list, String title, boolean applicable) {
        return sql.queryForObject("""
                insert into kontrol_listesi_maddeleri (organizasyon_id, kontrol_listesi_id, baslik, zorunlu_mu,
                    cevap_turu, sira_no, uygulanamaz_izinli)
                values (?, ?, ?, true, 'METIN', 1, ?) returning id
                """, Long.class, org, list, title, applicable);
    }

    private String maintenanceDraft(long version, long item, String result, String fields) {
        return """
                {"version":%d,"answers":[{"itemId":%d,"result":"%s"%s}],"operations":["DOORS"],"notes":"Saha notu"}
                """.formatted(version, item, result, fields);
    }

    @Test
    void faultServiceReportsUnperformedRequiredSafetyCheckWithoutReopening() throws Exception {
        var tech = allow(MobileRole.FIELD_PERSONNEL);
        var authorization = bearer(login(tech, "fault-device"));
        long org = organizationOf(tech);
        long task = nativeTask(org, tech.userId(), "ariza", "FAULT");
        long service = nativeTask(org, tech.userId(), "kontrol", "SERVICE");
        long list = maintenanceList(org, task);
        long item = maintenanceItem(org, list, "Son güvenlik kontrolü", false);
        sql.update("update kontrol_listesi_maddeleri set guvenlik_kontrolu = true where id = ?", item);
        String endpoint = "/api/tasks/" + task + "/fault-service";
        mvc.perform(post(endpoint).header("Authorization", authorization)).andExpect(status().isConflict());
        startMaintenance(task, authorization);
        startMaintenance(service, authorization);
        var started = sql.queryForObject("select baslama_tarihi from gorevler where id = ?",
                java.time.OffsetDateTime.class, task);
        var opens = runConcurrently(() -> mvc.perform(post(endpoint).header("Authorization", authorization))
                .andReturn().getResponse().getStatus());
        assertEquals(java.util.List.of(200, 200), opens.stream().sorted().toList());
        assertEquals(1, sql.queryForObject("select count(*) from ariza_mudahale_formlari where gorev_id = ? and crm_destek_id is null", Integer.class, task));
        mvc.perform(get(endpoint).header("Authorization", authorization)).andExpect(status().isOk())
                .andExpect(jsonPath("$.categories[0].items[0].safetyControl").value(true))
                .andExpect(jsonPath("$.readiness.percent").value(0));
        mvc.perform(post("/api/tasks/" + service + "/fault-service").header("Authorization", authorization))
                .andExpect(status().isOk()).andExpect(jsonPath("$.task.task.type").value("kontrol"));
        mvc.perform(get(endpoint)).andExpect(status().isUnauthorized());
        var other = bearer(login(allow(MobileRole.FIELD_PERSONNEL), "other-fault-device"));
        mvc.perform(get(endpoint).header("Authorization", other)).andExpect(status().isNotFound());

        String payload = """
            {"version":0,"checks":[{"itemId":%d,"result":"NOT_PERFORMED","explanation":"Güvenli test koşulu yok"}],
             "operations":[],"initialState":"STOPPED","entrapment":"NONE","inspection":"İlk gözlem",
             "diagnosis":"UNKNOWN","diagnosisNotes":"İleri inceleme gerekiyor","interventionNotes":"Müdahale yapılamadı",
             "outcome":"UNRESOLVED","recommendation":"AUTHORIZED_REVIEW","followUp":true,"followUpReason":"SAFETY_REVIEW",
             "followUpNotes":"Yeniden kontrol","followUpPriority":"yuksek","followUpDate":"2026-12-15"}
            """.formatted(item);
        faultSave(endpoint, authorization, payload.replace("AUTHORIZED_REVIEW", "REOPEN")).andExpect(status().isBadRequest());
        faultSave(endpoint, authorization, payload.replace("NOT_PERFORMED", "NOT_APPLICABLE")).andExpect(status().isBadRequest());
        faultSave(endpoint, authorization, payload.replace("NOT_PERFORMED", "INVALID")).andExpect(status().isBadRequest());
        faultSave(endpoint, authorization, payload.replace("Güvenli test koşulu yok", " ")).andExpect(status().isOk())
                .andExpect(jsonPath("$.readiness.recordedChecks").value(0))
                .andExpect(jsonPath("$.readiness.errors").isNotEmpty());
        faultSave(endpoint, authorization, payload).andExpect(status().isConflict());
        faultSave(endpoint, authorization, payload.replace("\"version\":0", "\"version\":1"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.readiness.recordedChecks").value(1))
                .andExpect(jsonPath("$.readiness.passedChecks").value(0));
        mvc.perform(get(endpoint + "/readiness").header("Authorization", authorization))
                .andExpect(status().isOk()).andExpect(jsonPath("$.errors").isEmpty())
                .andExpect(jsonPath("$.percent").value(100));
        assertEquals(1, sql.queryForObject("select count(*) from gorev_islem_gecmisi where gorev_id = ? and islem_turu = 'SERVIS_KONTROL_GECMISI'", Integer.class, task));
        assertEquals(started, sql.queryForObject("select baslama_tarihi from gorevler where id = ?", java.time.OffsetDateTime.class, task));
        assertEquals("CALISILIYOR", sql.queryForObject("select mobil_durumu from gorevler where id = ?", String.class, task));
        declareReport(task,authorization);
        submit(task,authorization,2).andExpect(status().isOk()).andExpect(jsonPath("$.task.status").value("onay_bekliyor"));
        mvc.perform(get("/api/tasks/"+service).header("Authorization",authorization))
                .andExpect(jsonPath("$.workTime.running").value(true));
    }

    @Test
    void serviceWithoutFaultRequiresEvaluationAndRejectsUnclassifiedReopening() throws Exception {
        var tech = allow(MobileRole.FIELD_PERSONNEL);
        var authorization = bearer(login(tech, "service-device"));
        long org = organizationOf(tech);
        task(org, tech.userId(), 12012, "atandi", "orta", "bakim", null);
        long maintenance = taskId(org, 12012);
        startMaintenance(maintenance, authorization);
        mvc.perform(post("/api/tasks/" + maintenance + "/fault-service").header("Authorization", authorization))
                .andExpect(status().isNotFound());

        long service = nativeTask(org, tech.userId(), "kontrol", "SERVICE");
        long item = maintenanceItem(org, maintenanceList(org, service), "Son kontrol", true);
        startMaintenance(service, authorization);
        String endpoint = "/api/tasks/" + service + "/fault-service";
        mvc.perform(post(endpoint).header("Authorization", authorization)).andExpect(status().isOk())
                .andExpect(jsonPath("$.categories[0].items[0].safetyControl").isEmpty());
        String draft = """
            {"version":0,"checks":[{"itemId":%d,"result":"PASSED"}],"operations":[],"faultFound":false,
             "initialState":"WORKING","entrapment":"NONE","inspection":"İncelendi",
             "serviceEvaluation":"Arıza bulunmadı","interventionNotes":"Kontrol gerçekleştirildi",
             "outcome":"SERVICE_COMPLETED","recommendation":"AUTHORIZED_REVIEW","followUp":false}
            """.formatted(item);
        faultSave(endpoint, authorization, draft.replace("AUTHORIZED_REVIEW", "REOPEN"))
                .andExpect(status().isBadRequest());
        faultSave(endpoint, authorization, draft).andExpect(status().isOk())
                .andExpect(jsonPath("$.readiness.errors").isEmpty());
        assertNull(sql.queryForObject("select guvenlik_kontrolu from kontrol_listesi_maddeleri where id = ?", Boolean.class, item));
        assertEquals(12012L, sql.queryForObject("select crm_gorev_id from gorevler where id = ?", Long.class, maintenance));
        declareReport(service,authorization);
        submit(service,authorization,1).andExpect(status().isOk()).andExpect(jsonPath("$.workTime.running").value(false));
        assertEquals("onay_bekliyor", sql.queryForObject("select crm_durumu from gorevler where id=?",String.class,service));
        faultSave(endpoint, authorization, draft.replace("\"version\":0", "\"version\":1")).andExpect(status().isConflict());
    }

    private ResultActions faultSave(String endpoint, String authorization, String draft) throws Exception {
        return mvc.perform(put(endpoint + "/draft").header("Authorization", authorization)
                .contentType(MediaType.APPLICATION_JSON).content(draft));
    }

    private long nativeTask(long org, long person, String type, String number) {
        return sql.queryForObject("""
            insert into gorevler (organizasyon_id, atanan_kullanici_id, gorev_no, baslik, aciklama,
                gorev_turu, oncelik, crm_durumu, crm_version, son_senkronizasyon_tarihi)
            values (?, ?, ?, 'Yerel test', 'Salt okunur müşteri bildirimi', ?, 'orta', 'atandi', 0, now())
            returning id
            """, Long.class, org, person, number, type);
    }

    @ParameterizedTest
    @ValueSource(strings = {"ariza", "kontrol"})
    void companyAdminCanOnlyReadLegacyAssignments(String type) throws Exception {
        var admin = allow(MobileRole.COMPANY_ADMIN);
        long org = organizationOf(admin);
        var technician = createUserInOrganization(org, true, true, "FIELD_PERSONNEL");
        var external = allow(MobileRole.FIELD_PERSONNEL);
        var adminToken = bearer(login(admin, "admin-field-device"));
        var technicianToken = bearer(login(technician, "admin-test-technician-device"));
        var externalToken = bearer(login(external, "admin-test-external-device"));
        long own = nativeTask(org, admin.userId(), type, "ADMIN-OWN");
        long sameCompany = nativeTask(org, technician.userId(), type, "TECHNICIAN-OWN");
        long otherCompany = nativeTask(organizationOf(external), external.userId(), type, "EXTERNAL");
        long maintenance = nativeTask(org, admin.userId(), "bakim", "ADMIN-MAINTENANCE");
        long item = maintenanceItem(org, maintenanceList(org, sameCompany), "Son güvenlik kontrolü", false);
        sql.update("update kontrol_listesi_maddeleri set guvenlik_kontrolu = true where id = ?", item);

        mvc.perform(get("/api/tasks/field-operations").header("Authorization", adminToken))
                .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(1))
                .andExpect(jsonPath("$.items[0].id").value(own));
        mvc.perform(get("/api/tasks").header("Authorization", adminToken)).andExpect(status().isForbidden());
        mvc.perform(get("/api/tasks/field-operations").header("Authorization", technicianToken))
                .andExpect(status().isForbidden());
        mvc.perform(post("/api/tasks/field-operations/" + maintenance + "/start").header("Authorization", adminToken))
                .andExpect(status().isForbidden());
        mvc.perform(post("/api/tasks/" + maintenance + "/maintenance").header("Authorization", adminToken))
                .andExpect(status().isForbidden());
        for (long unassigned : new long[]{sameCompany, otherCompany}) {
            mvc.perform(get("/api/tasks/field-operations/" + unassigned).header("Authorization", adminToken))
                    .andExpect(status().isNotFound());
            mvc.perform(post("/api/tasks/field-operations/" + unassigned + "/start").header("Authorization", adminToken))
                    .andExpect(status().isForbidden());
        }

        mvc.perform(post("/api/tasks/field-operations/" + own + "/start").header("Authorization", adminToken))
                .andExpect(status().isForbidden());
        startMaintenance(sameCompany, technicianToken);
        startMaintenance(otherCompany, externalToken);
        var endpoint = "/api/tasks/" + own + "/fault-service";
        for (long unassigned : new long[]{sameCompany, otherCompany}) {
            var token = unassigned == sameCompany ? technicianToken : externalToken;
            var otherEndpoint = "/api/tasks/" + unassigned + "/fault-service";
            mvc.perform(post(otherEndpoint).header("Authorization", token)).andExpect(status().isOk());
            mvc.perform(get(otherEndpoint).header("Authorization", adminToken)).andExpect(status().isNotFound());
            faultSave(otherEndpoint, adminToken, "{\"version\":0,\"checks\":[],\"operations\":[]}")
                    .andExpect(status().isForbidden());
        }

        mvc.perform(post(endpoint).header("Authorization", adminToken)).andExpect(status().isForbidden());
        // Existing work remains readable even though the admin cannot start or edit it.
        sql.update("update gorevler set mobil_durumu='CALISILIYOR', baslama_tarihi=now() where id=?", own);
        sql.update("""
                insert into ariza_mudahale_formlari
                    (organizasyon_id, gorev_id, kullanici_id, baslangic_tarihi, crm_version, form_surumu)
                values (?, ?, ?, now(), 0, 1)
                """, org, own, admin.userId());
        mvc.perform(get("/api/tasks/"+own+"/attachments").header("Authorization",adminToken)).andExpect(status().isOk());
        mvc.perform(get("/api/tasks/"+maintenance+"/attachments").header("Authorization",adminToken)).andExpect(status().isForbidden());
        mvc.perform(get("/api/tasks/"+sameCompany+"/attachments").header("Authorization",adminToken)).andExpect(status().isNotFound());
        mvc.perform(get("/api/tasks/"+own+"/materials").header("Authorization",adminToken)).andExpect(status().isOk());
        mvc.perform(get("/api/tasks/"+maintenance+"/materials").header("Authorization",adminToken)).andExpect(status().isForbidden());
        mvc.perform(get("/api/tasks/"+sameCompany+"/materials").header("Authorization",adminToken)).andExpect(status().isNotFound());
        String choice="""
            {"requestId":"%s","version":0,"kind":"STATUS","used":true}
            """.formatted(java.util.UUID.randomUUID());
        material("/api/tasks/"+own+"/materials",adminToken,choice).andExpect(status().isForbidden());
        material("/api/tasks/"+sameCompany+"/materials",adminToken,choice).andExpect(status().isForbidden());
        material("/api/tasks/"+otherCompany+"/materials",adminToken,choice).andExpect(status().isForbidden());
        mvc.perform(get("/api/tasks/field-operations/" + own).header("Authorization", adminToken)).andExpect(status().isOk())
                .andExpect(jsonPath("$.action").value("NONE"));
        submit(own,adminToken,1).andExpect(status().isForbidden());
        String draft = """
            {"version":0,"checks":[{"itemId":%d,"result":"FAILED","explanation":"Kritik bulgu",
            "severity":"CRITICAL","intervention":"REQUIRED","blocksSafeUse":true}],
            "operations":["INSPECTION"],"initialState":"STOPPED","entrapment":"NONE","inspection":"Gözlem",
            "faultFound":true,"serviceEvaluation":"Arıza tespit edildi",
            "diagnosis":"UNKNOWN","diagnosisNotes":"İnceleme yapılmalı","interventionNotes":"Müdahale tamamlanamadı",
            "outcome":"UNRESOLVED","recommendation":"KEEP_OUT","followUp":true,"followUpReason":"SAFETY_REVIEW",
            "followUpNotes":"Takip gerekli","followUpPriority":"kritik","followUpDate":"2026-12-15"}
            """.formatted(item);
        faultSave(endpoint, adminToken, draft).andExpect(status().isForbidden());
        endpoint = "/api/tasks/" + sameCompany + "/fault-service";
        faultSave(endpoint, technicianToken, draft.replace("KEEP_OUT", "REOPEN")).andExpect(status().isBadRequest());
        faultSave(endpoint, technicianToken, draft).andExpect(status().isOk())
                .andExpect(jsonPath("$.draft.checks[0].result").value("FAILED"));
        mvc.perform(get(endpoint + "/readiness").header("Authorization", technicianToken))
                .andExpect(status().isOk()).andExpect(jsonPath("$.errors").isEmpty());
        declareReport(sameCompany,technicianToken);
        submit(sameCompany,technicianToken,1).andExpect(status().isOk()).andExpect(jsonPath("$.task.status").value("onay_bekliyor"));
        mvc.perform(get("/api/tasks/history").header("Authorization",technicianToken))
            .andExpect(jsonPath("$.items[0].id").value((int)sameCompany))
            .andExpect(jsonPath("$.counts.pending").value(1));
        long approval = sql.queryForObject("select id from onay_islemleri where gorev_id=?",Long.class,sameCompany);
        mvc.perform(post("/api/tasks/approvals/"+approval+"/approve").header("Authorization",technicianToken))
                .andExpect(status().isForbidden());
        faultSave(endpoint, technicianToken, draft.replace("\"version\":0", "\"version\":1")).andExpect(status().isConflict());
        assertEquals(technician.userId(), sql.queryForObject(
                "select kullanici_id from ariza_mudahale_formlari where gorev_id = ?", Long.class, sameCompany));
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
        return createUserInOrganization(organization, active, mobileAllowed, role);
    }

    private Identity createUserInOrganization(long organization, boolean active, boolean mobileAllowed, String role) {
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
