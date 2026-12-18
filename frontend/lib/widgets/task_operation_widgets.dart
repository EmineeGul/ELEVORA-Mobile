import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class TaskOperationCard extends StatelessWidget {
  const TaskOperationCard(this.title, this.children, {super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.white,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    ),
  );
}

class TaskElapsedTime extends StatefulWidget {
  const TaskElapsedTime({
    required this.startedAt,
    this.style,
    this.milliseconds = 0,
    this.running = false,
    super.key,
  });
  final DateTime startedAt;
  final TextStyle? style;
  final int milliseconds;
  final bool running;

  @override
  State<TaskElapsedTime> createState() => _TaskElapsedTimeState();
}

class _TaskElapsedTimeState extends State<TaskElapsedTime> {
  Timer? _timer;
  final _watch = Stopwatch();
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.valuesOf(context).enabled;
    _schedule();
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(TaskElapsedTime oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.running != widget.running ||
        oldWidget.milliseconds != widget.milliseconds ||
        oldWidget.startedAt != widget.startedAt) {
      _sync();
    }
  }

  void _sync() {
    _watch
      ..stop()
      ..reset();
    if (widget.running) _watch.start();
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (widget.running && _visible) {
      _timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    }
  }

  @override
  void dispose() {
    _watch.stop();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seconds = (widget.milliseconds + _watch.elapsedMilliseconds) ~/ 1000;
    final elapsed = seconds < 0 ? 0 : seconds;
    final label = [
      elapsed ~/ 3600,
      elapsed ~/ 60 % 60,
      elapsed % 60,
    ].map((part) => part.toString().padLeft(2, '0')).join(':');
    return Text(
      label,
      style: widget.style ?? Theme.of(context).textTheme.headlineSmall,
    );
  }
}

Future<bool> confirmTaskSubmission(
  BuildContext context,
  List<String> errors,
) async {
  final ready = errors.isEmpty;
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          scrollable: true,
          title: Text(
            ready ? 'Görevi Bitir ve Onaya Gönder' : 'Eksik işlem bilgileri',
          ),
          content: Text(
            ready
                ? 'Görevinizi bitirmek ve yönetici onayına göndermek istediğinizden emin misiniz? Gönderim tamamlandığında çalışma süreniz durdurulacak ve görev yönetici incelemesine alınacaktır.'
                : errors.map((error) => '• $error').join('\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(ready ? 'Vazgeç' : 'Forma Dön'),
            ),
            if (ready)
              FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Onaya Gönder'),
              ),
          ],
        ),
      ) ??
      false;
}
