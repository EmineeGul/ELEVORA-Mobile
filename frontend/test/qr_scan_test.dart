import 'dart:async';

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/models/elevator_identity.dart';
import 'package:elevora_mobile/repositories/task_repository.dart';
import 'package:elevora_mobile/screens/dashboard/qr_scan_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class _Camera extends MobileScannerPlatform {
  int releases = 0;

  @override
  Stream<BarcodeCapture?> get barcodesStream => const Stream.empty();
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Widget buildCameraView() => const SizedBox();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions options) async =>
      const MobileScannerViewAttributes(
        cameraDirection: CameraFacing.back,
        currentTorchMode: TorchState.off,
        size: Size(320, 480),
      );
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {
    releases++;
  }
}

class _Requests extends Fake implements MobileTaskRepository {
  final calls = <Completer<ElevatorIdentity>>[];

  @override
  Future<ElevatorIdentity> resolveQr(String code) {
    final call = Completer<ElevatorIdentity>();
    calls.add(call);
    return call.future;
  }
}

void main() {
  testWidgets('Repeated capture and retry each send only one request', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final previous = MobileScannerPlatform.instance;
    final camera = _Camera();
    MobileScannerPlatform.instance = camera;
    addTearDown(() => MobileScannerPlatform.instance = previous);
    final requests = _Requests();
    await tester.pumpWidget(
      MaterialApp(
        home: QrScanScreen(
          repository: requests,
          onClose: () {},
          onExpired: () => fail('Unexpected logout'),
          onResolved: (_, _) => fail('Unexpected customer'),
          onTask: (_) => fail('Unexpected task'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    void capture(String code) {
      final detect = tester
          .widget<MobileScanner>(find.byType(MobileScanner))
          .onDetect!;
      final event = BarcodeCapture(barcodes: [Barcode(rawValue: code)]);
      detect(event);
      detect(event);
    }

    capture('https://example.org');
    await tester.pumpAndSettle();
    expect(requests.calls, isEmpty);
    expect(find.text('Tekrar tara'), findsOneWidget);
    expect(camera.releases, 1);
    await tester.tap(find.text('Tekrar tara'));
    await tester.pumpAndSettle();
    capture('ELEVORA:1:00000000-0000-4000-8000-000000000001');
    expect(requests.calls, hasLength(1));
    requests.calls.single.completeError(AuthFailure.timeout);
    await tester.pumpAndSettle();
    final retry = tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Yeniden dene'))
        .onPressed!;
    retry();
    retry();
    expect(requests.calls, hasLength(2));
    requests.calls.last.completeError(AuthFailure.notFound);
    await tester.pumpAndSettle();
    expect(find.textContaining('Asansör bulunamadı'), findsOneWidget);
    expect(camera.releases, 2);
  });
}
