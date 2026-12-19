import 'package:flutter/material.dart';

class TaskSearch extends StatelessWidget {
  const TaskSearch({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onSubmit,
    required this.onClear,
    this.limit = 240,
  });
  final TextEditingController controller;
  final String hint;
  final int limit;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit, onClear;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    maxLength: limit,
    textInputAction: TextInputAction.search,
    onChanged: onChanged,
    onSubmitted: (_) => onSubmit(),
    decoration: InputDecoration(
      counterText: '',
      hintText: hint,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Aramayı temizle',
              onPressed: onClear,
              icon: const Icon(Icons.close),
            ),
    ),
  );
}
