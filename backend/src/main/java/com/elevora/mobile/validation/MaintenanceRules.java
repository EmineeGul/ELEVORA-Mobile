package com.elevora.mobile.validation;

import com.elevora.mobile.dto.request.MaintenanceDraft;
import com.elevora.mobile.dto.request.MaintenanceDraft.*;
import com.elevora.mobile.dto.response.MaintenanceOperation.Item;
import com.elevora.mobile.dto.response.MaintenanceOperation.Readiness;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public final class MaintenanceRules {
    private MaintenanceRules() {}

    public static boolean blank(String text) {
        return text == null || text.isBlank();
    }

    public static boolean resolved(Answer answer) {
        return answer.intervention() == Intervention.RESOLVED
                && (answer.severity() != Severity.CRITICAL || !blank(answer.resolution()) && Boolean.TRUE.equals(answer.retested()));
    }

    public static List<Assessment> allowedAssessments(Iterable<Answer> answers) {
        boolean pending = false;
        for (var answer : answers) {
            if (answer.result() != Result.NONCONFORMING || resolved(answer)) continue;
            if (answer.severity() == Severity.CRITICAL || !Boolean.FALSE.equals(answer.blocksSafeUse())) {
                return List.of(Assessment.UNSAFE);
            }
            pending = true;
        }
        return pending ? List.of(Assessment.FOLLOW_UP, Assessment.UNSAFE) : List.of(Assessment.values());
    }

    public static boolean counted(Item item, Answer answer) {
        return answer != null && (answer.result() != Result.NOT_APPLICABLE
                || item.allowsNotApplicable() && (!item.required() || !blank(answer.explanation())));
    }

    public static Readiness readiness(List<Item> items, Map<Long, Answer> answers, MaintenanceDraft draft) {
        var errors = new ArrayList<String>();
        if (items.isEmpty()) errors.add("Bu bakım görevine henüz kontrol listesi atanmamıştır.");
        for (var item : items) {
            var answer = answers.get(item.id());
            if (item.required() && !counted(item, answer)) {
                errors.add(item.title() + (answer == null ? " değerlendirilmeli." : " için uygulanamaz gerekçesi girilmeli."));
            }
            if (answer != null && answer.result() == Result.NONCONFORMING
                    && (blank(answer.explanation()) || answer.severity() == null || answer.intervention() == null
                        || answer.intervention() != Intervention.RESOLVED && answer.severity() != Severity.CRITICAL
                           && answer.blocksSafeUse() == null
                        || answer.intervention() == Intervention.RESOLVED && !resolved(answer))) {
                errors.add(item.title() + " için uygunsuzluk bilgileri tamamlanmalı.");
            }
        }
        var allowed = allowedAssessments(answers.values());
        if (draft.assessment() == null) errors.add("Genel bakım değerlendirmesi seçilmeli.");
        else if (!allowed.contains(draft.assessment())) errors.add("Genel değerlendirme uygunsuzluklarla çelişiyor.");
        if (Boolean.TRUE.equals(draft.followUp()) && (blank(draft.followUpNotes()) || draft.followUpPriority() == null
                || draft.followUpDate() == null)) errors.add("Ek müdahale açıklaması, önceliği ve tarihi girilmeli.");
        return new Readiness(List.copyOf(errors), allowed);
    }
}
