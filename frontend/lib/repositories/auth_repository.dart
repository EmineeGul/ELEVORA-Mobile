import 'dart:async';
import 'dart:convert';
import 'dart:math';

import '../core/errors/auth_failure.dart';
import '../core/storage/secure_store.dart';
import '../core/storage/form_draft.dart';
import '../core/storage/photo_quality.dart';
import '../models/auth_models.dart';
import '../services/auth_api.dart';
import '../services/device_status.dart';

typedef _StoredSession = ({SessionTokens tokens, bool pending});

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

abstract interface class SessionRestorer implements AuthRepository {
  Future<AuthProfile?> restoreSession();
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

abstract interface class SessionAccess implements FormDraftRepository {
  Future<T> authorized<T>(Future<T> Function(String) request);
}

// Capture once at login so delayed callbacks cannot borrow the next user's token.
class _BoundSession implements SessionAccess {
  _BoundSession(this.auth) : version = auth._sessionVersion;
  final MobileAuthRepository auth;
  final int version;

  @override
  Future<T> authorized<T>(Future<T> Function(String) request) async {
    auth._currentToken(version);
    return auth.authorized(request);
  }

  @override
  FormDraft? localDraft(int taskId, String kind) =>
      version == auth._sessionVersion ? auth.localDraft(taskId, kind) : null;
}

class MobileAuthRepository implements SessionRestorer, ProfileReader, AccountSecurity, SettingsPreferences, SessionAccess {
  SessionAccess bindSession() => _BoundSession(this);
  MobileAuthRepository(this._api, this._store, {required this.backendOrigin});

  final AuthApi _api;
  final SecureStore _store;
  final String backendOrigin;
  void Function(AuthFailure)? onSessionFailure;
  Future<AuthSession>? _refresh;
  Future<AuthProfile>? _refreshResult;
  bool _logoutUnconfirmed = false;
  bool get logoutUnconfirmed => _logoutUnconfirmed;
  Future<AuthProfile?>? _restoration;
  bool _verificationRequired = false;
  bool _rotationSent = false;
  Future<void> _sessionWrites = Future<void>.value();
  int _sessionVersion = 0;
  String? _accessToken;
  AuthProfile? _draftOwner;

  @override
  FormDraft? localDraft(int taskId, String kind) {
    final owner = _draftOwner;
    final store = _store;
    if (owner == null || store is! AndroidSecureStore) return null;
    final version = _sessionVersion;
    return FormDraft(
      store,
      jsonEncode([backendOrigin, owner.organizationId, owner.userId, owner.role.name, taskId, kind]),
      () => version == _sessionVersion && _accessToken != null,
    );
  }

  @override
  Future<Map<String, String>> deviceStatus() => DeviceStatus.read();

  @override
  Future<int?> cacheBytes() => DeviceStatus.cacheBytes();

  @override
  Future<bool> openDeviceSettings() => DeviceStatus.openSettings();

  @override
  Future<bool> approvalNotifications() => authorized(_api.approvalNotifications);

  Future<Map<String, bool>> categories() => authorized(_api.categories);

  Future<void> setCategory(String key, bool value) =>
      authorized((token) => _api.setCategory(token, key, value));

  String _feedbackScope(AuthProfile owner) =>
      jsonEncode([backendOrigin, owner.organizationId, owner.userId]);

  Future<Map<String, bool>> feedback(AuthProfile owner) async {
    final store = _store;
    if (store is! AndroidSecureStore) return const {};
    final raw = await store.feedback(_feedbackScope(owner));
    return raw == null ? {'sound': false, 'haptic': false}
        : Map<String, bool>.from(jsonDecode(raw) as Map);
  }

  Future<void> setFeedback(AuthProfile owner, Map<String, bool> values) =>
      (_store as AndroidSecureStore).saveFeedback(_feedbackScope(owner), jsonEncode(values));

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
    final version = _sessionVersion;
    await authorized((token) => _api.changePassword(token, current, next));
    // The server has already revoked every session, including this one.
    if (version == _sessionVersion) _endSession();
  }

