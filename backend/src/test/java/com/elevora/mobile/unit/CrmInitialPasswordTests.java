package com.elevora.mobile.unit;

import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.service.CrmAuthenticationClient;
import com.elevora.mobile.service.impl.CrmIdentityMappingService;
import com.elevora.mobile.service.impl.CrmMobileIdentityProvider;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class CrmInitialPasswordTests {
    @Test
    void mapsOnlyAfterCrmAcceptsTheChange() {
        var client = mock(CrmAuthenticationClient.class);
        var mapping = mock(CrmIdentityMappingService.class);
        var provider = new CrmMobileIdentityProvider(client, mapping, null, null, null);
        var email = "field@example.test";
        when(client.authenticate(email, "temporary"))
                .thenThrow(new AuthFailure(HttpStatus.PRECONDITION_REQUIRED));
        var pending = assertThrows(AuthFailure.class, () -> provider.authenticate(email, "temporary"));
        assertEquals(428, pending.status().value());
        when(client.changeInitialPassword(email, "temporary", "new", "different"))
                .thenThrow(new AuthFailure(HttpStatus.valueOf(422)));
        assertThrows(AuthFailure.class,
                () -> provider.changeInitialPassword(email, "temporary", "new", "different"));
        verifyNoInteractions(mapping);
        var identity = new CrmAuthenticationClient.Identity(3L, 9L, "Company", "Europe/Istanbul",
                "Field", "User", email, true, true, true, "FIELD_PERSONNEL", 1L);
        when(client.changeInitialPassword(email, "temporary", "new", "new")).thenReturn(identity);
        provider.changeInitialPassword(email, "temporary", "new", "new");
        verify(mapping).mapLogin(identity);
    }
}
