import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/constants/app_colors.dart';
import '../../core/errors/auth_failure.dart';
import '../../repositories/task_repository.dart';
import '../../models/elevator_identity.dart';
import 'elevator_identity_screen.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({
    super.key,
    required this.repository,
    required this.onClose,
    required this.onExpired,
    required this.onResolved,
    required this.onTask,
  });

  final MobileTaskRepository repository;
  final VoidCallback onClose;
  final ValueChanged<int> onTask;
  final VoidCallback onExpired;
  final void Function(int customer, int elevator) onResolved;

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> with WidgetsBindingObserver {
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (!_paused && !_locked) {
        setState(() {
          _paused = true;
          _attempt++;
        });
      }
    } else if (state == AppLifecycleState.resumed && _paused) {
      setState(() => _paused = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  static final _format = RegExp(
    r'^ELEVORA:1:[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );
  bool _locked = false;
  ElevatorIdentity? _identity;
  String? _retryCode;
  String? _message;
  int _attempt = 0;

  void _retry() => setState(() {
    _attempt++;
    _locked = false;
    _retryCode = null;
    _message = null;
  });

  Future<void> _detect(BarcodeCapture capture, int attempt) async {
    if (!mounted || _locked || attempt != _attempt || capture.barcodes.isEmpty) return;
    final code = capture.barcodes.length == 1 ? capture.barcodes.single.rawValue : null;
    setState(() => _locked = true);
    if (code == null || code.length != 46 || !_format.hasMatch(code)) {
      setState(() => _message = 'Tek bir geçerli ELEVORA QR kodu okutun.');
      return;
    }
    await _resolve(code, attempt);
  }

  Future<void> _resolve(String code, int attempt) async {
    setState(() => _message = null);
    try {
      final target = await widget.repository.resolveQr(code);
      if (mounted && attempt == _attempt) {
        setState(() => _identity = target);
      }
    } catch (error) {
      if (!mounted || attempt != _attempt) return;
      if (error == AuthFailure.invalidCredentials || error == AuthFailure.sessionRejected) {
        widget.onExpired();
        return;
      }
      _retryCode = error == AuthFailure.connection || error == AuthFailure.timeout ? code : null;
      setState(() => _message = switch (error) {
        AuthFailure.invalidInput => 'ELEVORA QR kodu geçersiz.',
        AuthFailure.notFound || AuthFailure.forbidden =>
          'Asansör bulunamadı veya bu asansöre erişim yetkiniz yok.',
        AuthFailure.connection || AuthFailure.timeout =>
          'Bağlantı kurulamadı. İnternet bağlantınızı kontrol edin.',
        _ => 'QR kod doğrulanamadı. Lütfen tekrar deneyin.',
      });
    }
  }

  Widget _error(String message) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(message, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        const SizedBox(height: 16),
        if (_retryCode != null)
          FilledButton(onPressed: () => _resolve(_retryCode!, _attempt),
              child: const Text('Yeniden dene')),
        FilledButton.icon(onPressed: _retry, icon: const Icon(Icons.refresh),
            label: const Text('Tekrar tara')),
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final attempt = _attempt;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) widget.onClose();
      },
      child: _identity != null
          ? ElevatorIdentityScreen(device: _identity!, onClose: widget.onClose,
              onTask: widget.onTask,
              onCustomer: () => widget.onResolved(_identity!.customerId, _identity!.elevatorId))
          : Scaffold(
        backgroundColor: AppColors.navy,
        appBar: AppBar(
          leading: BackButton(onPressed: widget.onClose),
          title: const Text('QR Tara'),
        ),
        body: SafeArea(
          child: _paused ? const SizedBox.shrink() : _message != null ? _error(_message!) : _locked
              ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text('Asansör doğrulanıyor…', style: TextStyle(color: Colors.white)),
                ]))
              : _Camera(
                  key: ValueKey(attempt),
                  onDetect: (capture) => _detect(capture, attempt),
                  error: _error,
                ),
        ),
      ),
    );
  }
}

class _Camera extends StatefulWidget {
  const _Camera({super.key, required this.onDetect, required this.error});
  final ValueChanged<BarcodeCapture> onDetect;
  final Widget Function(String) error;

  @override
  State<_Camera> createState() => _CameraState();
}

class _CameraState extends State<_Camera> {
  final controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _torch() async {
    try {
      await controller.toggleTorch();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Flaş kullanılamıyor.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    Expanded(child: MobileScanner(
      controller: controller,
      onDetect: widget.onDetect,
      errorBuilder: (context, error) => widget.error(
        error.errorCode == MobileScannerErrorCode.permissionDenied
            ? 'Kamera izni gerekli. Cihaz ayarlarında ELEVORA için kamera iznini açıp tekrar deneyin.'
            : 'Kamera başlatılamadı. Kameranın kullanılabilir olduğunu kontrol edin.',
      ),
    )),
    Padding(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        const Expanded(child: Text('Asansörün QR kodunu kameraya gösterin.',
            style: TextStyle(color: Colors.white))),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, state, _) {
            final on = state.torchState == TorchState.on;
            return IconButton(
              tooltip: on ? 'Flaşı kapat' : 'Flaşı aç',
              color: Colors.white,
              onPressed: state.isRunning && state.torchState != TorchState.unavailable
                  ? _torch : null,
              icon: Icon(on ? Icons.flash_on : Icons.flash_off),
            );
          },
        ),
      ]),
    ),
  ]);
}
