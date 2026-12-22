import 'dart:async';
import '../core/storage/form_draft.dart';
import '../repositories/task_detail_repository.dart';
import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../models/fault_service_operation.dart';
import '../models/maintenance_operation.dart';
import '../repositories/fault_service_repository.dart';

class FaultServiceProvider extends ChangeNotifier {
  FaultServiceProvider(this.taskId, this.repository)
      : _draft = repository is FormDraftRepository
            ? (repository as FormDraftRepository).localDraft(taskId, 'fault_service')
            : null;

  final FormDraft? _draft;

  final int taskId;
  final FaultServiceRepository repository;
  FaultServiceOperation? data;
  final fields = <String, dynamic>{};
  final checks = <int, Map<String, dynamic>>{};
  bool loading = false;
  bool saving = false;
  bool dirty = false;
  bool sessionExpired = false;
  bool _disposed = false;
  String? error;

  Iterable<MaintenanceItem> get items =>
      data?.categories.expand((category) => category.items) ?? [];

  Future<void> load() async {
    if (loading || saving || dirty || _draft?.isCurrent() == false) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final value = await repository.openFaultService(taskId);
      if (_disposed || dirty || _draft?.isCurrent() == false) return;
      if (value.task.item.task.id != taskId) throw AuthFailure.unexpected;
      final local = value.editable
          ? await _draft?.read(value.draft['version'] as int)
          : null;
      if (!_disposed && !dirty && _draft?.isCurrent() != false) {
        _use(value, local);
      }
    } catch (failure) {
      _error(failure, 'İşlem formu yüklenemedi.');
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<bool> save() async {
    if (loading || saving || data?.editable != true || _draft?.isCurrent() == false) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      final version = fields['version'];
      final value = await repository.saveFaultService(taskId, {
        ...fields,
        'checks': checks.values.toList(),
      });
      if (value.task.item.task.id != taskId) throw AuthFailure.unexpected;
      if (_draft != null && version is int) {
        if (value.draft['version'] != version + 1) throw AuthFailure.conflict;
        try {
          await _draft.acknowledge(version);
        } catch (_) {
          error = 'Sunucu kaydı tamamlandı ancak yerel kopya temizlenemedi.';
        }
      }
      if (_disposed || _draft?.isCurrent() == false) return false;
      _use(value);
      return true;
    } catch (failure) {
      _error(
        failure,
        'Taslak kaydedilemedi. Kontrol ve güvenlik bilgilerini gözden geçirin.',
      );
      return false;
    } finally {
      saving = false;
      _notify();
    }
  }

  Future<bool> submit() async {
    if (_draft?.isCurrent() == false) return false;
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
    if (!_disposed && !sessionExpired) {
      final message = error;
      await load();
      if (data?.task.item.task.status == 'onay_bekliyor') return true;
      error ??= message;
      _notify();
    }
    return false;
  }

  Future<List<String>?> verify() async {
    if (_draft?.isCurrent() == false) return null;
    if (dirty && !await save() || _disposed) return null;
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
    dirty = local != null;
  }

  void change(String key, Object? value) {
    if (saving || data?.editable != true) return;
    fields[key] = value;
    if (key == 'faultFound') fields['outcome'] = null;
    _edit();
  }

  void changeCheck(int id, String key, Object? value) {
    if (saving || data?.editable != true) return;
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
    dirty = true;
    unawaited(_persist());
    _notify();
  }

  Future<void> _persist() async {
    try {
      await _draft?.persist({...fields, 'checks': checks.values.toList()});
    } catch (_) {
      if (_disposed || !dirty) return;
      error = 'Yerel taslak kaydedilemedi. Formu kapatmadan önce kaydedin.';
      _notify();
    }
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
    if (_disposed) return;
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
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
