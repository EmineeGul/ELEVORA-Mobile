import 'draft_autosave.dart';
import '../core/storage/form_draft.dart';
import '../repositories/task_detail_repository.dart';
import '../core/errors/auth_failure.dart';
import '../models/fault_service_operation.dart';
import '../models/maintenance_operation.dart';
import '../repositories/fault_service_repository.dart';

class FaultServiceProvider extends DraftAutosave {
  FaultServiceProvider(this.taskId, this.repository)
      : super(taskId, repository is FormDraftRepository
            ? (repository as FormDraftRepository).localDraft(taskId, 'fault_service')
            : null);

  final int taskId;
  final FaultServiceRepository repository;
  FaultServiceOperation? data;
  @override
  final fields = <String, dynamic>{};
  final checks = <int, Map<String, dynamic>>{};

  Iterable<MaintenanceItem> get items =>
      data?.categories.expand((category) => category.items) ?? [];

  Future<void> load() async {
    if (disposed || loading || saving || dirty || local?.isCurrent() == false) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await waitForDraft();
      if (disposed || local?.isCurrent() == false) return;
      final value = await repository.openFaultService(taskId);
      if (disposed || dirty || local?.isCurrent() == false) return;
      if (value.task.item.task.id != taskId) throw AuthFailure.unexpected;
      final restored = value.editable
          ? await local?.read(value.draft['version'] as int)
          : null;
      if (!disposed && !dirty && local?.isCurrent() != false) {
        _use(value, restored);
      }
    } catch (failure) {
      _error(failure, 'İşlem formu yüklenemedi.');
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
    'checks': [for (final entry in checks.values) Map<String, dynamic>.of(entry)],
  };

