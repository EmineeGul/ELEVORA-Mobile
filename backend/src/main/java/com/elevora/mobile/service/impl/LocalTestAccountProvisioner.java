package com.elevora.mobile.service.impl;

import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.repository.LocalTestAccountRepository;
import java.nio.CharBuffer;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("local-provision")
public class LocalTestAccountProvisioner {
    private final LocalTestAccountRepository accounts;
    private final PasswordEncoder passwords;

    public LocalTestAccountProvisioner(LocalTestAccountRepository accounts, PasswordEncoder passwords) {
        this.accounts = accounts;
        this.passwords = passwords;
    }

    @Transactional
    public void provision(char[] adminPassword, char[] fieldPassword) {
        long organizationId = accounts.organization("CRM JWT Test Organization");
        create(organizationId, "jwt-test@crm.example.invalid", "ELEVORA", "Test Yöneticisi",
                null, MobileRole.COMPANY_ADMIN, adminPassword);
        create(organizationId, "aycrmjwttestorganization@gmail.com", "Ahmet", "Yılmaz",
                "Saha Teknisyeni", MobileRole.FIELD_PERSONNEL, fieldPassword);
    }

    private void create(long organizationId, String email, String firstName, String lastName,
                        String title, MobileRole role, char[] password) {
        if (!accounts.hasAccount(organizationId, email, role)) {
            accounts.createAccount(organizationId, email, firstName, lastName, title,
                    passwords.encode(CharBuffer.wrap(password)), role);
        }
    }
}
