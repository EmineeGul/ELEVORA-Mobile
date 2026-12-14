package com.elevora.mobile.validation;

import com.elevora.mobile.dto.request.FaultServiceDraft;
import com.elevora.mobile.dto.request.FaultServiceDraft.*;
import com.elevora.mobile.dto.request.MaintenanceDraft.Intervention;
import com.elevora.mobile.dto.request.MaintenanceDraft.Severity;
import com.elevora.mobile.dto.response.FaultServiceOperation.Readiness;
import com.elevora.mobile.dto.response.MaintenanceOperation.Item;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public final class FaultServiceRules {
    private FaultServiceRules() {}

    private static boolean text(String value) {
        return value != null && !value.isBlank();
    }

    public static boolean resolved(Check check) {
        return check.intervention() == Intervention.RESOLVED && text(check.remediation())
                && Boolean.TRUE.equals(check.retested());
    }

    public static boolean recorded(Item item, Check check) {
        if (check == null) return false;
        return switch (check.result()) {
            case PASSED -> true;
            case NOT_PERFORMED -> text(check.explanation());
            case NOT_APPLICABLE -> item.allowsNotApplicable() && (!item.required() || text(check.explanation()));
            case FAILED -> text(check.explanation()) && check.severity() != null && check.intervention() != null
                    && (check.intervention() != Intervention.RESOLVED || resolved(check));
        };
    }

    public static boolean requiresFollowUp(FaultServiceDraft draft) {
        return draft.outcome() == Outcome.TEMPORARY || draft.outcome() == Outcome.UNRESOLVED
                || draft.outcome() == Outcome.FURTHER_INSPECTION
                || draft.checks().stream().anyMatch(check -> check.result() == Result.NOT_PERFORMED);
    }

    public static List<Recommendation> recommendations(List<Item> items, Map<Long, Check> checks,
                                                       FaultServiceDraft draft) {
        boolean release = !items.isEmpty() && draft.entrapment() == Entrapment.NONE
                && (draft.outcome() == Outcome.FIXED || draft.outcome() == Outcome.SERVICE_COMPLETED);
        for (var item : items) {
            var check = checks.get(item.id());
            if (check != null && check.result() == Result.FAILED && check.severity() == Severity.CRITICAL
                    && !resolved(check)) return List.of(Recommendation.KEEP_OUT);
            if (item.safetyControl() == null || Boolean.TRUE.equals(item.safetyControl())
                    && (check == null || check.result() != Result.PASSED)) release = false;
            if (check != null && (check.result() == Result.NOT_PERFORMED
                    || check.result() == Result.FAILED && (!resolved(check) || check.blocksSafeUse() == null))) {
                release = false;
            }
        }
        return release ? List.of(Recommendation.values())
                : List.of(Recommendation.KEEP_OUT, Recommendation.AUTHORIZED_REVIEW);
    }

    public static boolean canReplace(Check previous, Check next) {
        if (previous.result() != Result.FAILED || resolved(previous)) return true;
        if (previous.severity() != Severity.CRITICAL && !Boolean.TRUE.equals(previous.blocksSafeUse())) return true;
        if (next.result() != Result.FAILED) return false;
        return (previous.severity() != Severity.CRITICAL || next.severity() == Severity.CRITICAL)
                && (!Boolean.TRUE.equals(previous.blocksSafeUse()) || Boolean.TRUE.equals(next.blocksSafeUse())
                    || resolved(next));
    }

    public static Readiness evaluate(boolean service, List<Item> items, Map<Long, Check> checks,
                                     FaultServiceDraft draft) {
        var stages = new LinkedHashMap<String, Boolean>();
        var errors = new ArrayList<String>();
        stage(stages, errors, "inspection", draft.initialState() != null && draft.entrapment() != null
                && text(draft.inspection()), "İlk inceleme bilgilerini tamamlayın.");
        boolean diagnosed = draft.diagnosis() != null && text(draft.diagnosisNotes())
                && (draft.diagnosis() != Diagnosis.CONFIRMED
                    || draft.category() != null && draft.category() != Category.UNKNOWN && text(draft.component())
                        && draft.severity() != null);
        stage(stages, errors, "diagnosis", service
                ? draft.faultFound() != null && text(draft.serviceEvaluation()) && (!draft.faultFound() || diagnosed)
                : diagnosed, "Teşhis veya servis değerlendirmesini tamamlayın.");
        stage(stages, errors, "intervention", text(draft.interventionNotes()),
                "Müdahale veya müdahale yapılamama açıklamasını girin.");
        long recorded = 0;
        long passed = 0;
        boolean requiredComplete = !items.isEmpty();
        boolean unresolved = false;
        if (items.isEmpty()) errors.add("Göreve henüz kontrol listesi atanmamıştır.");
        for (var item : items) {
            var check = checks.get(item.id());
            if (recorded(item, check)) recorded++;
            else if (item.required() || check != null) {
                requiredComplete = false;
                errors.add(item.title() + " kontrolünü ve gerekli gerekçeleri tamamlayın.");
            }
            if (check == null) continue;
            if (check.result() == Result.PASSED) passed++;
            if (check.result() == Result.NOT_PERFORMED || check.result() == Result.FAILED && !resolved(check)) {
                unresolved = true;
            }
        }
        stages.put("checks", requiredComplete);
        var allowed = recommendations(items, checks, draft);
        boolean result = draft.outcome() != null && draft.recommendation() != null && allowed.contains(draft.recommendation())
                && (draft.outcome() != Outcome.FIXED || text(draft.resolution()) && requiredComplete && !unresolved)
                && (draft.outcome() != Outcome.SERVICE_COMPLETED || service && Boolean.FALSE.equals(draft.faultFound()));
        stage(stages, errors, "assessment", result, "Müdahale sonucunu ve geçerli kullanım önerisini tamamlayın.");
        if ((requiresFollowUp(draft) || Boolean.TRUE.equals(draft.followUp()))
                && (!Boolean.TRUE.equals(draft.followUp()) || draft.followUpReason() == null
                    || !text(draft.followUpNotes()) || draft.followUpPriority() == null || draft.followUpDate() == null)) {
            errors.add("Takip nedeni, açıklaması, önceliği ve önerilen tarihi girin.");
        }
        stages.put("report", errors.isEmpty());
        long complete = stages.values().stream().filter(Boolean::booleanValue).count();
        return new Readiness(stages, List.copyOf(errors), allowed, (int) Math.round(100.0 * complete / 6), passed, recorded);
    }

    private static void stage(Map<String, Boolean> stages, List<String> errors, String stage,
                              boolean complete, String message) {
        stages.put(stage, complete);
        if (!complete) errors.add(message);
    }
}
