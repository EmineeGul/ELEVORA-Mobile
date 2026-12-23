import 'draft_autosave.dart';
import '../core/storage/form_draft.dart';
import '../repositories/task_detail_repository.dart';
import '../core/errors/auth_failure.dart';
import '../models/maintenance_operation.dart';
import '../repositories/maintenance_repository.dart';

class MaintenanceProvider extends DraftAutosave {
  MaintenanceProvider(this.id, this.repository)
      : super(id, repository is FormDraftRepository
            ? (repository as FormDraftRepository).localDraft(id, 'maintenance')
            : null);

  final int id;
  final MaintenanceRepository repository;
  MaintenanceOperation? data;
  @override
  var fields = <String, dynamic>{};
  var answers = <int, Map<String, dynamic>>{};
  Iterable<MaintenanceItem> get items =>
      data?.categories.expand((category) => category.items) ?? [];

  String? result(int id) => answers[id]?['result'] as String?;

  bool canChangeResult(int id) {
    final current = answers[id];
    if (current == null || current['result'] != 'NONCONFORMING') return true;
    final saved =
        (data?.draft['answers'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return !saved.any(
      (answer) =>
          answer['itemId'] == id &&
          answer['result'] == 'NONCONFORMING' &&
          !resolved(answer),
    );
  }

  Future<void> load() async {
    if (disposed || loading || saving || dirty || local?.isCurrent() == false) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await waitForDraft();
      if (disposed || local?.isCurrent() == false) return;
      final operation = await repository.openMaintenance(id);
      if (disposed || dirty || local?.isCurrent() == false) return;
      if (operation.task.item.task.id != id) throw AuthFailure.unexpected;
      final restored = operation.editable
          ? await local?.read(operation.draft['version'] as int)
          : null;
      if (!disposed && !dirty && local?.isCurrent() != false) {
        _use(operation, restored);
      }
    } catch (failure) {
      _error(failure, 'Bakım formu yüklenemedi.');
    } finally {
      loading = false;
      _notify();
    }
  }

  @override
  bool get editable => data?.editable == true && data?.task.paused != true;

  @override
  Map<String, dynamic> snapshot() => {
    ...fields,
    'answers': [for (final entry in answers.values) Map<String, dynamic>.of(entry)],
  };

  @override
  Future<void> sendDraft(Map<String, dynamic> body, int expectedVersion) async {
    final saved = await repository.saveMaintenance(id, {
      for (final entry in body.entries)
        if (entry.value != null) entry.key: entry.value as Object,
    });
    if (saved.task.item.task.id != id) throw AuthFailure.unexpected;
    if (saved.draft['version'] != expectedVersion) throw AuthFailure.conflict;
    if (!disposed && local?.isCurrent() != false) data = saved;
  }

  @override
  void saveError(Object failure) => _error(failure, 'Taslak kaydedilemedi. Değişikliklerinizi kontrol edin.');

  Future<bool> submit() async {
    if ((dirty || autosaving) && !await save()) return false;
    if (disposed || sessionExpired) return false;
    if (local?.isCurrent() == false) return false;
    final workflow = repository;
    if (workflow is! TaskWorkflow ||
        dirty ||
        saving ||
        data?.editable != true) {
      return false;
    }
    saving = true;
    _notify();
    try {
      final result = await (workflow as TaskWorkflow).transition(
        id,
        'submit',
        version: fields['version'] as int,
      );
      return result.item.task.status == 'onay_bekliyor';
    } catch (failure) {
      _error(failure, 'Gönderim doğrulanamadı. Görev durumunu kontrol edin.');
    } finally {
      saving = false;
      _notify();
    }
    if (!disposed && !sessionExpired) {
      final message = error;
      await load();
      if (data?.task.item.task.status == 'onay_bekliyor') return true;
      error ??= message;
      _notify();
    }
    return false;
  }

  Future<List<String>?> verify() async {
    if (local?.isCurrent() == false) return null;
    if ((dirty || autosaving) && !await save()) return null;
    if (dirty || disposed || sessionExpired) return null;
    try {
      return await repository.maintenanceReadiness(id);
    } catch (failure) {
      _error(failure, 'İşlem özeti için doğrulama yapılamadı.');
      _notify();
      return null;
    }
  }

  void _use(MaintenanceOperation operation, [Map<String, dynamic>? local]) {
    data = operation;
    fields = Map.of(local ?? operation.draft);
    answers = {
      for (final answer
          in (fields['answers'] as List).cast<Map<String, dynamic>>())
        answer['itemId'] as int: Map.of(answer),
    };
    startAutosave(operation.draft, restored: local != null);
  }

  void setField(String key, Object? value) {
    if (saving || !editable || fields[key] == value) return;
    fields[key] = value;
    _edited();
  }

  void setAnswer(int id, String key, Object? value) {
    if (saving || !editable || answers[id]?[key] == value) return;
    final previous = answers[id];
    final answer = key == 'result' && previous?[key] != value
        ? <String, dynamic>{'itemId': id}
        : (previous ?? <String, dynamic>{'itemId': id});
    answer[key] = value;
    answers[id] = answer;
    _edited();
  }

  void _edited() {
    error = null;
    if (fields['assessment'] != null &&
        !allowedAssessments.contains(fields['assessment'])) {
      fields['assessment'] = null;
    }
    edited();
  }

  bool counted(MaintenanceItem item) {
    final answer = answers[item.id];
    return answer != null &&
        (answer['result'] != 'NOT_APPLICABLE' ||
            item.allowsNotApplicable &&
                (!item.required || _hasText(answer['explanation'])));
  }

  static bool _hasText(Object? value) =>
      value is String && value.trim().isNotEmpty;

  static bool resolved(Map<String, dynamic> answer) =>
      answer['intervention'] == 'RESOLVED' &&
      (answer['severity'] != 'CRITICAL' ||
          _hasText(answer['resolution']) && answer['retested'] == true);

  Set<String> get allowedAssessments {
    var pending = false;
    for (final item in items) {
      final answer = answers[item.id];
      if (answer == null ||
          answer['result'] != 'NONCONFORMING' ||
          resolved(answer)) {
        continue;
      }
      if (answer['severity'] == 'CRITICAL' ||
          answer['blocksSafeUse'] != false) {
        return {'UNSAFE'};
      }
      pending = true;
    }
    return {if (!pending) 'SUITABLE', 'FOLLOW_UP', 'UNSAFE'};
  }

  List<String> get readinessIssues {
    final issues = <String>[];
    if (items.isEmpty) {
      issues.add('Bu bakım görevine henüz kontrol listesi atanmamıştır.');
    }
    for (final item in items) {
      final answer = answers[item.id];
      if (item.required && !counted(item)) {
        issues.add(
          answer == null
              ? '${item.title} değerlendirilmeli.'
              : '${item.title} için uygulanamaz gerekçesi girilmeli.',
        );
      }
      if (answer == null || answer['result'] != 'NONCONFORMING') continue;
      if (!_hasText(answer['explanation']) ||
          answer['severity'] == null ||
          answer['intervention'] == null ||
          answer['intervention'] == 'RESOLVED' && !resolved(answer) ||
          answer['intervention'] != 'RESOLVED' &&
              answer['severity'] != 'CRITICAL' &&
              answer['blocksSafeUse'] == null) {
        issues.add('${item.title} için uygunsuzluk bilgileri tamamlanmalı.');
      }
    }
    if (!allowedAssessments.contains(fields['assessment'])) {
      issues.add('Genel bakım değerlendirmesi seçilmeli.');
    }
    if (fields['followUp'] == true &&
        (!_hasText(fields['followUpNotes']) ||
            fields['followUpPriority'] == null ||
            fields['followUpDate'] == null)) {
      issues.add('Ek müdahale açıklaması, önceliği ve tarihi girilmeli.');
    }
    return issues;
  }

  bool get canVerify => readinessIssues.isEmpty;

  void _error(Object failure, String fallback) {
    if (disposed) return;
    sessionExpired = failure == AuthFailure.invalidCredentials;
    error = switch (failure) {
      AuthFailure.conflict =>
        'Bakım kaydı veya görev durumu değişti. Düzenlemelerinizi kontrol edin.',
      AuthFailure.forbidden ||
      AuthFailure.notFound ||
      AuthFailure.connection ||
      AuthFailure.timeout => (failure as AuthFailure).message,
      _ => fallback,
    };
  }

  void _notify() {
    if (!disposed) notifyListeners();
  }
}
