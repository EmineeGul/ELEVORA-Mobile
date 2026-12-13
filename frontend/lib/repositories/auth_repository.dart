import 'dart:convert';
import 'dart:math';

import '../core/errors/auth_failure.dart';
import '../core/storage/secure_store.dart';
import '../models/auth_models.dart';
import '../services/auth_api.dart';

abstract interface class AuthRepository {
  Future<AuthProfile> login(
    String email,
    String password, {
    required bool rememberEmail,
  });
  Future<String?> rememberedEmail();
  Future<void> forgetEmail();
  Future<AuthProfile?> restore();
  Future<AuthProfile> refresh();
  Future<void> logout();
}

class MobileAuthRepository implements AuthRepository {
  MobileAuthRepository(this._api, this._store, {required this.backendOrigin});

  final AuthApi _api;
  final SecureStore _store;
  final String backendOrigin;
  Future<AuthProfile>? _refresh;
  int _sessionVersion = 0;

  Future<T> authorized<T>(Future<T> Function(String) request) async {
    final version = _sessionVersion;
    Future<T> send() async {
      final tokens = await _storedTokens();
      if (tokens == null || version != _sessionVersion) {
        throw AuthFailure.invalidCredentials;
      }
      return request(tokens.accessToken);
    }

    try {
      return await send();
    } on AuthFailure catch (failure) {
      if (failure != AuthFailure.invalidCredentials ||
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
  }) async {
    _sessionVersion++;
    await _clearSession();
    final session = await _api.login(
      LoginRequest(
        email: email,
        password: password,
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
    return session.user;
  }

  @override
  Future<String?> rememberedEmail() => _store.read(SecureField.rememberedEmail);

  @override
  Future<void> forgetEmail() => _store.delete(SecureField.rememberedEmail);

  @override
  Future<AuthProfile?> restore() async {
    try {
      final tokens = await _storedTokens();
      if (tokens == null) return null;
      try {
        return await _api.me(tokens.accessToken);
      } on AuthFailure catch (failure) {
        if (failure != AuthFailure.invalidCredentials) rethrow;
        return await refresh();
      }
    } catch (_) {
      await _clearSession();
      rethrow;
    }
  }

  @override
  Future<AuthProfile> refresh() =>
      _refresh ??= _rotateTokens().whenComplete(() => _refresh = null);

  Future<AuthProfile> _rotateTokens() async {
    try {
      final tokens = await _storedTokens();
      if (tokens == null) throw AuthFailure.invalidCredentials;
      final session = await _api.refresh(tokens.refreshToken);
      await _saveTokens(session.tokens);
      return session.user;
    } catch (_) {
      await _clearSession();
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    _sessionVersion++;
    try {
      await _refresh;
      final tokens = await _storedTokens();
      if (tokens == null) return;
      try {
        await _api.logout(tokens.accessToken);
      } on AuthFailure catch (failure) {
        if (failure != AuthFailure.invalidCredentials) rethrow;
        await refresh();
        final rotated = await _storedTokens();
        if (rotated != null) await _api.logout(rotated.accessToken);
      }
    } finally {
      await _clearSession();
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
      await _clearSession();
      return null;
    }
    return SessionTokens.fromJson(data);
  }

  Future<void> _clearSession() => _store.delete(SecureField.session);
}
