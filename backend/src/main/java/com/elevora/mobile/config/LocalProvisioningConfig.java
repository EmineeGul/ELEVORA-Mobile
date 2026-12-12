package com.elevora.mobile.config;

import com.elevora.mobile.service.impl.LocalTestAccountProvisioner;
import java.io.Console;
import java.nio.CharBuffer;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.*;
import org.springframework.core.env.Environment;

@Configuration(proxyBeanMethods = false)
@Profile("local-provision")
public class LocalProvisioningConfig {
    @Bean
    ApplicationRunner localTestAccounts(LocalTestAccountProvisioner accounts, Environment environment) {
        return args -> {
            String url = environment.getRequiredProperty("spring.datasource.url");
            if (!url.matches("jdbc:postgresql://(?:localhost|127\\.0\\.0\\.1):5432/elevora_mobile_db")) {
                throw new IllegalStateException("Use the local ELEVORA Mobile development database");
            }
            Console console = System.console();
            if (console == null) {
                throw new IllegalStateException("Run provisioning directly in an interactive terminal");
            }
            char[] admin = null;
            char[] field = null;
            try {
                admin = confirmedPassword(console, "COMPANY_ADMIN");
                field = confirmedPassword(console, "FIELD_PERSONNEL");
                accounts.provision(admin, field);
                console.printf("Local test accounts are ready.%n");
            } finally {
                if (admin != null) Arrays.fill(admin, '\0');
                if (field != null) Arrays.fill(field, '\0');
            }
        };
    }

    private static char[] confirmedPassword(Console console, String role) {
        char[] password = console.readPassword("%s password: ", role);
        char[] confirmation = null;
        boolean accepted = false;
        try {
            validate(password);
            confirmation = console.readPassword("Confirm %s password: ", role);
            if (!Arrays.equals(password, confirmation)) {
                throw new IllegalArgumentException("The password confirmation does not match");
            }
            accepted = true;
            return password;
        } finally {
            if (confirmation != null) Arrays.fill(confirmation, '\0');
            if (!accepted && password != null) Arrays.fill(password, '\0');
        }
    }

    private static void validate(char[] password) {
        if (password == null || password.length < 8
                || StandardCharsets.UTF_8.encode(CharBuffer.wrap(password)).remaining() > 72) {
            throw new IllegalArgumentException("Use at least 8 characters and at most 72 UTF-8 bytes");
        }
    }
}
