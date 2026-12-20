import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/dashboard_summary.dart';

class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.child,
    this.onTap,
    this.urgent = false,
    this.backgroundColor = AppColors.white,
    this.outlined = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final bool urgent;
  final Color backgroundColor;
  final bool outlined;

  @override
  Widget build(BuildContext context) => Material(
    color: backgroundColor,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: outlined
                ? const BorderSide(color: AppColors.border)
                : BorderSide.none,
            right: outlined
                ? const BorderSide(color: AppColors.border)
                : BorderSide.none,
            bottom: outlined
                ? const BorderSide(color: AppColors.border)
                : BorderSide.none,
            left: urgent
                ? const BorderSide(color: AppColors.error, width: 4)
                : outlined
                ? const BorderSide(color: AppColors.border)
                : BorderSide.none,
          ),
        ),
        child: Padding(padding: const EdgeInsets.all(14), child: child),
      ),
    ),
  );
}

class DashboardIcon extends StatelessWidget {
  const DashboardIcon(this.icon, this.color, {super.key});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Icon(icon, color: color, size: 18),
  );
}

class DashboardSection extends StatelessWidget {
  const DashboardSection(
    this.title, {
    super.key,
    this.action,
    this.onTap,
    this.count,
  });
  final String title;
  final String? action;
  final VoidCallback? onTap;
  final int? count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text.rich(
          TextSpan(
            text: title,
            children: [
              if (count case final value? when value > 0) ...[
                const WidgetSpan(child: SizedBox(width: 6)),
                const WidgetSpan(
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 15,
                    color: AppColors.error,
                  ),
                ),
                TextSpan(
                  text: '  $count',
                  style: const TextStyle(color: AppColors.error),
                ),
              ],
            ],
          ),
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      if (action != null) TextButton(onPressed: onTap, child: Text(action!)),
    ],
  );
}

class DashboardMessage extends StatelessWidget {
  const DashboardMessage(this.message, {super.key, this.retry});
  final String message;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) => DashboardCard(
    child: Column(
      children: [
        Text(message, style: const TextStyle(color: AppColors.muted)),
        if (retry != null)
          TextButton(onPressed: retry, child: const Text('Tekrar Dene')),
      ],
    ),
  );
}

class DashboardStat extends StatelessWidget {
  const DashboardStat(
    this.label,
    this.value,
    this.icon,
    this.color,
    this.onTap, {
    super.key,
  });
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DashboardCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            DashboardIcon(icon, color),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '$value',
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 23,
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    ),
  );
}

class DashboardProgress extends StatelessWidget {
  const DashboardProgress(this.summary, {super.key});
  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) => DashboardCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Günlük İlerleme',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              '%${(summary.progress * 100).round()}',
              style: const TextStyle(
                color: AppColors.teal,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: summary.progress,
          minHeight: 6,
          borderRadius: BorderRadius.circular(5),
          color: AppColors.teal,
          backgroundColor: AppColors.border,
        ),
        const SizedBox(height: 7),
        Text(
          '${summary.total} görevden ${summary.completed} tanesi tamamlandı.',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    ),
  );
}

class DashboardQuickAction extends StatelessWidget {
  const DashboardQuickAction(this.label, this.icon, this.onTap, {super.key});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DashboardCard(
    onTap: onTap,
    child: Row(
      children: [
        DashboardIcon(icon, AppColors.teal),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
