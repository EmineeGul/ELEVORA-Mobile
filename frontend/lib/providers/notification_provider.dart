import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../models/notification_page.dart';
import '../repositories/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider(this.repository, this.current, this.onExpired, this.onUnread);
  final ValueChanged<int> onUnread;
  ValueChanged<int?>? onLatestUnread;
  final NotificationRepository? repository;
  final bool Function() current;
  final VoidCallback onExpired;
  final _items = <int, NotificationItem>{};
  NotificationPage? result;
  bool loading = false;
  bool failed = false;
  bool _retryMore = false;
  bool _disposed = false;
  Timer? _delay;
  int _version = 0;
  Map<String, String> _filters = const {};
  Map<String, String> get filters => _filters;
  Map<String, int?> counts = const {};
  int? filteredTotal;
  int? saving;
  bool markingAll = false;
  bool get busy => saving != null || loading || markingAll;
  bool get canMarkAll => !busy && _delay?.isActive != true && (counts['unread'] ?? 0) > 0;

  Future<bool> markAllRead() async {
    if (_disposed || !current() || !canMarkAll) return false;
    _delay?.cancel();
    final version = ++_version;
    markingAll = true;
    notifyListeners();
    try {
      final page = await repository!.markAllRead(_filters);
      if (!current()) return false;
      if (page.counts['unread'] case final unread?) onUnread(unread);
      if (_disposed) return true;
      counts = page.counts;
      if (version == _version) {
        _accept(page, more: false);
        failed = false;
      }
      return true;
    } catch (error) {
      if (!_disposed && current() && error == AuthFailure.invalidCredentials) onExpired();
      return false;
    } finally {
      markingAll = false;
      if (!_disposed && current()) {
        if (version != _version) {
          load();
        } else {
          notifyListeners();
        }
      }
    }
  }

  void _accept(NotificationPage page, {required bool more}) {
    filteredTotal = page.filteredTotal;
    if (!more) _items.clear();
    for (final item in page.items) {
      _items[item.id] = item;
    }
    result = page;
  }

  void apply(Map<String, String> next, {bool debounce = false}) {
    if (_disposed || !current() || mapEquals(next, _filters)) return;
    _delay?.cancel();
    _version++;
    _filters = Map.unmodifiable(next);
    _items.clear();
    result = null;
    filteredTotal = null;
    failed = false;
    loading = false;
    if (saving != null || markingAll) {
      notifyListeners();
    } else if (debounce) {
      _delay = Timer(const Duration(milliseconds: 350), load);
      notifyListeners();
    } else {
      load();
    }
  }

  Future<bool> setRead(NotificationItem item, bool value) async {
    if (_disposed || !current() || busy || item.read == value ||
        _items[item.id] != item) {
      return true;
    }
    saving = item.id;
    final version = _version;
    notifyListeners();
    var reload = false;
    try {
      final status = await repository!.setRead(item.id, value);
      if (!current()) return true;
      onUnread(status.unread);
      if (_disposed) return true;
      counts = {...counts, 'unread': status.unread};
      if (version == _version) {
        if (_filters.containsKey('read')) {
          _items.remove(item.id);
          filteredTotal = filteredTotal! - 1;
          // Removing a match shifts the offset of every subsequent page.
          reload = result!.hasMore;
        } else {
          _items[item.id] = NotificationItem.withStatus(item, status);
        }
      }
      return true;
    } catch (error) {
      if (_disposed || !current()) return true;
      if (error == AuthFailure.invalidCredentials) onExpired();
      return false;
    } finally {
      saving = null;
      if (!_disposed && current()) {
        if (version != _version || reload) {
          load();
        } else {
          notifyListeners();
        }
      }
    }
  }
 
  Map<String, List<NotificationItem>> get groups {
    final today = result?.today;
    if (today == null) return {};
    final yesterday = DateTime.parse('${today}T00:00:00Z')
        .subtract(const Duration(days: 1)).toIso8601String().substring(0, 10);
    final grouped = <String, List<NotificationItem>>{};
    for (final item in _items.values) {
      final label = item.date == today ? 'Bugün' :
          item.date == yesterday ? 'Dün' : 'Daha Önce';
      (grouped[label] ??= []).add(item);
    }
    return grouped;
  }

  Future<void> retry() => load(more: _retryMore);

  Future<void> load({bool more = false}) async {
    if (_disposed || busy || !current() || (more && result?.hasMore != true)) return;
    _delay?.cancel();
    final version = ++_version;
    loading = true;
    failed = false;
    _retryMore = more;
    notifyListeners();
    try {
      final source = repository;
      if (source == null) {
        failed = true;
        return;
      }
      final page = await source.list(more ? result!.page + 1 : 0, _filters);
      if (_disposed || !current() || version != _version) return;
      counts = page.counts;
      if (counts['unread'] case final unread?) onUnread(unread);
      onLatestUnread?.call(page.counts['latestUnread']);
      _accept(page, more: more);
    } catch (error) {
      if (_disposed || !current() || version != _version) return;
      failed = true;
      if (error == AuthFailure.invalidCredentials) onExpired();
    } finally {
      if (!_disposed && current() && version == _version) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _disposed = true;
    super.dispose();
  }
}
