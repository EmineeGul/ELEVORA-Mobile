import 'secure_store.dart';

enum PhotoQuality {
  economy(65),
  standard(85),
  high(null);

  const PhotoQuality(this.imageQuality);
  final int? imageQuality;

  static Future<PhotoQuality> read(SecureStore store) async {
    final value = await store.read(SecureField.photoQuality);
    // Preserve the original picker output until the user chooses compression.
    return values.firstWhere((item) => item.name == value, orElse: () => high);
  }

  Future<void> save(SecureStore store) =>
      store.write(SecureField.photoQuality, name);
}