  @override
  Future<void> sendDraft(Map<String, dynamic> body, int expectedVersion) async {
    final saved = await repository.saveFaultService(taskId, body);
    if (saved.task.item.task.id != taskId) throw AuthFailure.unexpected;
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
        taskId,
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
      return await repository.faultServiceReadiness(taskId);
    } catch (failure) {
      _error(failure, 'Rapor hazırlığı doğrulanamadı.');
      _notify();
      return null;
    }
  }

  void _use(FaultServiceOperation value, [Map<String, dynamic>? local]) {
    data = value;
    final draft = local ?? value.draft;
    fields
      ..clear()
      ..addAll(draft)
      ..remove('checks');
    checks
      ..clear()
      ..addEntries(
        (draft['checks'] as List).cast<Map<String, dynamic>>().map(
          (check) => MapEntry(check['itemId'] as int, Map.of(check)),
        ),
      );
    startAutosave({
      for (final entry in value.draft.entries)
        if (entry.key != 'checks') entry.key: entry.value,
      'checks': value.draft['checks'],
    }, restored: local != null);
  }

  void change(String key, Object? value) {
    if (saving || !editable || fields[key] == value) return;
    fields[key] = value;
    if (key == 'faultFound') fields['outcome'] = null;
    _edit();
  }

  void changeCheck(int id, String key, Object? value) {
    if (saving || !editable || checks[id]?[key] == value) return;
    final previous = checks[id];
    final current = key == 'result' && previous?[key] != value
        ? <String, dynamic>{'itemId': id}
        : (previous ?? <String, dynamic>{'itemId': id});
    current[key] = value;
    checks[id] = current;
    _edit();
  }

  void _edit() {
    if (!recommendations.contains(fields['recommendation'])) {
      fields['recommendation'] = null;
    }
    error = null;
    edited();
  }

  static bool text(Object? value) => value is String && value.trim().isNotEmpty;

  static bool resolved(Map<String, dynamic> check) =>
      check['intervention'] == 'RESOLVED' &&
      text(check['remediation']) &&
      check['retested'] == true;

  bool recorded(MaintenanceItem item) {
    final check = checks[item.id];
    if (check == null) return false;
    return switch (check['result']) {
      'PASSED' => true,
      'NOT_PERFORMED' => text(check['explanation']),
      'NOT_APPLICABLE' =>
        item.allowsNotApplicable &&
            (!item.required || text(check['explanation'])),
      'FAILED' =>
        text(check['explanation']) &&
            check['severity'] != null &&
            check['intervention'] != null &&
            (check['intervention'] != 'RESOLVED' || resolved(check)),
      _ => false,
    };
  }

  bool get needsFollowUp =>
      const {
        'TEMPORARY',
        'UNRESOLVED',
        'FURTHER_INSPECTION',
      }.contains(fields['outcome']) ||
      checks.values.any((check) => check['result'] == 'NOT_PERFORMED');

  Set<String> get recommendations {
    var release =
        items.isNotEmpty &&
        fields['entrapment'] == 'NONE' &&
        const {'FIXED', 'SERVICE_COMPLETED'}.contains(fields['outcome']);
    for (final item in items) {
      final check = checks[item.id];
      if (check?['result'] == 'FAILED' &&
          check?['severity'] == 'CRITICAL' &&
          !resolved(check!)) {
        return {'KEEP_OUT'};
      }
      if (item.safetyControl == null ||
          item.safetyControl == true && check?['result'] != 'PASSED') {
        release = false;
      }
      if (check?['result'] == 'NOT_PERFORMED' ||
          check?['result'] == 'FAILED' &&
              (!resolved(check!) || check['blocksSafeUse'] == null)) {
        release = false;
      }
    }
    return {if (release) 'REOPEN', 'KEEP_OUT', 'AUTHORIZED_REVIEW'};
  }

  Map<String, bool> get stages {
    final service = data?.service == true;
    final diagnosed =
        fields['diagnosis'] != null &&
        text(fields['diagnosisNotes']) &&
        (fields['diagnosis'] != 'CONFIRMED' ||
            fields['category'] != null &&
                fields['category'] != 'UNKNOWN' &&
                text(fields['component']) &&
                fields['severity'] != null);
    final complete =
        items.isNotEmpty &&
        items.every(
          (item) =>
              !item.required && !checks.containsKey(item.id) || recorded(item),
        );
    final unresolved = checks.values.any(
      (check) =>
          check['result'] == 'NOT_PERFORMED' ||
          check['result'] == 'FAILED' && !resolved(check),
    );
    final followUp =
        !(needsFollowUp || fields['followUp'] == true) ||
        fields['followUp'] == true &&
            fields['followUpReason'] != null &&
            text(fields['followUpNotes']) &&
            fields['followUpPriority'] != null &&
            fields['followUpDate'] != null;
    final result = {
      'İlk inceleme':
          fields['initialState'] != null &&
          fields['entrapment'] != null &&
          text(fields['inspection']),
      'Teşhis veya servis değerlendirmesi': service
          ? fields['faultFound'] != null &&
                text(fields['serviceEvaluation']) &&
                (fields['faultFound'] != true || diagnosed)
          : diagnosed,
      'Teknik müdahale': text(fields['interventionNotes']),
      'Son kontroller': complete,
      'Müdahale değerlendirmesi':
          fields['outcome'] != null &&
          recommendations.contains(fields['recommendation']) &&
          (fields['outcome'] != 'FIXED' ||
              text(fields['resolution']) && complete && !unresolved),
    };
    result['Rapor hazırlığı'] =
        followUp && result.values.every((value) => value);
    return result;
  }

  void _error(Object failure, String fallback) {
    if (disposed) return;
    sessionExpired = failure == AuthFailure.invalidCredentials;
    error = switch (failure) {
      AuthFailure.conflict =>
        'Taslak sürümü veya görev durumu değişti. Düzenlemeleriniz ekranda korunuyor.',
      AuthFailure.notFound ||
      AuthFailure.forbidden ||
      AuthFailure.timeout ||
      AuthFailure.connection => (failure as AuthFailure).message,
      _ => fallback,
    };
  }

  void _notify() {
    if (!disposed) notifyListeners();
  }
}
