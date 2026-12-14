import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/errors/auth_failure.dart';
import '../../models/task_detail.dart';
import '../../providers/task_detail_provider.dart';
import 'task_detail_sections.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({
    super.key,
    required this.provider,
    required this.onAction,
    required this.onReference,
    this.onStarted,
  });

  final TaskDetailProvider provider;
  final ValueChanged<TaskDetail> onAction;
  final ValueChanged<TaskDetail>? onStarted;
  final void Function(String, int) onReference;

  Future<void> _confirm(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Görevi Başlat'),
        content: const Text(
          'Bu görevi başlatmak istediğinizden emin misiniz? Göreve başlama zamanınız sistem tarafından kaydedilecektir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Görevi Başlat'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    await provider.start();
    final detail = provider.data;
    if (context.mounted &&
        detail != null &&
        provider.startFailure == null &&
        detail.action == TaskAction.resume) {
      onStarted?.call(detail);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: provider,
    builder: (context, _) {
      final detail = provider.data;
      if (detail == null) {
        if (provider.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        final failure = provider.failure;
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  failure == AuthFailure.notFound ||
                          failure == AuthFailure.forbidden
                      ? failure!.message
                      : 'Görev bilgileri yüklenemedi.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: provider.load,
                  child: const Text('Tekrar Dene'),
                ),
              ],
            ),
          ),
        );
      }
      return Column(
        children: [
          if (provider.loading) const LinearProgressIndicator(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: provider.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  TaskDetailSummary(detail),
                  const SizedBox(height: 12),
                  TaskDetailSections(detail, onReference: onReference),
                  TaskHistorySection(provider),
                ],
              ),
            ),
          ),
          if (provider.startFailure case final failure?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  failure == AuthFailure.conflict
                      ? failure.message
                      : 'Görevin başlatıldığı doğrulanamadı. Güncel durumu kontrol edin.',
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            ),
          if (detail.action != TaskAction.none)
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed:
                    provider.starting ||
                        provider.loading ||
                        provider.loadingHistory
                    ? null
                    : () => detail.action == TaskAction.start
                          ? _confirm(context)
                          : onAction(detail),
                icon: provider.starting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.arrow_forward),
                label: Text(
                  provider.starting
                      ? 'Görev başlatılıyor'
                      : detail.action.label,
                ),
              ),
            ),
        ],
      );
    },
  );
}
