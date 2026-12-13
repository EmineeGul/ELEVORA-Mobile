import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import 'dashboard_task_cards.dart';

Color taskPriorityColor(String priority) => switch (priority) {
  'kritik' => AppColors.error,
  'yuksek' => AppColors.warning,
  _ => AppColors.muted,
};

Color taskStatusColor(String status) => switch (status) {
  'tamamlandi' || 'kapatildi' => AppColors.success,
  'devam_ediyor' || 'sorun_devam_ediyor' => AppColors.info,
  'onay_bekliyor' => AppColors.teal,
  'iptal_edildi' => AppColors.muted,
  _ => AppColors.warning,
};

IconData taskTypeIcon(String type) => switch (type) {
  'bakim' => Icons.build_outlined,
  'ariza' => Icons.warning_amber_outlined,
  _ => Icons.fact_check_outlined,
};

String formatTaskDate(DateTime date) =>
    '${date.day} ${turkishMonths[date.month - 1]} ${date.year} • '
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
