import 'package:flutter/material.dart';
import '../core/utils/turkish_search.dart';
import '../repositories/attachment_repository.dart';
import '../core/errors/auth_failure.dart';

const maintenanceCategories = {
  'ONCESI': 'Bakım Öncesi',
  'BAKIM': 'Bakım Sırasında',
  'SONRASI': 'Bakım Sonrası',
  'UYGUNSUZLUK': 'Uygunsuzluk',
};
const interventionCategories = {
  'MUDAHALE_ONCESI': 'Müdahale Öncesi',
  'TESPIT': 'Arıza Tespiti',
  'MUDAHALE': 'Müdahale Sırasında',
  'PARCA': 'Parça Değişimi',
  'MUDAHALE_SONRASI': 'Müdahale Sonrası',
};
const documentCategories = {
  'TEKNIK': 'Teknik Doküman',
  'TEST': 'Ölçüm ve Test Belgesi',
  'SERVIS': 'Servis Formu',
  'BAKIM_BELGESI': 'Bakım Belgesi',
  'PARCA_BELGESI': 'Parça Belgesi',
  'DIGER': 'Diğer',
};
Map<String, String> categories(bool maintenance, bool pdf) => pdf
    ? documentCategories
    : {
        ...maintenance ? maintenanceCategories : interventionCategories,
        'GENEL': 'Genel Durum',
        'DIGER': 'Diğer',
      };
bool document(Fields f) => f['mime'] == 'application/pdf';
String dateOf(Fields f) =>
    DateTime.parse(f['created']).toLocal().toString().substring(0, 16);
String fileError(Object e) => e is AuthFailure
    ? e.message
    : e is String
    ? e
    : 'Dosya işlemi başarısız oldu. Tekrar deneyin.';

class AttachmentProvider extends ChangeNotifier {
  AttachmentProvider(this.repo);
  final AttachmentRepository repo;
  List<Fields> files = [], items = [];
  bool busy = false, loaded = false, editable = false;
  int limit = 0, tab = 0, sort = 0;
  String query = '', category = '', status = '';
  DateTime? date;
  String? error;
  final pending = <PendingAttachment>[];
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
  final failed = <String>{};
  final selectedAt = <String, DateTime>{};
  String? uploading;
  String stateOf(Upload file) => uploading == file.key
      ? 'Yükleniyor'
      : failed.contains(file.key)
      ? 'Yükleme Başarısız'
      : 'Yükleme Bekliyor';
  bool showPending(Upload file, Fields fields) =>
      (status.isEmpty || status == stateOf(file)) &&
      match({
        ...fields,
        'mime': file.mime,
        'name': file.name,
        'created': (selectedAt[file.key] ?? DateTime.now()).toIso8601String(),
      });
  Future<void> send(({Upload upload, Fields fields}) job) async {
    if (_disposed) throw AuthFailure.verificationFailed;
    final key = job.upload.key;
    uploading = key;
    notifyListeners();
    try {
      await repo.save(job.fields, upload: job.upload);
      pending.remove(job);
      selectedAt.remove(key);
      failed.remove(key);
    } catch (_) {
      failed.add(key);
      rethrow;
    } finally {
      uploading = null;
    }
  }

  int get docs => files.where(document).length;
  int get photos => files.length - docs;
  String get summary => '$photos fotoğraf ve $docs belge kaydedildi.';
  bool match(Fields f) =>
      (tab == 0 || document(f) == (tab == 2)) &&
      (category.isEmpty || category == f['category']) &&
      (date == null ||
          DateUtils.isSameDay(date, DateTime.parse(f['created']).toLocal())) &&
      turkishSearchKey(
        "${f['name']} ${f['description'] ?? ''}",
      ).contains(turkishSearchKey(query));
  List<Fields> get visible {
    final list = files.where(match).toList();
    if (sort == 2) list.sort((a, b) => a['name'].compareTo(b['name']));
    return sort == 1 ? list.reversed.toList() : list;
  }

  void clear() {
    query = category = status = '';
    date = null;
    sort = tab = 0;
  }

  Future<bool> run([Future<void> Function()? action]) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action?.call();
      if (_disposed) return false;
      final result = await repo.list();
      if (_disposed) return false;
      final source = repo;
      if (!loaded && source is TaskAttachments) {
        final saved = await source.pending();
        if (_disposed) return false;
        for (final job in saved) {
          if (selectedAt.containsKey(job.upload.key)) continue;
          pending.add(job);
          selectedAt[job.upload.key] = DateTime.now();
        }
      }
      files = (result['files'] as List).cast<Fields>();
      editable = result['editable'];
      limit = result['limit'];
      items = (result['items'] as List).cast<Fields>();
      loaded = true;
      return true;
    } catch (e) {
      error = fileError(e);
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> retry() => run(() async {
    while (pending.isNotEmpty) {
      await send(pending.first);
    }
  });
}
