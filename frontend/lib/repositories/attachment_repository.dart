import 'dart:convert';
import '../core/storage/form_draft.dart';
import '../services/attachment_api.dart';
import '../services/attachment_picker.dart';
import 'auth_repository.dart';
export '../services/attachment_api.dart' show Fields, Preview, Upload;

abstract interface class AttachmentRepository {
  Future<Fields> list();
  Future<Preview> preview(String id, int page);
  Future<void> save(Fields fields, {Upload? upload, String? id});
  Future<void> remove(String id);
}

typedef PendingAttachment = ({Upload upload, Fields fields});

class TaskAttachments implements AttachmentRepository {
  TaskAttachments(this.api, this.auth, int task)
    : path = '/api/tasks/$task/attachments',
      _draft = auth.localDraft(task, 'attachments');
  final FormDraft? _draft;

  Future<List<PendingAttachment>> pending() async {
    final items = await _draft?.readItems();
    if (items == null || !_draft!.isCurrent()) return [];
    return [
      for (final item in items)
        (
          upload: (
            key: item['key'] as String,
            name: item['name'] as String,
            mime: item['mime'] as String,
            bytes: base64Decode(item['bytes'] as String),
          ),
          fields: item['fields'] as Fields,
        ),
    ];
  }
  final AttachmentApi api;
  final SessionAccess auth;
  final String path;
  @override
  Future<Fields> list() async =>
      await auth.authorized((token) => api.send(token, path, 'GET')) as Fields;
  @override
  Future<Preview> preview(String id, int page) async =>
      await auth.authorized(
            (token) => api.send(token, '$path/$id/preview', 'GET', page: page),
          )
          as Preview;
  @override
  Future<void> save(Fields fields, {Upload? upload, String? id}) async {
    if (upload != null && _draft != null) {
      await _draft.saveItem(upload.key, {
        'key': upload.key,
        'name': upload.name,
        'mime': upload.mime,
        'bytes': base64Encode(upload.bytes),
        'fields': fields,
      });
      await DeviceAttachmentPicker.releaseCopy(upload);
    }
    await auth.authorized(
      (token) => api.send(
        token,
        id == null ? path : '$path/$id',
        id == null ? 'POST' : 'PATCH',
        fields: fields,
        upload: upload,
      ),
    );
    if (upload != null) {
      await DeviceAttachmentPicker.releaseCopy(upload);
      await _draft?.acknowledgeItem(upload.key);
    }
  }

  @override
  Future<void> remove(String id) async {
    await auth.authorized((token) => api.send(token, '$path/$id', 'DELETE'));
  }
}
