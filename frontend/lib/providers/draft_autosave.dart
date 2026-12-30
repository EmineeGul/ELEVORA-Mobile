import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../core/storage/form_draft.dart';

abstract class DraftAutosave extends ChangeNotifier {
  DraftAutosave(this.draftTaskId, this.local);

  final int draftTaskId;
  final FormDraft? local;
  static final _requests = <Object, Future<bool>>{};
  Object get _requestKey => local?.scope ?? draftTaskId;
  Timer? _timer;
  bool disposed = false;
  bool loading = false;
  bool saving = false;
  bool autosaving = false;
  bool leaving = false;
  bool dirty = false;
  bool sessionExpired = false;
  String? error;
  String? _confirmed;
  int _revision = 0;
  bool _blocked = false;
  bool _retry = true;

  bool get editable;
  Map<String, dynamic> get fields;
  Map<String, dynamic> snapshot();
  Future<void> sendDraft(Map<String, dynamic> body, int expectedVersion);
  void saveError(Object failure);

  bool get _current => !disposed && !sessionExpired && local?.isCurrent() != false;

  void startAutosave(Map<String, dynamic> serverDraft, {required bool restored}) {
    _timer?.cancel();
    _blocked = false;
    _retry = true;
    _confirmed = jsonEncode(restored ? serverDraft : snapshot());
    dirty = restored && jsonEncode(snapshot()) != _confirmed;
    if (!editable) return;
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_current && dirty && _retry && !_blocked && !leaving && !saving && !loading &&
          !_requests.containsKey(_requestKey)) {
        unawaited(_start(automatic: true));
      }
    });
  }

  void edited() {
    _revision++;
    dirty = true;
    _retry = true;
    if (local != null) unawaited(_persist());
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      await local?.persist(snapshot());
    } catch (_) {
      if (disposed || !dirty) return;
      error = 'Yerel taslak kaydedilemedi. Formu kapatmadan önce kaydedin.';
      notifyListeners();
    }
  }

  Future<void> waitForDraft() async {
    await _requests[_requestKey];
  }

  Future<bool> save() async {
    final active = _requests[_requestKey];
    if (active != null && !await active) return false;
    if (!_current || loading || saving || !editable) return false;
    if (_blocked) {
      error = 'Görev erişimi veya sürümü değişti. Güncel kaydı kontrol edin.';
      notifyListeners();
      return false;
    }
    if (!dirty) return true;
    return _start(automatic: false);
  }

  Future<bool> _start({required bool automatic}) {
    return _requests.putIfAbsent(_requestKey, () {
      return Future<bool>.microtask(() => _write(automatic)).whenComplete(() {
        _requests.remove(_requestKey);
      });
    });
  }

  Future<bool> _write(bool automatic) async {
    if (!_current || !editable || loading || saving) return false;
    autosaving = automatic;
    saving = !automatic;
    error = null;
    final revision = _revision;
    notifyListeners();
    try {
      final body = snapshot();
      final version = body['version'] as int;
      if (jsonEncode(body) != _confirmed) {
        await sendDraft(body, version + 1);
        if (local?.isCurrent() == false) return false;
        fields['version'] = version + 1;
        body['version'] = version + 1;
        _confirmed = jsonEncode(body);
      }
      dirty = revision != _revision;
      // Move edits made during the request to the confirmed version first.
      if (dirty) await local?.persist(snapshot());
      try {
        await local?.acknowledge(version);
      } catch (_) {
        error = 'Sunucu kaydı tamamlandı ancak yerel kopya temizlenemedi.';
      }
      return _current;
    } catch (failure) {
      _blocked = failure == AuthFailure.conflict ||
          failure == AuthFailure.forbidden || failure == AuthFailure.notFound;
      _retry = revision != _revision ||
          failure == AuthFailure.connection || failure == AuthFailure.timeout;
      saveError(failure);
      return false;
    } finally {
      saving = false;
      autosaving = false;
      if (!disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
