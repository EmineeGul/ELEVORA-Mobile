import 'dart:async';
import 'dart:convert';
import 'dart:math';

import '../core/errors/auth_failure.dart';
import '../core/storage/secure_store.dart';
import '../core/storage/photo_quality.dart';
import '../models/auth_models.dart';
import '../services/auth_api.dart';
import '../services/device_status.dart';

abstract interface class AuthRepository {
  Future<AuthProfile> login(
    String email,
    String password, {
    required bool rememberEmail,
    String? newPassword,
    String? confirmation,
  });
  Future<String?> rememberedEmail();
  Future<void> forgetEmail();
  Future<void> discardPreviousSession();
  Future<AuthProfile> refresh();
  Future<void> logout();
}

abstract interface class ProfileReader implements AuthRepository {
  Future<AuthProfile> fetchProfile();
}

abstract interface class AccountSecurity implements AuthRepository {
  Future<SessionInfo> currentSession();
  Future<void> changePassword(String current, String next);
}

abstract interface class SettingsPreferences implements AuthRepository {
  Future<Map<String, String>> deviceStatus();
  Future<int?> cacheBytes();
  Future<bool> openDeviceSettings();
  Future<bool> approvalNotifications();
  Future<void> saveApprovalNotifications(bool enabled);
  Future<PhotoQuality> photoQuality();
  Future<void> savePhotoQuality(PhotoQuality quality);
}

class MobileAuthRepository implements ProfileReader, AccountSecurity, SettingsPreferences {
  MobileAuthRepository(this._api, this._store, {required this.backendOrigin});

  final AuthApi _api;
  final SecureStore _store;
  final String backendOrigin;
  Future<AuthProfile>? _refresh;
  int _sessionVersion = 0;
  bool _signedIn = false;

  @override
  Future<Map<String, String>> deviceStatus() => DeviceStatus.read();

  @override
  Future<int?> cacheBytes() => DeviceStatus.cacheBytes();

  @override
  Future<bool> openDeviceSettings() => DeviceStatus.openSettings();

  @override
  Future<bool> approvalNotifications() => authorized(_api.approvalNotifications);

  @override
  Future<void> saveApprovalNotifications(bool enabled) =>
      authorized((token) => _api.saveApprovalNotifications(token, enabled));

  @override
  Future<PhotoQuality> photoQuality() => PhotoQuality.read(_store);

  @override
  Future<void> savePhotoQuality(PhotoQuality quality) => quality.save(_store);

  @override
  Future<AuthProfile> fetchProfile() => authorized(_api.me);

  @override
  Future<SessionInfo> currentSession() => authorized(_api.currentSession);

  @override
  Future<void> changePassword(String current, String next) async {
    await authorized((token) => _api.changePassword(token, current, next));
    // The server has already revoked every session, including this one.
    _signedIn = false;
  }

  Future<T> authorized<T>(Future<T> Function(String) request) async {
    final version = _sessionVersion;
    Future<T> send() async {
      if (!_signedIn || version != _sessionVersion) {
        throw AuthFailure.invalidCredentials;
      }
      final tokens = await _storedTokens();
      if (!_signedIn || tokens == null || version != _sessionVersion) {
        throw AuthFailure.invalidCredentials;
      }
      final result = await request(tokens.accessToken);
      if (version != _sessionVersion) throw AuthFailure.invalidCredentials;
      return result;
    }

    try {
      return await send();
    } on AuthFailure catch (failure) {
      if (!_signedIn ||
          failure != AuthFailure.invalidCredentials ||
          version != _sessionVersion) {
        rethrow;
      }
      try {
        await refresh();
      } on AuthFailure {
        // Rotation clears the stored session when it fails.
        throw AuthFailure.invalidCredentials;
      }
      return send();
    }
  }

  @override
  Future<AuthProfile> login(
    String email,
    String password, {
    required bool rememberEmail,
    String? newPassword,
    String? confirmation,
  }) async {
    _sessionVersion++;
    _signedIn = false;
    await _clearSession();
    final session = await _api.login(
      LoginRequest(
        email: email,
        password: password,
        newPassword: newPassword,
        confirmation: confirmation,
        deviceId: await _installationId(),
        platform: 'ANDROID',
      ),
    );
    if (rememberEmail) {
      await _store.write(SecureField.rememberedEmail, email);
    } else {
      await forgetEmail();
    }
    await _saveTokens(session.tokens);
    _signedIn = true;
    return session.user;
  }

  @override
  Future<String?> rememberedEmail() => _store.read(SecureField.rememberedEmail);

  @override
  Future<void> forgetEmail() => _store.delete(SecureField.rememberedEmail);

  @override
  Future<void> discardPreviousSession() async {
    final tokens = await _takeSession();
    if (tokens != null) unawaited(_revoke(tokens));
  }

  @override
  Future<AuthProfile> refresh() =>
      _refresh ??= _rotateTokens().whenComplete(() => _refresh = null);

  Future<AuthProfile> _rotateTokens() async {
    if (!_signedIn) throw AuthFailure.invalidCredentials;
    try {
      final tokens = await _storedTokens();
      if (tokens == null) throw AuthFailure.invalidCredentials;
      final session = await _api.refresh(tokens.refreshToken);
      await _saveTokens(session.tokens);
      return session.user;
    } catch (_) {
      _signedIn = false;
      _sessionVersion++;
      await _clearSession();
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    final shouldRevoke = _signedIn;
    _sessionVersion++;
    _signedIn = false;
    try {
      await _refresh;
    } catch (_) {
      // A failed rotation already invalidates the local session.
    }
    final tokens = await _takeSession();
    if (shouldRevoke && tokens != null) await _revoke(tokens);
  }

  Future<SessionTokens?> _takeSession() async {
    try {
      return await _storedTokens();
    } catch (_) {
      return null;
    } finally {
      await _clearSession();
    }
  }

  Future<void> _revoke(SessionTokens tokens) async {
    try {
      try {
        await _api.logout(tokens.accessToken);
      } on AuthFailure catch (failure) {
        if (failure != AuthFailure.invalidCredentials) rethrow;
        final rotated = await _api.refresh(tokens.refreshToken);
        await _api.logout(rotated.tokens.accessToken);
      }
    } catch (_) {
      // Revocation is best effort after local tokens have been removed.
    }
  }

  Future<String> _installationId() async {
    final existing = await _store.read(SecureField.installationId);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final id = base64UrlEncode(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    await _store.write(SecureField.installationId, id);
    return id;
  }

  Future<void> _saveTokens(SessionTokens tokens) => _store.write(
    SecureField.session,
    jsonEncode({'origin': backendOrigin, ...tokens.toJson()}),
  );

  Future<SessionTokens?> _storedTokens() async {
    final raw = await _store.read(SecureField.session);
    if (raw == null) return null;
    final data = jsonDecode(raw);
    if (data is! Map<String, Object?> || data['origin'] != backendOrigin) {
      return null;
    }
    return SessionTokens.fromJson(data);
  }

  Future<void> _clearSession() => _store.delete(SecureField.session);
}
