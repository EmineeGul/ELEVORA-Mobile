import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import '../core/network/api_client.dart';

class ApprovalHistoryApi {
  const ApprovalHistoryApi(this.client);
  final ApiClient client;
  Future<Object?> get(String token, String path, Map<String, String> params) =>
      client.send(
        'GET',
        '/api/tasks/$path',
        bearer: token,
        expectedStatus: 200,
        queryParameters: params,
        maxResponseBytes: 8 * 1024 * 1024,
      );

  Future<Uint8List> pdf(
    String token,
    int task,
    int submission,
    String decision,
  ) => client.downloadPdf('/api/tasks/$task/reports/$submission/pdf', token, {
    'decision': decision,
  });

  Future<bool> save(
    Uint8List bytes,
    int task,
    int submission,
    String decision,
  ) async {
    final uri = await FilePicker.saveFile(
      dialogTitle: 'Servis raporunu kaydet',
      mimeType: 'application/pdf',
      fileName: 'rapor-$task-$submission-$decision.pdf',
      bytes: bytes,
    );
    return uri != null;
  }
}
