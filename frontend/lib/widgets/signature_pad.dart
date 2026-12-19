import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class SignaturePad extends StatefulWidget {
  const SignaturePad(this.changed, {super.key});
  final ValueChanged<bool> changed;
  @override
  State<SignaturePad> createState() => SignaturePadState();
}

class SignaturePadState extends State<SignaturePad> {
  final strokes = <List<Offset>>[];
  int? pointer;
  bool valid = false;
  void clear() {
    setState(() {
      strokes.clear();
      valid = false;
      pointer = null;
    });
    widget.changed(false);
  }

  void _point(PointerEvent event, Size size) {
    if (event.pointer != pointer) return;
    final p = event.localPosition;
    setState(
      () => strokes.last.add(
        Offset(p.dx.clamp(0, size.width), p.dy.clamp(0, size.height)),
      ),
    );
    if (!valid && strokes.last.length >= 3) {
      final bounds = strokes.last.fold<Rect>(
        Rect.fromPoints(strokes.last.first, strokes.last.first),
        (r, v) => r.expandToInclude(Rect.fromPoints(v, v)),
      );
      if (bounds.width >= 16 && bounds.height >= 8) {
        valid = true;
        widget.changed(true);
      }
    }
  }

  Future<Uint8List> png() async {
    if (!valid) throw StateError('Boş imza');
    final size = context.size!;
    final scale = (2048 / size.width).clamp(0.5, 2.0);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    _Ink(strokes).paint(canvas, size);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (size.width * scale).floor(),
      (size.height * scale).floor(),
    );
    try {
      return (await image.toByteData(
        format: ui.ImageByteFormat.png,
      ))!.buffer.asUint8List();
    } finally {
      image.dispose();
      picture.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 220,
    width: double.infinity,
    child: LayoutBuilder(
      builder: (context, box) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.teal),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: RawGestureDetector(
            gestures: {
              EagerGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                    () => EagerGestureRecognizer(),
                    (_) {},
                  ),
            },
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                if (pointer != null) return;
                pointer = e.pointer;
                strokes.add([]);

                _point(e, box.biggest);
              },
              onPointerMove: (e) => _point(e, box.biggest),
              onPointerUp: (e) {
                if (e.pointer == pointer) pointer = null;
              },
              onPointerCancel: (e) {
                if (e.pointer == pointer) pointer = null;
              },
              child: CustomPaint(
                painter: _Ink(strokes),
                child: Center(
                  child: strokes.isEmpty
                      ? const Text(
                          'İmzanızı buraya atınız.',
                          style: TextStyle(color: AppColors.muted),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Ink extends CustomPainter {
  _Ink(this.strokes);
  final List<List<Offset>> strokes;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final pen = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.isNotEmpty) {
        canvas.drawPath(Path()..addPolygon(stroke, false), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_Ink old) => true;
}
