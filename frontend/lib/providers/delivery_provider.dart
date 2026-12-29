import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../core/errors/auth_failure.dart';
import '../models/delivery.dart';
import '../models/service_report.dart';
import '../repositories/task_detail_repository.dart';

class DeliveryProvider extends ChangeNotifier {
  DeliveryProvider(this.id, this.repository, this.report);
  final int id;
  final DeliveryRepository repository;
  final ServiceReport report;
  Delivery? data;
  Map<String, Object> fields = {};
  bool dirty = false,
      busy = false,
      accepted = false,
      ink = false,
      expired = false,
      _closed = false,
      stale = false;
  String? error;
  int generation = 0;
  bool get unsigned => fields['unsigned'] == true;
  bool get editable => report.ready && report.errors.isEmpty && !busy && !stale && data != null;
  bool get signatureRequired => data?.raw['signatureRequired'] == true;
  bool get canSubmit => unsigned
      ? canSave && (dirty || data!.ready || data!.raw['status'] == 'DRAFT')
      : editable && !dirty && data!.ready;
  String? get reasonError {
    if (!unsigned) return null;
    if (!reasons.contains(fields['reason'])) return 'İmza alınamama nedenini seçin.';
    if (!_filled('explanation')) return 'Gerekçe açıklamasını yazın.';
    if (fields['explanation'].toString().length > 1000) {
      return 'Gerekçe açıklamasını kısaltın.';
    }
    return null;
  }
  bool _filled(String k) => fields[k]?.toString().trim().isNotEmpty == true;
  bool get canSave =>
      editable &&
      (unsigned
          ? !signatureRequired && reasonError == null
          : ink &&
                accepted &&
                _filled('name') &&
                _filled('authority') &&
                (fields['authority'] != authorities.last || _filled('other')));
  Map<String, Object> get version => {
    ...report.submission,
    'deliveryVersion': data!.raw['version'],
  };

  void edit(String key, Object value) {
    if (!editable) return;
    if (key == 'unsigned' && unsigned != value) {
      fields = {if (fields['comment'] != null) 'comment': fields['comment']!};
      ink = false;
      generation++;
    }
    if (key == 'accepted') {
      accepted = value == true;
    } else if (key == 'ink') {
      ink = value == true;
      if (!ink) accepted = false;
    } else {
      fields[key] = value;
      accepted = false;
    }
    dirty = true;
    error = null;
    notifyListeners();
  }

  void _accept(ReportMap raw) {
    if (raw['reportHash'] != report.draft['contentHash'] ||
        raw['reportVersion'] != report.draft['version']) {
      throw AuthFailure.conflict;
    }
    data = Delivery(raw);
    fields = data!.fields;
    if (signatureRequired && unsigned) fields = {};
    dirty = accepted = ink = false;
    generation++;
  }

  Future<bool> _run(Future<void> Function() work) async {
    if (busy || _closed) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await work();
      return !_closed;
    } catch (e) {
      expired = e == AuthFailure.invalidCredentials;
      stale = e == AuthFailure.conflict;
      if (expired || e == AuthFailure.forbidden || e == AuthFailure.notFound) {
        data = null;
        fields = {};
        dirty = false;
      }
      error = switch (e) {
        AuthFailure.conflict =>
          'Rapor veya teslim kaydı değişti. Rapora dönüp güncel sürümü açın.',
        AuthFailure.notFound ||
        AuthFailure.forbidden => 'Rapor bulunamadı veya erişim yetkiniz yok.',
        AuthFailure.connection || AuthFailure.timeout =>
          'Bağlantı kurulamadı. Kayıt durumunu kontrol edin.',
        _ =>
          'İşlem tamamlanamadı. Raporu, teslim bilgilerini ve imzayı kontrol edin.',
      };
      return false;
    } finally {
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  Future<bool> load() =>
      _run(() async => _accept(await repository.delivery(id)));
  Future<bool> save({
    bool draft = false,
    Future<Uint8List> Function()? draw,
  }) async {
    if (!editable || (!draft && !canSave)) return false;
    return _run(() async {
      final sign = !draft && !unsigned;
      final body = <String, Object>{
        'report': version,
        'fields': {...fields, 'unsigned': unsigned},
        'accepted': sign && accepted,
        if (sign) ...{
          'declarationVersion': data!.raw['declarationVersion'],
          'png': base64Encode(await draw!()),
        },
      };
      _accept(
        await repository.delivery(
          id,
          path: draft
              ? '/draft'
              : sign
              ? '/signature'
              : '/unsigned',
          body: body,
        ),
      );
    });
  }

  Future<Uint8List?> image() async {
    Uint8List? result;
    await _run(() async {
      final raw = await repository.delivery(
        id,
        path: '/signatures/${data!.raw['id']}/image',
      );
      result = base64Decode(raw['png']);
    });
    return result;
  }

  Future<bool> submit() async {
    if (!canSubmit) return false;
    if (unsigned && (dirty || !data!.ready) && !await save()) return false;
    if (_closed || dirty || !data!.ready) return false;
    return _run(() async {
      final detail = await repository.submitReport(id, version);
      if (detail.item.task.status != 'onay_bekliyor') {
        throw AuthFailure.unexpected;
      }
    });
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
