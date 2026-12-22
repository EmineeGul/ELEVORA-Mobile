import 'dart:convert';

import 'secure_store.dart';

abstract interface class FormDraftRepository {
  FormDraft? localDraft(int taskId, String kind);
}

class FormDraft {
  FormDraft(this._store, this._owner, this.isCurrent);

  final AndroidSecureStore _store;
  final String _owner;
  final bool Function() isCurrent;
  static Future<void> _tail = Future<void>.value();
  int _revision = 0;

  // Serialize reads, writes and acknowledgements across route changes.
  Future<T> _queue<T>(Future<T> Function() operation) {
    final next = _tail.then<T>((_) => operation());
    _tail = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  Future<Map<String, dynamic>?> read(int version) => _queue(() async {
    if (!isCurrent()) return null;
    final raw = await _store.readDraft('$_owner/$version');
    if (!isCurrent() || raw == null) return null;
    final draft = jsonDecode(raw) as Map<String, dynamic>;
    if (draft['version'] != version) throw const FormatException();
    return draft;
  });

  Future<void> persist(Map<String, dynamic> draft) async {
    if (!isCurrent()) return;
    final revision = ++_revision;
    final version = draft['version'] as int;
    final snapshot = jsonEncode(draft);
    await _queue(() async {
      if (revision == _revision) await _store.writeDraft('$_owner/$version', snapshot);
    });
  }

  Future<void> acknowledge(int version) =>
      _queue(() => _store.writeDraft('$_owner/$version', null));
}
