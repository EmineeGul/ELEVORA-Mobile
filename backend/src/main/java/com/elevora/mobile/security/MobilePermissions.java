package com.elevora.mobile.security;

import com.elevora.mobile.enums.MobileRole;
import java.util.List;
import org.springframework.security.core.authority.SimpleGrantedAuthority;

public final class MobilePermissions {
    public static final String FIELD_WORK = "FIELD_WORK";
    public static final String COMPANY_MANAGEMENT = "COMPANY_MANAGEMENT";

    private MobilePermissions() {}

    public static List<SimpleGrantedAuthority> authorities(MobileRole role) {
        var mobileRole = new SimpleGrantedAuthority("ROLE_" + role.name());
        var field = new SimpleGrantedAuthority(FIELD_WORK);
        return switch (role) {
            case COMPANY_ADMIN -> List.of(mobileRole, field, new SimpleGrantedAuthority(COMPANY_MANAGEMENT));
            case FIELD_PERSONNEL -> List.of(mobileRole, field);
        };
    }
}
