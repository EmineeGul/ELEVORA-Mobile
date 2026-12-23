import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../models/task_detail.dart';
import '../repositories/task_detail_repository.dart';

class TaskDetailProvider extends ChangeNotifier {
  TaskDetailProvider(this.id, this._repository, this._onChanged);

  final int id;
  final TaskDetailRepository _repository;
  final VoidCallback _onChanged;
  bool _disposed = false;
  TaskDetail? data;
  bool loading = false;
  bool starting = false;
  bool loadingHistory = false;
  AuthFailure? failure;
  AuthFailure? startFailure;
  bool acceptanceFailed = false;
  AuthFailure? historyFailure;
  TaskHistoryPage? _historyPage;
  List<TaskHistory> history = [];
  bool get hasMoreHistory => _historyPage?.hasNext ?? false;
  bool get sessionExpired => [
    failure,
    startFailure,
    historyFailure,
  ].contains(AuthFailure.invalidCredentials);

  Future<void> load() async {
    if (_disposed || loading || starting || loadingHistory) return;
    loading = true;
    failure = null;
    startFailure = null;
    acceptanceFailed = false;
    _notify();
    try {
      final detail = await _repository.detail(id);
      if (!_disposed) _use(detail);
    } catch (error) {
      if (_disposed) return;
      failure = _error(error);
      data = null;
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<void> start() async {
    if (_disposed ||
        starting ||
        loading ||
        loadingHistory ||
        data?.item.task.status == 'iptal_edildi' ||
        data?.action != TaskAction.start) {
      return;
    }
    starting = true;
    startFailure = null;
    acceptanceFailed = false;
    _notify();
    try {
      final detail = await _repository.start(id);
      if (_disposed) return;
      _use(detail);
      _onChanged();
    } catch (error) {
      if (_disposed) return;
      startFailure = _error(error);
      if (startFailure == AuthFailure.notFound ||
          startFailure == AuthFailure.forbidden ||
          startFailure == AuthFailure.invalidCredentials) {
        data = null;
        failure = startFailure;
      } else {
        try {
          final current = await _repository.detail(id);
          if (_disposed) return;
          _use(current);
          if (current.action != TaskAction.start) {
            if (current.action == TaskAction.resume &&
                startFailure != AuthFailure.conflict) {
              startFailure = null;
            }
            _onChanged();
          }
        } catch (error) {
          if (_disposed) return;
          final result = _error(error);
          if (result == AuthFailure.notFound ||
              result == AuthFailure.forbidden ||
              result == AuthFailure.invalidCredentials) {
            data = null;
            failure = result;
          }
        }
      }
    } finally {
      starting = false;
      _notify();
    }
  }

  Future<void> transition(String action, {int? version}) async {
    final workflow = _repository;
    if (data?.item.task.status == 'iptal_edildi' ||
        workflow is! TaskWorkflow ||
        starting ||
        loading ||
        loadingHistory ||
        _disposed) {
      return;
    }
    starting = true;
    startFailure = null;
    acceptanceFailed = false;
    _notify();
    try {
      final result = await (workflow as TaskWorkflow).transition(
        id, action, version: version,
      );
      if (!_disposed) _use(result);
    } catch (error) {
      if (_disposed) return;
      acceptanceFailed = action == 'accept';
      startFailure = _error(error);
      try {
        final current = await _repository.detail(id);
        if (!_disposed) {
          _use(current);
          if (acceptanceFailed && current.planning.acceptedAt != null) {
            acceptanceFailed = false;
            startFailure = null;
          }
        }
      } catch (failure) {
        if (!_disposed) {
          data = null;
          this.failure = _error(failure);
        }
      }
    } finally {
      starting = false;
      if (!_disposed) _onChanged();
      _notify();
    }
  }

  Future<void> moreHistory() async {
    final page = _historyPage;
    if (_disposed ||
        page == null ||
        !page.hasNext ||
        loadingHistory ||
        loading ||
        starting) {
      return;
    }
    loadingHistory = true;
    historyFailure = null;
    _notify();
    try {
      final next = await _repository.history(id, page.page + 1);
      if (_disposed) return;
      final ids = history.map((item) => item.id).toSet();
      history = [...history, ...next.items.where((item) => ids.add(item.id))];
      _historyPage = next;
    } catch (error) {
      if (_disposed) return;
      historyFailure = _error(error);
      if (historyFailure == AuthFailure.notFound ||
          historyFailure == AuthFailure.forbidden) {
        data = null;
        failure = historyFailure;
      }
    } finally {
      loadingHistory = false;
      _notify();
    }
  }

  void _use(TaskDetail detail) {
    data = detail;
    _historyPage = detail.history;
    history = detail.history.items;
    historyFailure = null;
  }

  AuthFailure _error(Object error) =>
      error is AuthFailure ? error : AuthFailure.unexpected;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
