import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../core/storage/photo_quality.dart';
import '../models/auth_models.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;
  bool _disposed = false;
  bool _busy = false;
  AuthProfile? _profile;
  AuthFailure? _failure;
  int _sessionVersion = 0;
  bool _profileLoaded = false;
  bool _profileLoading = false;
  AuthFailure? _profileFailure;

  bool get busy => _busy;
  AuthProfile? get profile => _profile;
  int get sessionVersion => _sessionVersion;
  AuthFailure? get failure => _failure;
  bool get profileLoading => _profileLoading;
  AuthFailure? get profileFailure => _profileFailure;

  DateTime? _profileUpdatedAt;
  DateTime? get profileUpdatedAt => _profileUpdatedAt;
  Map<String, String> _deviceStatus = const {};
  Map<String, String> get deviceStatus => _deviceStatus;
  bool _readingDevice = false;
  bool get readingDevice => _readingDevice;

  int? _cacheBytes;
  int? get cacheBytes => _cacheBytes;
  bool _measuringCache = false;
  bool get measuringCache => _measuringCache;

  Future<void> measureCache() async {
    final store = _repository;
    if (_disposed || _busy || _profile == null || _measuringCache ||
        store is! SettingsPreferences) return;
    final version = _sessionVersion;
    _measuringCache = true;
    _notify();
    try {
      final bytes = await store.cacheBytes();
      if (version == _sessionVersion) _cacheBytes = bytes;
    } catch (_) {
      if (version == _sessionVersion) _cacheBytes = null;
    } finally {
      if (version == _sessionVersion) {
        _measuringCache = false;
        _notify();
      }
    }
  }

  Future<void> refreshDeviceStatus() async {
    final store = _repository;
    if (_disposed || _busy || _profile == null || _readingDevice ||
        store is! SettingsPreferences) return;
    final version = _sessionVersion;
    _readingDevice = true;
    _notify();
    try {
      final status = await store.deviceStatus();
      if (version == _sessionVersion) _deviceStatus = status;
    } finally {
      if (version == _sessionVersion) {
        _readingDevice = false;
        _notify();
      }
    }
  }

  Future<bool> openDeviceSettings() async {
    final store = _repository;
    if (store is! SettingsPreferences || _profile == null) return false;
    return store.openDeviceSettings();
  }

  bool? _approvals;
  PhotoQuality? _quality;
  bool _loadingPreferences = false;
  bool _savingPreference = false;
  bool? get approvals => _approvals;
  PhotoQuality? get quality => _quality;
  bool get loadingPreferences => _loadingPreferences;
  bool get savingPreference => _savingPreference;

  Future<void> loadPreferences({bool force = false}) async {
    final store = _repository;
    if (_disposed || _busy || _profile == null || store is! SettingsPreferences ||
        _loadingPreferences || _savingPreference) return;
    if (!force && _approvals != null && _quality != null) return;
    final version = _sessionVersion;
    _loadingPreferences = true;
    _notify();
    try {
      try {
        final quality = await store.photoQuality();
        if (version == _sessionVersion) _quality = quality;
      } catch (_) {
        if (version == _sessionVersion) _quality = null;
      }
      if (_disposed || version != _sessionVersion) return;
      try {
        final enabled = await store.approvalNotifications();
        if (version == _sessionVersion) _approvals = enabled;
      } catch (error) {
        if (version != _sessionVersion) return;
        _approvals = null;
        if (error == AuthFailure.invalidCredentials || error == AuthFailure.forbidden) rethrow;
      }
    } finally {
      if (version == _sessionVersion) {
        _loadingPreferences = false;
        _notify();
      }
    }
  }

  Future<void> savePreference({bool? approvals, PhotoQuality? quality}) async {
    final store = _repository;
    if (_disposed || _busy || _profile == null || store is! SettingsPreferences ||
        _loadingPreferences || _savingPreference || (approvals == null) == (quality == null)) {
      throw AuthFailure.unavailable;
    }
    final version = _sessionVersion;
    final oldApprovals = _approvals;
    final oldQuality = _quality;
    _approvals = approvals ?? oldApprovals;
    _quality = quality ?? oldQuality;
    _savingPreference = true;
    _notify();
    try {
      if (approvals != null) {
        await store.saveApprovalNotifications(approvals);
      } else {
        await store.savePhotoQuality(quality!);
      }
    } catch (_) {
      if (version == _sessionVersion) {
        _approvals = oldApprovals;
        _quality = oldQuality;
      }
      rethrow;
    } finally {
      if (version == _sessionVersion) {
        _savingPreference = false;
        _notify();
      }
    }
  }

  AccountSecurity get _security {
    final repository = _repository;
    if (_disposed || _busy || _profile == null) throw AuthFailure.invalidCredentials;
    if (repository is! AccountSecurity) throw AuthFailure.unavailable;
    return repository;
  }

  Future<SessionInfo> currentSession() => _security.currentSession();

  Future<void> changePassword(String current, String next) =>
      _security.changePassword(current, next);

  Future<void> loadProfile({bool force = false}) async {
    final current = _profile;
    if (_disposed || _busy || current == null || _profileLoading) return;
    if (!force && (_profileLoaded || _profileFailure != null)) return;
    final version = _sessionVersion;
    _profileLoading = true;
    _profileFailure = null;
    _notify();
    try {
      final reader = _repository;
      if (reader is! ProfileReader) throw AuthFailure.unavailable;
      final updated = await reader.fetchProfile();
      if (_disposed || version != _sessionVersion) return;
      if (updated.userId != current.userId ||
          updated.organizationId != current.organizationId ||
          updated.role != current.role) {
        throw AuthFailure.invalidCredentials;
      }
      _profile = updated;
      _profileUpdatedAt = DateTime.now();
      _profileLoaded = true;
    } catch (error) {
      if (_disposed || version != _sessionVersion) return;
      _profileFailure = error is AuthFailure ? error : AuthFailure.unexpected;
    } finally {
      if (!_disposed && version == _sessionVersion) {
        _profileLoading = false;
        _notify();
      }
    }
  }

  Future<String?> rememberedEmail() async {
    try {
      return await _repository.rememberedEmail();
    } catch (_) {
      _failure = AuthFailure.unexpected;
      _notify();
      return null;
    }
  }

  Future<void> forgetEmail() async {
    try {
      await _repository.forgetEmail();
    } catch (_) {
      _failure = AuthFailure.unexpected;
      _notify();
    }
  }

  Future<void> initializeLogin() => _run(() async {
    await _repository.discardPreviousSession();
    return null;
  });

  Future<void> login(
    String email,
    String password, {
    required bool rememberEmail,
    String? newPassword,
    String? confirmation,
  }) => _run(
    () => _repository.login(email, password,
        rememberEmail: rememberEmail, newPassword: newPassword, confirmation: confirmation),
  );

  Future<void> refresh() => _run(_repository.refresh);

  Future<void> logout() => _run(() async {
    await _repository.logout();
    return null;
  }, clearProfile: true);

  Future<void> _run(
    Future<AuthProfile?> Function() action, {
    bool clearProfile = false,
  }) async {
    if (_busy || _disposed) return;
    if (clearProfile) _profile = null;
    _sessionVersion++;
    _profileUpdatedAt = null;
    _deviceStatus = const {};
    _cacheBytes = null;
    _measuringCache = false;
    _readingDevice = false;
    _approvals = null;
    _quality = null;
    _loadingPreferences = false;
    _savingPreference = false;
    _profileLoaded = false;
    _profileLoading = false;
    _profileFailure = null;
    _busy = true;
    _failure = null;
    _notify();
    try {
      _profile = await action();
    } on AuthFailure catch (failure) {
      _profile = null;
      _failure = failure;
    } catch (_) {
      _profile = null;
      _failure = AuthFailure.unexpected;
    } finally {
      _busy = false;
      _notify();
    }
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
