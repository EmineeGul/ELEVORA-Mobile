import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../core/storage/photo_quality.dart';
import '../core/storage/secure_store.dart';
import 'attachment_api.dart';

abstract interface class AttachmentPicker {
  Future<List<XFile>> pick(int source);
}

// XFile on Android derives its name from the cache path.
class _NamedDocument extends XFile {
  _NamedDocument(super.path, this.name);
  @override
  final String name;
}

class DeviceAttachmentPicker implements AttachmentPicker {
  const DeviceAttachmentPicker();
  @override
  Future<List<XFile>> pick(int source) async {
    if (source == 0 || source == 1) {
      final picker = ImagePicker();
      int? quality;
      try {
        quality = (await PhotoQuality.read(const AndroidSecureStore())).imageQuality;
      } catch (_) {
        // Storage failure must not block capturing task evidence.
        quality = null;
      }
      if (source == 1) return picker.pickMultiImage(imageQuality: quality);
      return [?await picker.pickImage(source: ImageSource.camera, imageQuality: quality)];
    }
    final documents = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    return [
      for (final file in documents)
        if (file.path != null) _NamedDocument(file.path!, file.name),
    ];
  }
}

String requestKey() {
  final random = Random.secure();
  return [8, 4, 4, 4, 12]
      .map(
        (n) => List.generate(
          n,
          (_) => random.nextInt(16).toRadixString(16),
        ).join(),
      )
      .join('-');
}

Future<Upload> readUpload(XFile file, int limit) async {
  final size = await file.length();
  if (size == 0 || size > limit) throw 'Dosya boş veya boyut sınırını aşıyor.';
  final mime = switch (file.name.split('.').last.toLowerCase()) {
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'pdf' => 'application/pdf',
    _ => throw 'JPG, JPEG, PNG veya PDF seçin.',
  };
  return (
    name: file.name,
    mime: mime,
    bytes: await file.readAsBytes(),
    key: requestKey(),
  );
}
