import '../../widgets/task_operation_widgets.dart';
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
    this.onFinish,
    this.readOnly = false,
  });

  final bool readOnly;
  final TaskDetailProvider provider;
  final ValueChanged<TaskDetail> onAction;
  final ValueChanged<TaskDetail>? onStarted;
  final ValueChanged<TaskDetail>? onFinish;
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
      final cancelled = detail.item.task.status == 'iptal_edildi';
      final active = !readOnly && !cancelled &&
          detail.running &&
          const {'bakim', 'ariza', 'kontrol'}.contains(detail.item.task.type);
      final busy =
          provider.loading || provider.starting || provider.loadingHistory;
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
                  if (cancelled)
                    const Text('Görev CRM üzerinden iptal edildi. Yeni işlem yapılamaz.'),
                  if (detail.planning.startedAt case final started?)
                    TaskElapsedTime(
                      startedAt: started,
                      milliseconds: detail.milliseconds,
                      running: !cancelled && detail.running,
                    ),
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
                  provider.acceptanceFailed
                      ? 'Görev kabulü doğrulanamadı. Güncel atamayı kontrol edin.'
                      : failure == AuthFailure.conflict
                      ? failure.message
                      : 'Görevin başlatıldığı doğrulanamadı. Güncel durumu kontrol edin.',
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            ),
          if (active)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy
                          ? null
                          : () => provider.transition('pause'),
                      child: const Text('Ara Ver'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: busy
                          ? null
                          : () => (onFinish ?? onAction)(detail),
                      child: const Text(
                        'Görevi Bitir',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (detail.planning.acceptanceVersion case final version? when !readOnly && !cancelled)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Görevi Kabul Et'),
                  onPressed: busy
                      ? null
                      : () => provider.transition('accept', version: version),
                ),
              ),
            ),
          if (detail.planning.acceptedAt case final date?)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('Kabul edildi · ${MaterialLocalizations.of(context).formatShortDate(date)} '
                  '${TimeOfDay.fromDateTime(date).format(context)}'),
            ),
          if (!readOnly && !cancelled && detail.action != TaskAction.none)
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
                          : detail.paused
                          ? provider.transition('resume')
                          : detail.action == TaskAction.correct &&
                                const {'YEREL_IADE', 'CRM_IADE'}.contains(detail.item.approval)
                          ? provider.transition('revision/start')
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
                      : detail.paused
                      ? 'Göreve Devam Et'
                      : const {'YEREL_IADE', 'CRM_IADE'}.contains(detail.item.approval) &&
                            detail.action == TaskAction.correct
                      ? 'Revizyona Başla'
                      : active
                      ? 'İşlem Formunu Aç'
                      : detail.action.label,
                ),
              ),
            ),
        ],
      );
    },
  );
}
