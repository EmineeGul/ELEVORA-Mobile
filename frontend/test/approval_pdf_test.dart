import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/core/network/api_client.dart';
import 'package:elevora_mobile/services/approval_history_api.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

class _Picker extends FilePickerPlatform {
  final done = Completer<Uri?>();
  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) {
    expect(fileName, 'rapor-7-23-YEREL_ONAY.pdf');
    expect(mimeType, 'application/pdf');
    expect(bytes, isNotEmpty);
    return done.future;
  }
}

void main() {
  const api = ApprovalHistoryApi(ApiClient('https://mobile.example.test'));
  test('PDF kaydetme işlemi dosya seçicinin sonucunu bekler', () async {
    final old = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = old);
    for (final uri in [null, Uri.parse('content://test/report.pdf')]) {
      final picker = _Picker();
      FilePickerPlatform.instance = picker;
      bool? result;
      final saved = api
          .save(Uint8List.fromList([1]), 7, 23, 'YEREL_ONAY')
          .then((value) => result = value);
      await Future<void>.delayed(Duration.zero);
      expect(result, isNull);
      picker.done.complete(uri);
      await saved;
      expect(result, uri != null);
    }
  });

  test(
    'PDF taşıması kimliği ve kararı iletir, eksik yanıtı reddeder',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final paths = <String>[];
      server.listen((request) async {
        paths.add(request.uri.path);
        expect(
          request.headers.value(HttpHeaders.authorizationHeader),
          'Bearer test',
        );
        expect(
          request.headers.value(HttpHeaders.acceptHeader),
          'application/pdf',
        );
        expect(request.uri.queryParameters['decision'], 'YEREL_ONAY');
        final bytes = ascii.encode(
          paths.length == 1 ? '%PDF-1.7\n%%EOF\n' : '%PDF-1.7\ntruncated',
        );
        request.response.headers.contentType = ContentType(
          'application',
          'pdf',
        );
        request.response.contentLength = bytes.length;
        request.response.add(bytes);
        await request.response.close();
      });
      for (int i = 0; i < 2; i++) {
        final transport = HttpClient()
          ..findProxy = (_) => 'PROXY 127.0.0.1:${server.port}';
        await HttpOverrides.runZoned(() async {
          const client = ApprovalHistoryApi(ApiClient('http://10.0.2.2:8082'));
          final result = client.pdf('test', 7, 23, 'YEREL_ONAY');
          if (i == 0) {
            expect(await result, isNotEmpty);
          } else {
            await expectLater(result, throwsA(AuthFailure.unexpected));
          }
        }, createHttpClient: (_) => transport);
      }
      expect(paths, List.filled(2, '/api/tasks/7/reports/23/pdf'));
    },
  );
}
