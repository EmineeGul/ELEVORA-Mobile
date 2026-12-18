import 'package:flutter/material.dart';
import '../core/utils/turkish_search.dart';
import '../core/errors/auth_failure.dart';
import '../repositories/material_repository.dart';
import '../repositories/attachment_repository.dart';
import '../services/attachment_picker.dart';

int? thousandths(String input, bool divisible) {
  final value = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,9}(\.\d{1,3})?$').hasMatch(value)) return null;
  final parts = value.split('.');
  final number =
      int.parse(parts.first) * 1000 +
      (parts.length == 1 ? 0 : int.parse(parts.last.padRight(3, '0')));
  return number == 0 || !divisible && number % 1000 != 0 ? null : number;
}

String quantityText(int value) =>
    '${value ~/ 1000}.${(value % 1000).toString().padLeft(3, '0')}'
        .replaceFirst(RegExp(r'\.?0+$'), '')
        .replaceAll('.', ',');

class MaterialManagementProvider extends ChangeNotifier {
  MaterialManagementProvider(this.repo);
  final MaterialRepository repo;
  Fields? data, pending;
  bool busy = false;
  String? error;
  String query = '', category = '', kind = '';
  int sort = 0;
  DateTime? day;
  bool get editable => data?['editable'] == true && !busy;
  bool? get used => data?['used'];
  List<Fields> entries(String key) =>
      (data?[key] as List? ?? []).cast<Fields>();
  List<Fields> get rows => entries('rows');
  List<Fields> get usage => rows.where((r) => r['kind'] != 'NEED').toList();
  List<Fields> get needs => rows.where((r) => r['kind'] == 'NEED').toList();
  List<Fields> get catalog => entries('catalog');
  Fields catalogOf(Fields row) =>
      catalog.where((e) => e['id'] == row['catalogId']).firstOrNull ??
      {'name': row['name'], 'unit': row['unit'], 'category': '', 'code': ''};
  int get replacements => usage.where((r) => r['kind'] == 'PART').length;
  int get types => usage.map((r) => r['catalogId'] ?? r['name']).toSet().length;
  String get totals {
    final totals = <String, int>{};
    for (final row in usage) {
      final unit = row['unit'];
      totals[unit] =
          (totals[unit] ?? 0) + thousandths(row['quantity'].toString(), true)!;
    }
    return totals.entries
        .map((e) => '${quantityText(e.value)} ${e.key}')
        .join(' · ');
  }

  String get summary =>
      '$types çeşit · $replacements değişim · ${needs.length} ihtiyaç\n$totals\n${used == null
          ? 'Kullanım belirtilmedi'
          : used!
          ? 'Malzeme kullanıldı'
          : 'Bu görevde malzeme kullanılmadı.'}';
  List<Fields> get visible {
    final result = usage.where((r) {
      final c = catalogOf(r);
      final text =
          "${c['name']} ${c['code']} ${r['kind'] == 'PART' ? 'Parça Değişimi' : 'Malzeme'}";
      return (kind.isEmpty || kind == r['kind']) &&
          (category.isEmpty || category == c['category']) &&
          turkishSearchKey(text).contains(turkishSearchKey(query)) &&
          (day == null ||
              DateUtils.isSameDay(day, DateTime.parse(r['created']).toLocal()));
    }).toList();
    if (sort != 0) {
      final k = sort == 1 ? 'name' : 'category';
      result.sort((a, b) => catalogOf(a)[k].compareTo(catalogOf(b)[k]));
    }
    return result;
  }

  Future<bool> load([Fields? change]) async {
    if (busy) return false;
    if (change != null) {
      pending = {
        ...change,
        'requestId': requestKey(),
        'version': data!['version'],
      }..removeWhere((k, v) => v == null);
    }
    busy = true;
    error = null;
    notifyListeners();
    try {
      data = await repo.fetch(pending);
      pending = null;
      return true;
    } catch (e) {
      error = switch (e) {
        AuthFailure.conflict =>
          'Kayıt değişti veya seri numarası kullanımda. Listeyi yenileyin.',
        AuthFailure.invalidInput =>
          'Miktar, seri, parça veya fotoğraf bilgilerini kontrol edin.',
        AuthFailure f => f.message,
        _ => 'Malzeme bilgileri kaydedilemedi. Tekrar deneyiniz.',
      };
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
