import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding, AppLifecycleState;

import '../core/errors/auth_failure.dart';
import '../core/storage/photo_quality.dart';
import '../models/auth_models.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository, {this.onSessionFailure}) {
    final repository = _repository;
    if (repository is MobileAuthRepository) repository.onSessionFailure = _handleFailure;
  }

  final AuthRepository _repository;
  final void Function(AuthFailure)? onSessionFailure;

  void _handleFailure(AuthFailure failure) {
    if (_disposed || _restoring) return;
    // The foreground check reports its own temporary failure once it completes.
    if (_checkingSession && failure.isTemporary) return;
    if (failure == AuthFailure.sessionRejected) {
      _sessionVersion++;
      _checkingSession = false;
      _profile = null;
      _clearPersonalState();
      _failure = failure;
      _notify();
    }
    onSessionFailure?.call(failure);
  }
  bool _disposed = false;
  bool _busy = false;
  bool _restoring = false;
  bool _checkingSession = false;
  AuthProfile? _profile;
  AuthFailure? _failure;
  int _sessionVersion = 0;
  bool _profileLoaded = false;
  bool _profileLoading = false;
  AuthFailure? _profileFailure;

  bool get busy => _busy;
  AuthProfile? get profile => _profile;
  int get sessionVersion => _sessionVersion;
  bool get verificationRequired {
    final repository = _repository;
    return repository is MobileAuthRepository && repository.verificationRequired;
  }

  Future<void> verifyOnResume() async {
    final current = _profile;
    final repository = _repository;
    if (_disposed || _busy || _checkingSession || current == null ||
        repository is! MobileAuthRepository) {
      return;
    }
    final version = _sessionVersion;
    _checkingSession = true;
    try {
      await repository.verifyOnResume(current);
    } catch (error) {
      if (_disposed || version != _sessionVersion) return;
      if (error == AuthFailure.forbidden || error == AuthFailure.sessionRejected ||
          error == AuthFailure.invalidCredentials) {
        final exit = logout();
        final exitingVersion = _sessionVersion;
        await exit;
        if (!_disposed && exitingVersion == _sessionVersion) {
          onSessionFailure?.call(AuthFailure.sessionRejected);
        }
      } else {
        onSessionFailure?.call(error is AuthFailure && error.isTemporary
            ? error : AuthFailure.verificationFailed);
      }
    } finally {
      if (version == _sessionVersion) _checkingSession = false;
    }
  }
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
        store is! SettingsPreferences) {
      return;
    }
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
        store is! SettingsPreferences) {
      return;
    }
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
  Map<String, bool> _categories = const {};
  Map<String, bool> _feedback = const {};
  int? _latestUnread;

  bool? notificationOption(String key) => _categories[key] ?? _feedback[key];

  Future<void> observeUnread(int? id) async {
    final store = _repository;
    final owner = _profile;
    if (id == null || owner == null || store is! MobileAuthRepository || _disposed) return;
    final previous = _latestUnread;
    if (previous != null && id <= previous) return;
    _latestUnread = id;
    if (previous == null) return;
    final version = _sessionVersion;
    try {
      final options = _feedback.isEmpty ? await store.feedback(owner) : _feedback;
      if (_disposed || version != _sessionVersion || id != _latestUnread ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      await Future.wait<void>([
        if (options['sound'] == true) SystemSound.play(SystemSoundType.click),
        if (options['haptic'] == true) HapticFeedback.mediumImpact(),
      ]);
    } catch (_) {
      // Feedback is optional and must never interrupt delivery.
    }
  }

  Future<void> saveNotificationOption(String key, bool value) async {
    final store = _repository;
    final owner = _profile;
    if (_disposed || _busy || owner == null || store is! MobileAuthRepository ||
        _loadingPreferences || _savingPreference || notificationOption(key) == null) {
      throw AuthFailure.unavailable;
    }
    final version = _sessionVersion;
    _savingPreference = true;
    _notify();
    try {
      if (_feedback.containsKey(key)) {
        final updated = {..._feedback, key: value};
        await store.setFeedback(owner, updated);
        if (version == _sessionVersion) _feedback = updated;
      } else {
        await store.setCategory(key, value);
        if (version == _sessionVersion) _categories = {..._categories, key: value};
      }
    } finally {
      if (version == _sessionVersion) {
        _savingPreference = false;
        _notify();
      }
    }
  }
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
        _loadingPreferences || _savingPreference) {
      return;
    }
    if (!force && _approvals != null && _quality != null && _categories.isNotEmpty && _feedback.isNotEmpty) return;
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
        if (error == AuthFailure.invalidCredentials) rethrow;
      }
      if (_disposed || version != _sessionVersion || store is! MobileAuthRepository) return;
      try {
        final options = await store.feedback(_profile!);
        if (version == _sessionVersion) _feedback = options;
      } catch (_) {
        if (version == _sessionVersion) _feedback = const {};
      }
      if (_disposed || version != _sessionVersion) return;
      try {
        final options = await store.categories();
        if (version == _sessionVersion) _categories = options;
      } catch (error) {
        if (version != _sessionVersion) return;
        _categories = const {};
        if (error == AuthFailure.invalidCredentials) rethrow;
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

  Future<void> initializeLogin() async {
    if (_disposed || _busy || _profile != null) return;
    await _run(() async {
      await _repository.discardPreviousSession();
      return null;
    });
  }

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

  Future<void> refresh() async {
    if (_busy || _disposed || _profile == null) return;
    final version = _sessionVersion;
    try {
      final updated = await _repository.refresh();
      if (_disposed || version != _sessionVersion) return;
      _profile = updated;
      _failure = null;
    } catch (error) {
      if (_disposed || version != _sessionVersion) return;
      _failure = error is AuthFailure ? error : AuthFailure.unexpected;
      if (_failure == AuthFailure.invalidCredentials || _failure == AuthFailure.sessionRejected) {
        _sessionVersion++;
        _profile = null;
        _clearPersonalState();
      }
    }
    _notify();
  }

  Future<void> logout() => _run(() async {
    try {
      await _repository.logout();
      final repository = _repository;
      if (repository is MobileAuthRepository && repository.logoutUnconfirmed) {
        throw AuthFailure.logoutUnconfirmed;
      }
    } on AuthFailure catch (failure) {
      if (failure == AuthFailure.logoutUnconfirmed) rethrow;
      throw AuthFailure.logoutStorage;
    } catch (_) {
      throw AuthFailure.logoutStorage;
    }
    return null;
  }, clearProfile: true);

  Future<void> _run(
    Future<AuthProfile?> Function() action, {
    bool clearProfile = false,
    bool restoring = false,
  }) async {
    if (_disposed || (_busy && !(clearProfile && _restoring))) return;
    _restoring = restoring;
    _checkingSession = false;
    if (clearProfile) _profile = null;
    final version = ++_sessionVersion;
    _clearPersonalState();
    _busy = true;
    _failure = null;
    _notify();
    try {
      if (version != _sessionVersion) return;
      final profile = await action();
      if (version == _sessionVersion) _profile = profile;
    } on AuthFailure catch (failure) {
      if (version != _sessionVersion) return;
      _profile = null;
      _failure = failure;
    } catch (_) {
      if (version != _sessionVersion) return;
      _profile = null;
      _failure = AuthFailure.unexpected;
    } finally {
      if (version == _sessionVersion) {
        _restoring = false;
        _busy = false;
        _notify();
      }
    }
  }

  void _clearPersonalState() {
    _profileUpdatedAt = null;
    _deviceStatus = const {};
    _cacheBytes = null;
    _measuringCache = false;
    _readingDevice = false;
    _approvals = null;
    _latestUnread = null;
    _feedback = const {};
    _categories = const {};
    _quality = null;
    _loadingPreferences = false;
    _savingPreference = false;
    _profileLoaded = false;
    _profileLoading = false;
    _profileFailure = null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    final repository = _repository;
    if (repository is MobileAuthRepository && repository.onSessionFailure == _handleFailure) {
      repository.onSessionFailure = null;
    }
    super.dispose();
  }
}