  Future<AuthSession>? _endSession() {
    final pending = _rotationSent ? _refresh : null;
    _sessionVersion++;
    _accessToken = null;
    _draftOwner = null;
    _restoration = null;
    _verificationRequired = false;
    _refresh = null;
    _refreshResult = null;
    _rotationSent = false;
    return pending;
  }

  String _currentToken(int version) {
    final token = _accessToken;
    if (version != _sessionVersion) throw AuthFailure.verificationFailed;
    if (token == null) throw AuthFailure.invalidCredentials;
    return token;
  }

  @override
  Future<T> authorized<T>(Future<T> Function(String) request) async {
    if (_restoration != null) throw AuthFailure.verificationFailed;
    return _authorized(request);
  }

  bool get verificationRequired => _verificationRequired;

  Future<void> verifyOnResume(AuthProfile expected) async {
    final version = _sessionVersion;
    _currentToken(version);
    _verificationRequired = true;
    final verified = await _authorized(_api.me, verifying: true);
    _currentToken(version);
    if (verified.userId != expected.userId ||
        verified.organizationId != expected.organizationId ||
        verified.role != expected.role) {
      throw AuthFailure.sessionRejected;
    }
    _verificationRequired = false;
  }

  void _requireVerified() {
    if (!_verificationRequired) return;
    onSessionFailure?.call(AuthFailure.verificationFailed);
    throw AuthFailure.verificationFailed;
  }

