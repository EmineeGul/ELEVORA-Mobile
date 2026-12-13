import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../models/auth_models.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;
  bool _disposed = false;
  bool _busy = false;
  AuthProfile? _profile;
  AuthFailure? _failure;

  bool get busy => _busy;
  AuthProfile? get profile => _profile;
  AuthFailure? get failure => _failure;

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
  }) => _run(
    () => _repository.login(email, password, rememberEmail: rememberEmail),
  );

  Future<void> refresh() => _run(_repository.refresh);

  Future<void> logout() => _run(() async {
    await _repository.logout();
    return null;
  });

  Future<void> _run(Future<AuthProfile?> Function() action) async {
    if (_busy || _disposed) return;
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
