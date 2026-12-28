package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.CrmAssignmentReference;
import com.elevora.mobile.dto.response.CrmAssignment;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.repository.CrmAssignmentRepository;
import com.elevora.mobile.security.TenantContext;
import java.util.List;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.*;

class CrmAssignmentEligibilityTests {
    @Test
    void ineligibleDeliveryCannotCreateOrReplaceAnAssignment() {
        var client = mock(RestCrmAuthenticationClient.class);
        var mapping = mock(CrmIdentityMappingService.class);
        var tasks = mock(CrmAssignmentRepository.class);
        var service = new CrmAssignmentServiceImpl(client, mapping, tasks, mock(TenantContext.class));
        var ref = new CrmAssignmentReference(10, 20, 30);
        when(client.assignment(ref)).thenReturn(new CrmAssignment(10, 20, 30, 2, true,
                null, null, "QA", "Task", "ariza", "orta", null, null, null, 42L,
                List.of(), false, null, false));

        assertThrows(AuthFailure.class, () -> service.receive(ref));
        verify(tasks).lock(20);
        verifyNoMoreInteractions(tasks);
        verifyNoInteractions(mapping);
        verify(client).assignment(ref);
        verifyNoMoreInteractions(client);
    }
}
