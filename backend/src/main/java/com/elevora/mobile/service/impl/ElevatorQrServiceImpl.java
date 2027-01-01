package com.elevora.mobile.service.impl;

import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.repository.MobileSessionRepository;
import java.time.Clock;
import com.elevora.mobile.service.ElevatorQrService;
import com.elevora.mobile.service.MobileIdentityProvider;
import com.elevora.mobile.service.TaskService;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

@Service
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class ElevatorQrServiceImpl implements ElevatorQrService {
    private final TenantContext tenant;
    private final MobileIdentityProvider identities;
    private final RestCrmAuthenticationClient client;
    private final TaskService tasks;
    private final MobileSessionRepository sessions;
    private final Clock clock;

    public ElevatorQrServiceImpl(TenantContext tenant, MobileIdentityProvider identities,
                                 RestCrmAuthenticationClient client, TaskService tasks,
                                 MobileSessionRepository sessions, Clock clock) {
        this.sessions = sessions;
        this.clock = clock;
        this.tenant = tenant;
        this.identities = identities;
        this.client = client;
        this.tasks = tasks;
    }

    @Override
    public Target resolve(String code) {
        if (code == null || !code.matches("ELEVORA:1:[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}")) {
            throw new AuthFailure(HttpStatus.BAD_REQUEST);
        }
        var principal = tenant.identity();
        if (principal.role() != MobileRole.FIELD_PERSONNEL) throw AuthFailure.forbidden();
        var identity = identities.currentAccess(principal.organizationId(), principal.userId());
        if (identity.role() != MobileRole.FIELD_PERSONNEL || identity.crmSessionVersion() == null
                || identity.crmPasswordVersion() == null) throw AuthFailure.forbidden();
        long org = identity.organization().crmId();
        long user = identity.user().crmId();
        var device = client.resolveQr(org, user, identity.crmSessionVersion(), identity.crmPasswordVersion(), code);
        if (device.organization() != org || device.person() != user || device.customerId() <= 0
                || device.elevatorId() <= 0 || device.activeTaskKeys() == null) {
            throw new AuthFailure(HttpStatus.NOT_FOUND);
        }
        var elevator = tasks.customerDetail(device.customerId()).elevators().stream()
                .filter(e -> e.elevatorId() == device.elevatorId()).findFirst()
                .orElseThrow(() -> new AuthFailure(HttpStatus.NOT_FOUND));
        var active = elevator.activeTasks().stream()
                .filter(t -> device.activeTaskKeys().contains(t.type() + ":" + t.number())).toList();
        if (active.isEmpty()) throw new AuthFailure(HttpStatus.NOT_FOUND);
        var history = elevator.archive().operations().stream()
                .filter(t -> "bakim".equals(t.type()) && device.maintenanceNumbers() != null
                        && device.maintenanceNumbers().contains(t.number()))
                .map(t -> new Maintenance(t.number(), t.completedAt())).toList();
        sessions.findByIdAndOrganizationIdAndUserId(principal.sessionId(), principal.organizationId(), principal.userId())
                .filter(s -> s.isActive(clock.instant())
                        && s.matchesVersions(identity.crmSessionVersion(), identity.crmPasswordVersion()))
                .orElseThrow(AuthFailure::unauthorized);
        return new Target(device.customerId(), device.elevatorId(), device.elevatorCode(),
                device.brand(), device.model(), device.serial(), device.capacity(), device.customerName(),
                device.address(), device.customerAddress(), active, history);
    }
}
