package com.elevora.mobile.unit;

import com.elevora.mobile.dto.request.MaintenanceDraft;
import com.elevora.mobile.dto.request.MaintenanceDraft.*;
import com.elevora.mobile.dto.response.MaintenanceOperation.Item;
import com.elevora.mobile.validation.MaintenanceRules;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class MaintenanceRulesTests {
    @Test
    void onlyMissingRequiredItemsPreventSubmissionAfterAssessment() {
        var draft = new MaintenanceDraft(0L, List.of(), Set.of(), null, null,
                Assessment.SUITABLE, false, null, null, null);
        var optional = new Item(1, "Ek kontrol", null, false, true);
        var required = new Item(2, "Kapı", null, true, true);
        assertTrue(MaintenanceRules.readiness(List.of(), Map.of(), draft).errors().isEmpty());
        assertTrue(MaintenanceRules.readiness(List.of(optional), Map.of(), draft).errors().isEmpty());
        assertEquals(List.of("Kapı değerlendirilmeli."),
                MaintenanceRules.readiness(List.of(optional, required), Map.of(), draft).errors());
    }

    @Test
    void unresolvedSafetyRiskOverridesNonBlockingFindings() {
        var low = finding(Severity.LOW, Intervention.REQUIRED, false, null, false);
        assertEquals(List.of(Assessment.FOLLOW_UP, Assessment.UNSAFE),
                MaintenanceRules.allowedAssessments(List.of(low)));
        var blocking = finding(Severity.LOW, Intervention.TEMPORARY, true, null, false);
        var unknown = finding(Severity.MEDIUM, Intervention.REQUIRED, null, null, false);
        assertEquals(List.of(Assessment.UNSAFE), MaintenanceRules.allowedAssessments(List.of(low, blocking)));
        assertEquals(List.of(Assessment.UNSAFE), MaintenanceRules.allowedAssessments(List.of(low, unknown)));
    }

    @Test
    void criticalResolutionNeedsExplanationAndRetest() {
        var noEvidence = finding(Severity.CRITICAL, Intervention.RESOLVED, true, " ", true);
        var noRetest = finding(Severity.CRITICAL, Intervention.RESOLVED, true, "Müdahale kaydı", false);
        var remedied = finding(Severity.CRITICAL, Intervention.RESOLVED, true, "Müdahale kaydı", true);
        assertEquals(List.of(Assessment.UNSAFE), MaintenanceRules.allowedAssessments(List.of(noEvidence)));
        assertEquals(List.of(Assessment.UNSAFE), MaintenanceRules.allowedAssessments(List.of(noRetest)));
        assertTrue(MaintenanceRules.allowedAssessments(List.of(remedied)).contains(Assessment.SUITABLE));
    }

    @Test
    void onlyPermittedExemptionsWithRequiredReasonsCount() {
        var required = new Item(1, "Zorunlu", null, true, true);
        var disallowed = new Item(1, "İzin yok", null, true, false);
        var optional = new Item(1, "İsteğe bağlı", null, false, true);
        var missingReason = new Answer(1, Result.NOT_APPLICABLE, " ", null, null, null, null, false);
        var reason = new Answer(1, Result.NOT_APPLICABLE, "Bu ekipmanda izlenmiyor", null, null, null, null, false);
        assertFalse(MaintenanceRules.counted(required, missingReason));
        assertFalse(MaintenanceRules.counted(disallowed, reason));
        assertTrue(MaintenanceRules.counted(required, reason));
        assertTrue(MaintenanceRules.counted(optional, missingReason));
    }

    private static Answer finding(Severity severity, Intervention intervention, Boolean blocks,
                                  String evidence, boolean retested) {
        return new Answer(1, Result.NONCONFORMING, "Saha bulgusu", severity, intervention, blocks, evidence, retested);
    }
}
