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
  const TaskElapsedTime({required this.startedAt, super.key});
  final DateTime startedAt;

  @override
  State<TaskElapsedTime> createState() => _TaskElapsedTimeState();
}

class _TaskElapsedTimeState extends State<TaskElapsedTime> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seconds = DateTime.now().difference(widget.startedAt).inSeconds;
    final elapsed = seconds < 0 ? 0 : seconds;
    final label = [
      elapsed ~/ 3600,
      elapsed ~/ 60 % 60,
      elapsed % 60,
    ].map((part) => part.toString().padLeft(2, '0')).join(':');
    return Text(label, style: Theme.of(context).textTheme.headlineSmall);
  }
}