  Future<T> _authorized<T>(
    Future<T> Function(String) request, {
    bool verifying = false,
  }) async {
    final version = _sessionVersion;
    final sentToken = _currentToken(version);
    Future<T> send(String token) async {
      if (!verifying) _requireVerified();
      final T result;
      try {
        result = await request(token);
      } on AuthFailure catch (failure) {
        if (version != _sessionVersion) throw AuthFailure.verificationFailed;
        if (!verifying && failure.isTemporary) onSessionFailure?.call(failure);
        rethrow;
      }
      _currentToken(version);
      return result;
    }

    try {
      return await send(sentToken);
    } on AuthFailure catch (failure) {
      if (failure != AuthFailure.invalidCredentials) rethrow;
      if (!verifying) _requireVerified();
      if (_currentToken(version) == sentToken || _refresh != null) {
        await _refreshSession();
      }
      try {
        return await send(_currentToken(version));
      } on AuthFailure catch (retryFailure) {
        if (retryFailure == AuthFailure.invalidCredentials) {
          if (!verifying) onSessionFailure?.call(AuthFailure.verificationFailed);
          throw AuthFailure.verificationFailed;
        }
        rethrow;
      }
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
    _endSession();
    final version = _sessionVersion;
    await _serializeSession(_clearSession);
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
    await _saveTokens(session.tokens, version);
    _currentToken(version);
    _draftOwner = session.user;
    return session.user;
  }

  @override
  Future<String?> rememberedEmail() => _store.read(SecureField.rememberedEmail);

  @override
  Future<void> forgetEmail() => _store.delete(SecureField.rememberedEmail);

  @override
  Future<AuthProfile?> restoreSession() {
    final pending = _restoration;
    if (pending != null) return pending;
    if (_accessToken != null) return fetchProfile();
    final version = _sessionVersion;
    return _restoration = _restore(version).whenComplete(() {
      if (version == _sessionVersion) _restoration = null;
    });
  }

  Future<AuthProfile?> _restore(int version) async {
    final raw = await _serializeSession(() => _store.read(SecureField.session));
    if (version != _sessionVersion) throw AuthFailure.verificationFailed;
    if (raw == null) {
      final notice = await _store.read(SecureField.logoutNotice);
      if (version != _sessionVersion) throw AuthFailure.verificationFailed;
      if (notice == _logoutNotice) throw AuthFailure.logoutUnconfirmed;
      return null;
    }
    if (raw == _logoutNotice) throw AuthFailure.logoutUnconfirmed;
    final _StoredSession stored;
    try {
      final record = _decodeSession(raw);
      if (record == null) throw AuthFailure.unexpected;
      stored = record;
    } catch (_) {
      await _serializeSession(_clearSession);
      throw AuthFailure.sessionRejected;
    }

    // Only the startup profile request may use these credentials until verified.
    _accessToken = stored.tokens.accessToken;
    try {
      final profile = await _authorized(_api.me);
      _currentToken(version);
      _draftOwner = profile;
      return profile;
    } catch (error) {
      if (version == _sessionVersion) {
        _endSession();
        if (error == AuthFailure.forbidden) {
          // A denied identity check is distinct from a resource permission error.
          await _serializeSession(_clearSession);
        }
      }
      if (error == AuthFailure.invalidCredentials) throw AuthFailure.sessionRejected;
      rethrow;
    }
  }

  @override
  Future<void> discardPreviousSession() async {
    final pending = _endSession();
    final stored = await _detachTokens(pending);
    if (stored != null && stored.tokens.logoutToken == null) {
      unawaited(_revoke(stored).catchError((Object _) {
        // Local credentials are already detached even when offline.
      }));
    }
    unawaited(retryPendingLogouts());
    await forgetEmail();
    if (await _store.read(SecureField.logoutNotice) == _logoutNotice) {
      throw AuthFailure.logoutUnconfirmed;
    }
  }

  @override
  Future<AuthProfile> refresh() {
    if (_restoration != null || _verificationRequired) {
      return Future.error(AuthFailure.verificationFailed);
    }
    return _refreshSession();
  }

  Future<AuthProfile> _refreshSession() {
    final version = _sessionVersion;
    return _refreshResult ??= _sharedRotation(version).whenComplete(() {
      if (version == _sessionVersion) _refreshResult = null;
    });
  }

  Future<AuthProfile> _sharedRotation(int version) async {
    _currentToken(version);
    final pending = _refresh ??= _rotateTokens(version).whenComplete(() {
      if (version == _sessionVersion) {
        _refresh = null;
        _rotationSent = false;
      }
    });
    final session = await pending;
    _currentToken(version);
    return session.user;
  }

  Future<AuthSession> _rotateTokens(int version) async {
    try {
      final stored = await _storedTokens();
      _currentToken(version);
      if (stored == null) throw AuthFailure.verificationFailed;
      if (stored.pending) throw AuthFailure.refreshUncertain;
      final tokens = stored.tokens;
      // Persist before sending so even startup revocation cannot replay a
      // refresh whose response was lost or whose replacement failed to save.
      await _saveTokens(tokens, version, pending: true);
      _currentToken(version);
      _rotationSent = true;
      final AuthSession session;
      try {
        session = await _api.refresh(tokens.refreshToken);
      } on AuthFailure catch (failure) {
        // The refresh endpoint verifies both the status and the backend code.
        // An unrecognized 401 remains refreshUncertain at the HTTP boundary.
        if (failure == AuthFailure.invalidCredentials ||
            failure == AuthFailure.sessionRejected) {
          throw AuthFailure.sessionRejected;
        }
        // Transport errors here precede dispatch. After dispatch the HTTP
        // client reports uncertain delivery unless the backend rejected it.
        if (failure == AuthFailure.connection || failure == AuthFailure.timeout ||
            failure == AuthFailure.unavailable || failure == AuthFailure.rateLimited) {
          await _saveTokens(tokens, version);
          rethrow;
        }
        throw AuthFailure.refreshUncertain;
      }
      // Logout may still need the rotated pair for server-side revocation.
      if (version == _sessionVersion) await _saveTokens(session.tokens, version);
      return session;
    } on AuthFailure catch (failure) {
      if (version != _sessionVersion) throw AuthFailure.verificationFailed;
      if (failure == AuthFailure.sessionRejected) {
        _endSession();
        final ended = _sessionVersion;
        try {
          await _serializeSession(_clearSession);
        } catch (_) {
          // The persisted pending marker still prevents refresh token reuse.
        }
        if (ended != _sessionVersion) throw AuthFailure.verificationFailed;
        onSessionFailure?.call(failure);
        throw AuthFailure.invalidCredentials;
      }
      if (failure.isTemporary) onSessionFailure?.call(failure);
      rethrow;
    } catch (_) {
      if (version == _sessionVersion) onSessionFailure?.call(AuthFailure.verificationFailed);
      throw AuthFailure.verificationFailed;
    }
  }

  @override
  Future<void> logout() async {
    _logoutUnconfirmed = false;
    final access = _accessToken;
    final restoring = _restoration != null;
    final pending = _endSession();
    final version = _sessionVersion;
    if (access == null && !restoring) {
      await _serializeSession(_clearSession);
      await forgetEmail();
      return;
    }
    final stored = await _detachTokens(pending, logout: true);
    try {
      if (stored != null) {
        await _revoke(stored);
      } else if (access != null) {
        await _api.logout(access);
      } else {
        throw AuthFailure.logoutUnconfirmed;
      }
    } catch (_) {
      if (version != _sessionVersion) return;
      _logoutUnconfirmed = true;
      await _serializeSession(() async {
        if (version != _sessionVersion) return;
        // Keep the interruption marker in place until the separate notice is durable.
        await _store.write(SecureField.logoutNotice, _logoutNotice);
        await _clearSession();
        await forgetEmail();
      });
      return;
    }
    await _serializeSession(() async {
      if (version != _sessionVersion) return;
      await _clearSession();
      await forgetEmail();
      if (!_hasPending) await _store.delete(SecureField.logoutNotice);
    });
  }

  // This non-credential replaces the entire encrypted token pair atomically.
  // No later session may be used to retry logout for an earlier one.
  static const _logoutNotice = '{"logoutUnconfirmed":true}';

  Future<_StoredSession?> _detachTokens(
    Future<AuthSession>? pending, {
    bool logout = false,
  }) async {
    final stored = await _serializeSession(() => _takeSession(logout));
    // A logout ticket covers the session across all refresh rotations.
    if (pending == null || stored?.tokens.logoutToken != null) return stored;
    try {
      final rotated = (await pending).tokens;
      final ticket = rotated.logoutToken;
      if (ticket != null) {
        await _serializeSession(() => _updateTickets(ticket, add: true));
      }
      return (tokens: rotated, pending: false);
    } catch (_) {
      // Never reuse a refresh token that may already have been consumed.
      return stored == null ? null : (tokens: stored.tokens, pending: true);
    }
  }

  Future<_StoredSession?> _takeSession(bool logout) async {
    try {
      final raw = await _store.read(SecureField.session);
      if (!logout && raw == _logoutNotice) {
        await _store.write(SecureField.logoutNotice, _logoutNotice);
      }
      final stored = raw == null ? null : _decodeSession(raw);
      final ticket = stored?.tokens.logoutToken;
      if (ticket != null) {
        try {
          await _updateTickets(ticket, add: true);
        } catch (_) {
          // Always detach credentials, even if durable queue storage failed.
          _volatileTickets.add(ticket);
        }
      }
      return stored;
    } catch (_) {
      return null;
    } finally {
      if (logout) {
        try {
          await _store.write(SecureField.session, _logoutNotice);
        } catch (_) {
          await _clearSession();
        }
      } else {
        await _clearSession();
      }
    }
  }

  Future<void> _revoke(_StoredSession stored) async {
    final tokens = stored.tokens;
    final ticket = tokens.logoutToken;
    if (ticket != null) {
      await _api.logout(ticket);
      await _serializeSession(() => _updateTickets(ticket, add: false));
      return;
    }
    try {
      await _api.logout(tokens.accessToken);
    } on AuthFailure catch (failure) {
      if (stored.pending || failure != AuthFailure.invalidCredentials) rethrow;
      final rotated = await _api.refresh(tokens.refreshToken);
      await _api.logout(rotated.tokens.accessToken);
    }
  }

  final _volatileTickets = <String>{};
  bool _retrying = false;
  bool _hasPending = true;

  Future<Map<String, dynamic>> _ticketStore() async {
    final raw = await _store.read(SecureField.pendingLogouts);
    return raw == null ? <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
  }

  Set<String> _tickets(Map<String, dynamic> data) => {
    ...?(data[backendOrigin] as List?)?.cast<String>(),
    ..._volatileTickets,
  };

  // Called inside the session write queue. Never hold the queue during HTTP.
  Future<void> _updateTickets(String ticket, {required bool add}) async {
    if (add) _hasPending = true;
    final data = await _ticketStore();
    final tickets = _tickets(data);
    if (add) {
      tickets.add(ticket);
    } else {
      tickets.remove(ticket);
    }
    if (tickets.isEmpty) {
      data.remove(backendOrigin);
    } else {
      data[backendOrigin] = tickets.toList();
    }
    if (data.isEmpty) {
      await _store.delete(SecureField.pendingLogouts);
    } else {
      await _store.write(SecureField.pendingLogouts, jsonEncode(data));
    }
    _volatileTickets.clear();
    _hasPending = tickets.isNotEmpty;
    if (!_hasPending && !add) await _store.delete(SecureField.logoutNotice);
  }

  Future<void> retryPendingLogouts() async {
    if (_retrying || !_hasPending) return;
    _retrying = true;
    try {
      final pending = await _serializeSession(() async {
        final tickets = _tickets(await _ticketStore());
        _hasPending = tickets.isNotEmpty;
        return tickets;
      });
      for (final ticket in pending) {
        try {
          await _api.logout(ticket);
        } on AuthFailure catch (failure) {
          if (failure != AuthFailure.invalidCredentials) return;
          if (!SessionTokens.logoutExpired(ticket)) continue;
          // A rejection is not a confirmed logout. Keep the warning.
          await _serializeSession(() async {
            await _updateTickets(ticket, add: false);
            await _store.write(SecureField.logoutNotice, _logoutNotice);
          });
          continue;
        }
        await _serializeSession(() => _updateTickets(ticket, add: false));
      }
    } catch (_) {
      // Retry after a storage or connectivity interruption.
    } finally {
      _retrying = false;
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

  // Order storage mutations across session changes without locking network I/O.
  Future<T> _serializeSession<T>(Future<T> Function() action) {
    final result = _sessionWrites.then<T>((_) => action());
    _sessionWrites = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> _saveTokens(SessionTokens tokens, int version, {bool pending = false}) async {
    await _serializeSession(() async {
      if (version != _sessionVersion) return;
      await _store.write(
        SecureField.session,
        jsonEncode({
          'origin': backendOrigin,
          ...tokens.toJson(),
          if (pending) 'refreshPending': true,
        }),
      );
      if (version == _sessionVersion) _accessToken = tokens.accessToken;
    });
  }

  Future<_StoredSession?> _storedTokens() async {
    final raw = await _store.read(SecureField.session);
    return raw == null ? null : _decodeSession(raw);
  }

  _StoredSession? _decodeSession(String raw) {
    final data = jsonDecode(raw);
    if (data is! Map<String, Object?> || data['origin'] != backendOrigin ||
        (data.containsKey('refreshPending') && data['refreshPending'] is! bool)) {
      return null;
    }
    final tokens = SessionTokens.fromJson(data);
    final invalid = RegExp(r'[\x00-\x20\x7f]');
    if (invalid.hasMatch(tokens.accessToken) || invalid.hasMatch(tokens.refreshToken)) {
      throw AuthFailure.unexpected;
    }
    return (tokens: tokens, pending: data['refreshPending'] == true);
  }

  Future<void> _clearSession() => _store.delete(SecureField.session);
}
