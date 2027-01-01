package com.elevora.mobile.service.impl;

import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.security.TenantContext;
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

    public ElevatorQrServiceImpl(TenantContext tenant, MobileIdentityProvider identities,
                                 RestCrmAuthenticationClient client, TaskService tasks) {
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
                || device.elevatorId() <= 0 || tasks.customerDetail(device.customerId()).elevators().stream()
                .noneMatch(e -> e.elevatorId() == device.elevatorId())) {
            throw new AuthFailure(HttpStatus.NOT_FOUND);
        }
        return new Target(device.customerId(), device.elevatorId());
    }
}
