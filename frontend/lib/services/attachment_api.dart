import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import '../core/config/app_config.dart';
import '../core/errors/auth_failure.dart';

typedef Fields = Map<String, dynamic>;
typedef Preview = ({Uint8List bytes, int pages});
typedef Upload = ({String name, String mime, Uint8List bytes, String key});

class AttachmentApi {
  const AttachmentApi(this.base);
  final String base;
  Future<Object?> send(
    String bearer,
    String path,
    String method, {
    Fields? fields,
    Upload? upload,
    int? page,
  }) async {
    final client = HttpClient()..connectionTimeout = AppConfig.requestTimeout;
    try {
      Future<Object?> execute() async {
        final request = await client.openUrl(
          method,
          AppConfig.apiUri(
            base,
            path,
          ).replace(queryParameters: page == null ? null : {'page': '$page'}),
        );
        request.followRedirects = false;
        request.headers.set('Authorization', 'Bearer $bearer');
        if (upload != null) {
          final boundary = 'elevora-${upload.key}';
          request.headers.set(
            'Content-Type',
            'multipart/form-data; boundary=$boundary',
          );
          void write(String value) => request.add(utf8.encode(value));
          for (final entry in {...?fields, 'requestId': upload.key}.entries) {
            if (entry.value != null) {
              write(
                '--$boundary\r\nContent-Disposition: form-data; name="${entry.key}"\r\nContent-Type: text/plain; charset=UTF-8\r\n\r\n${entry.value}\r\n',
              );
            }
          }
          if (RegExp(r'["\\/\x00-\x1f]').hasMatch(upload.name)) {
            throw const FormatException();
          }
          write(
            '--$boundary\r\nContent-Disposition: form-data; name="file"; filename="${upload.name}"\r\nContent-Type: ${upload.mime}\r\n\r\n',
          );
          request.add(upload.bytes);
          write('\r\n--$boundary--\r\n');
        } else if (fields != null) {
          request.headers.contentType = ContentType.json;
          request.add(utf8.encode(jsonEncode(fields)));
        }
        final response = await request.close();
        if (response.statusCode == 204) return null;
        if (response.statusCode == 413) {
          throw 'Dosya boyutu veya kota sınırı aşıldı.';
        }
        if (response.statusCode == 400) {
          throw 'Dosya biçimini, kategoriyi ve kontrol maddesini kontrol edin.';
        }
        if (response.statusCode == 409) {
          throw 'Görev veya dosya değişti. Zorunlu son kanıt kaldırılamaz.';
        }
        if (response.statusCode != 200) {
          throw AuthFailure.fromStatus(response.statusCode);
        }
        final bytes = BytesBuilder(copy: false);
        await for (final chunk in response) {
          if (bytes.length + chunk.length > 32 * 1024 * 1024) {
            throw AuthFailure.unexpected;
          }
          bytes.add(chunk);
        }
        if (page != null) {
          return (
            bytes: bytes.takeBytes(),
            pages: int.parse(response.headers.value('X-Pages') ?? '1'),
          );
        }
        return jsonDecode(utf8.decode(bytes.takeBytes()));
      }

      return await execute().timeout(const Duration(seconds: 60));
    } on IOException {
      throw AuthFailure.connection;
    } on TimeoutException {
      throw AuthFailure.timeout;
    } finally {
      client.close(force: true);
    }
  }
}
