import 'package:elevora_mobile/core/utils/turkish_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Türkçe harfler ve ayrıştırılmış Unicode aynı arama anahtarını verir',
    () {
      for (final entry in {
        ' Bakım ': 'bakim',
        'BAKIM': 'bakim',
        'Arıza': 'ariza',
        'Güvenlik': 'guvenlik',
        'Değişim': 'degisim',
        'Ölçüm': 'olcum',
        'Şirket': 'sirket',
        'Çalışma': 'calisma',
        'İstanbul': 'istanbul',
        'Işık': 'isik',
        'C\u0327G\u0306I\u0307O\u0308S\u0327U\u0308': 'cgiosu',
        '  ': '',
      }.entries) {
        expect(turkishSearchKey(entry.key), entry.value);
      }
    },
  );
}
