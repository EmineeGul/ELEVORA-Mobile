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
    if (state == AppLifecycleState.resumed) {
      if (_paused) setState(() => _paused = false);
      return;
    }
    // Permission prompts can temporarily make the app inactive.
    if (_paused || state == AppLifecycleState.inactive) return;
    setState(() {
      _paused = true;
      _attempt++;
      _identity = null;
      _retryCode = null;
      _message = null;
      _locked = _pending;
    });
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
  bool _pending = false;
  ElevatorIdentity? _identity;
  String? _retryCode;
  String? _message;
  int _attempt = 0;

  void _retry(int attempt) {
    if (!mounted || _pending || _paused || attempt != _attempt) return;
    setState(() {
      _attempt++;
      _locked = false;
      _retryCode = null;
      _message = null;
    });
  }

  Future<void> _detect(BarcodeCapture capture, int attempt) async {
    if (!mounted || _paused || _locked || attempt != _attempt || capture.barcodes.isEmpty ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    final code = capture.barcodes.length == 1 ? capture.barcodes.single.rawValue : null;
    setState(() => _locked = true);
    if (code == null || code.length != 46 || !_format.hasMatch(code)) {
      setState(() => _message = 'Tek bir geçerli ELEVORA QR kodu okutun.');
      return;
    }
    await _resolve(code, attempt);
  }

  Future<void> _resolve(String code, int attempt) async {
    if (!mounted || _paused || _pending || attempt != _attempt || _identity != null) return;
    setState(() {
      _pending = true;
      _retryCode = null;
      _message = null;
    });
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
      if (error == AuthFailure.connection || error == AuthFailure.timeout ||
          error == AuthFailure.unavailable) {
        _retryCode = code;
      }
      setState(() => _message = switch (error) {
        AuthFailure.invalidInput => 'ELEVORA QR kodu geçersiz.',
        AuthFailure.notFound || AuthFailure.forbidden =>
          'Asansör bulunamadı veya bu asansöre erişim yetkiniz yok.',
        AuthFailure.connection || AuthFailure.timeout =>
          'Bağlantı kurulamadı. İnternet bağlantınızı kontrol edin.',
        AuthFailure.unavailable => 'Hizmete şu anda ulaşılamıyor. Lütfen tekrar deneyin.',
        _ => 'QR kod doğrulanamadı. Lütfen tekrar deneyin.',
      });
    } finally {
      _pending = false;
      if (mounted && attempt != _attempt) setState(() => _locked = false);
    }
  }

  Widget _error(String message) {
    final attempt = _attempt;
    final retryCode = _retryCode;
    return Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(message, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        const SizedBox(height: 16),
        if (retryCode != null)
          FilledButton(onPressed: () => _resolve(retryCode, attempt),
              child: const Text('Yeniden dene')),
        FilledButton.icon(onPressed: () => _retry(attempt), icon: const Icon(Icons.refresh),
            label: const Text('Tekrar tara')),
      ]),
    ),
  );

  }

  @override
  Widget build(BuildContext context) {
    final attempt = _attempt;
    final device = _identity;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) widget.onClose();
      },
      child: device != null
          ? ElevatorIdentityScreen(device: device, onClose: widget.onClose,
              onTask: (id) {
                if (mounted && attempt == _attempt) widget.onTask(id);
              },
              onCustomer: () {
                if (mounted && attempt == _attempt) widget.onResolved(device.customerId, device.elevatorId);
              })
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
  final controller = MobileScannerController(
    autoStart: false,
    formats: const [BarcodeFormat.qrCode],
  );
  static Future<void> _cameraQueue = Future<void>.value();
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _cameraQueue = _cameraQueue.then((_) async {
        if (!mounted) return;
        try {
          await controller.start();
        } catch (_) {
          _fail();
        }
      });
    });
  }

  void _fail() {
    if (mounted && !_failed) {
      setState(() => _failed = true);
      _release();
    }
  }

  void _release() {
    _cameraQueue = _cameraQueue.then((_) async {
      try {
        await controller.stop();
      } finally {
        await controller.dispose();
      }
    }).catchError((Object _) {
      // Allow the next camera instance to initialize after a platform failure.
    });
  }

  @override
  void dispose() {
    if (!_failed) _release();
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
  Widget build(BuildContext context) => _failed
      ? widget.error('Kamera bağlantısı kesildi. Lütfen tekrar deneyin.')
      : Column(children: [
    Expanded(child: MobileScanner(
      controller: controller,
      onDetect: (capture) {
        if (mounted && !_failed) widget.onDetect(capture);
      },
      onDetectError: (_, _) => _fail(),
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
