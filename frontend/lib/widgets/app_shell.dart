import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

enum AppTab {
  home('Ana Sayfa', Icons.home_outlined),
  tasks('Görevler', Icons.assignment_outlined),
  calendar('Takvim', Icons.calendar_today_outlined),
  customers('Müşteriler', Icons.groups_outlined),
  settings('Ayarlar', Icons.settings_outlined);

  const AppTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

class ElevoraAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ElevoraAppBar({
    super.key,
    required this.unread,
    required this.onNotifications,
    this.onBack,
    this.title = 'Görev Detayı',
  });
  final String title;
  final int unread;
  final VoidCallback onNotifications;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) => AppBar(
    automaticallyImplyLeading: false,
    leading: onBack == null ? null : BackButton(onPressed: onBack),
    centerTitle: onBack != null,
    shape: onBack == null
        ? null
        : const Border(bottom: BorderSide(color: AppColors.border)),
    backgroundColor: AppColors.white,
    surfaceTintColor: AppColors.white,
    title: onBack != null
        ? Text(title)
        : Row(
            children: [
              Image.asset(
                'assets/images/elevora_logo.png',
                width: 73,
                height: 32,
              ),
              const SizedBox(width: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    'Mobile',
                    style: TextStyle(fontSize: 12, color: AppColors.teal),
                  ),
                ),
              ),
            ],
          ),
    actions: [
      IconButton(
        tooltip: unread == 0
            ? 'Bildirimler'
            : 'Bildirimler ($unread okunmamış)',
        onPressed: onNotifications,
        icon: Badge(
          isLabelVisible: unread > 0,
          backgroundColor: AppColors.error,
          label: Text(unread > 99 ? '99+' : '$unread'),
          child: const Icon(
            Icons.notifications_outlined,
            color: AppColors.navy,
          ),
        ),
      ),
      const SizedBox(width: 8),
    ],
  );
}

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.tab,
    required this.onSelected,
    required this.appBar,
    required this.pages,
    this.detail,
  });
  final AppTab tab;
  final ValueChanged<AppTab> onSelected;
  final PreferredSizeWidget appBar;
  final List<Widget> pages;
  final Widget? detail;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: appBar,
    body: SafeArea(
      top: false,
      bottom: false,
      child: IndexedStack(
        index: detail == null ? tab.index : pages.length,
        children: [...pages, ?detail],
      ),
    ),
    bottomNavigationBar: Material(
      color: AppColors.white,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final item in AppTab.values)
              Expanded(
                child: Semantics(
                  selected: item == tab,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelected(item),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 7,
                        horizontal: 2,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 50,
                            height: 27,
                            decoration: BoxDecoration(
                              color: item == tab
                                  ? AppColors.teal.withValues(alpha: .14)
                                  : null,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              item.icon,
                              size: 20,
                              color: item == tab
                                  ? AppColors.teal
                                  : AppColors.muted,
                            ),
                          ),
                          Text(
                            item.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              color: item == tab
                                  ? AppColors.teal
                                  : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
