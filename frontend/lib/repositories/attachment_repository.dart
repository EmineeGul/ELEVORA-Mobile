import '../services/attachment_api.dart';
import 'auth_repository.dart';
export '../services/attachment_api.dart' show Fields, Preview, Upload;

abstract interface class AttachmentRepository {
  Future<Fields> list();
  Future<Preview> preview(String id, int page);
  Future<void> save(Fields fields, {Upload? upload, String? id});
  Future<void> remove(String id);
}

class TaskAttachments implements AttachmentRepository {
  TaskAttachments(this.api, this.auth, int task)
    : path = '/api/tasks/$task/attachments';
  final AttachmentApi api;
  final MobileAuthRepository auth;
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
    await auth.authorized(
      (token) => api.send(
        token,
        id == null ? path : '$path/$id',
        id == null ? 'POST' : 'PATCH',
        fields: fields,
        upload: upload,
      ),
    );
  }

  @override
  Future<void> remove(String id) async {
    await auth.authorized((token) => api.send(token, '$path/$id', 'DELETE'));
  }
}
