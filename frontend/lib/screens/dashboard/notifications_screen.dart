import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/notification_page.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/notification_card.dart';
import '../../widgets/notification_filters.dart';
import '../../repositories/notification_repository.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/dashboard_cards.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.tab,
    required this.auth,
    required this.repository,
    required this.onExpired,
    required this.onUnread,
    required this.onPreferences,
  });

  final AppTab tab;
  final AuthProvider auth;
  final NotificationRepository? repository;
  final VoidCallback onExpired;
  final ValueChanged<int> onUnread;
  final Future<void> Function(BuildContext) onPreferences;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _search = TextEditingController();
  late final int _session;
  late final NotificationProvider _provider;

  void _changeSearch(String text) {
    final next = {..._provider.filters}..remove('search');
    if (text.trim().isNotEmpty) next['search'] = text.trim();
    _provider.apply(next, debounce: text.trim().isNotEmpty);
  }

  Future<void> _filters() async {
    FocusScope.of(context).unfocus();
    final next = await showNotificationFilters(context, _provider.filters);
    if (!mounted || !_current || next == null) return;
    if (next.isEmpty) _search.clear();
    _provider.apply(next);
  }

  Widget _tab(String key, String label) {
    final filters = _provider.filters;
    final active = filters['category'] ?? (filters['read'] == 'false' ? 'unread' : 'all');
    final disabled = key == 'announcements';
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        tooltip: disabled ? 'Duyuru türü henüz desteklenmiyor.' : label,
        selected: active == key,
        showCheckmark: false,
        selectedColor: AppColors.navy,
        labelStyle: TextStyle(color: active == key ? AppColors.white : AppColors.muted),
        onSelected: disabled ? null : (_) {
          final next = {...filters}..remove('category');
          if (key == 'unread') {
            next['read'] = 'false';
          } else {
            if (key == 'all' || active == 'unread') next.remove('read');
            if (key != 'all') next['category'] = key;
          }
          _provider.apply(next);
        },
      ),
    );
  }

  bool get _current => widget.auth.profile != null && widget.auth.sessionVersion == _session;

  @override
  void initState() {
    super.initState();
    _session = widget.auth.sessionVersion;
    final auth = widget.auth;
    final session = _session;
    _provider = NotificationProvider(
      widget.repository,
      () => auth.profile != null && auth.sessionVersion == session,
      widget.onExpired,
      widget.onUnread,
    )
      ..onLatestUnread = auth.observeUnread
      ..load();
  }

  @override
  void dispose() {
    _search.dispose();
    _provider.dispose();
    super.dispose();
  }

  Future<void> _settings() async {
    FocusScope.of(context).unfocus();
    await widget.onPreferences(context);
    if (mounted && _current) await _provider.load();
  }

  void _showCritical({required bool urgent}) {
    FocusScope.of(context).unfocus();
    _search.clear();
    _provider.apply(urgent ? {'category': 'urgent'} : {'actionRequired': 'true'});
  }

  Future<void> _openDetail(NotificationItem item) async {
    if (!_current || _provider.busy) return;
    final read = item.read ? Future.value(true) : _provider.setRead(item, true);
    if (item.type == 'GOREV_ATAMA' && item.taskId != null) {
      await read;
      if (mounted && _current) Navigator.pop(context, item.taskId);
      return;
    }
    final task = await showDialog<int>(
      context: context,
      builder: (dialog) => ListenableBuilder(
        listenable: widget.auth,
        builder: (_, _) => mounted && _current
            ? NotificationDetailDialog(item: item, read: read)
            : const AlertDialog(content: Text('Oturumunuz sona erdi.')),
      ),
    );
    if (mounted && _current && task != null) Navigator.pop(context, task);
  }

  Future<void> _confirmReadAll() async {
    if (!_provider.canMarkAll) return;
    FocusScope.of(context).unfocus();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Tüm bildirimler okundu işaretlensin mi?'),
        content: const Text('Filtre dışında kalanlar ve diğer sayfalardakiler dahil tüm '
            'okunmamış bildirimleriniz okundu olarak işaretlenecek. Görev durumları değişmeyecek.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Tümünü Okundu İşaretle')),
        ],
      ),
    );
    if (!mounted || !_current || confirmed != true || !_provider.canMarkAll) return;
    final success = await _provider.markAllRead();
    if (!mounted || !_current) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(success
          ? 'Tüm bildirimler okundu olarak işaretlendi.'
          : 'Bildirimler güncellenemedi. Lütfen tekrar deneyin.'),
    ));
  }

  @override
  Widget build(BuildContext context) => AppShell(
    tab: widget.tab,
    pages: const [],
    onSelected: (tab) => Navigator.pop(context, tab),
    appBar: AppBar(
      centerTitle: true,
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      leading: const BackButton(),
      title: const Text('Bildirimler'),
      actions: [
        IconButton(
          tooltip: 'Ayarlar',
          onPressed: _settings,
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    detail: ListenableBuilder(
      listenable: Listenable.merge([widget.auth, _provider]),
      builder: (_, _) => !_current
          ? const Center(child: Text('Oturumunuz sona erdi.'))
          : RefreshIndicator(onRefresh: _provider.load, child: _content()),
    ),
  );

  Widget _stat(String label, String key, IconData icon, Color color,
      {VoidCallback? onTap}) => Expanded(
    child: DashboardCard(onTap: onTap, child: Row(children: [
      DashboardIcon(icon, color),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_provider.counts[key]?.toString() ?? '—',
          style: const TextStyle(fontSize: 20, color: AppColors.navy, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ])),
    ])),
  );

  Widget _content() => ListView(
    padding: const EdgeInsets.all(16),
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      const Row(children: [
        Expanded(child: Text('Bildirim Merkezi', style: TextStyle(
          fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.navy))),
        DashboardIcon(Icons.notifications_outlined, AppColors.teal),
      ]),
      const Text('Görevlerinizi, onayları ve önemli gelişmeleri buradan takip edin.'),
      const SizedBox(height: 16),
      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _stat('Toplam Bildirim', 'total', Icons.inbox_outlined, AppColors.info),
        const SizedBox(width: 10),
        _stat('Okunmamış', 'unread', Icons.mark_email_unread_outlined, AppColors.teal),
      ])),
      const SizedBox(height: 10),
      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _stat('Acil Bildirim', 'urgent', Icons.warning_amber, AppColors.error),
        const SizedBox(width: 10),
        _stat('İşlem Gerektiren', 'actionRequired', Icons.assignment_late_outlined, AppColors.warning,
            onTap: () => _showCritical(urgent: false)),
      ])),
      if ((_provider.counts['urgent'] ?? _provider.counts['confirmedUrgent'])
          case final count? when count > 0)
        Container(
          margin: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: .08),
            border: Border.all(color: AppColors.error),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ListTile(
              leading: const Icon(Icons.warning_amber, color: AppColors.error),
              title: Text(_provider.counts['urgent'] == null
                  ? 'En az $count acil bildiriminiz var' : '$count acil bildiriminiz var',
                  style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
              subtitle: const Text('Yüksek veya kritik öncelikli açık görevlerinizi kontrol edin.'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
                onPressed: () => _showCritical(urgent: true),
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Acil Bildirimleri Gör'),
              ),
            ),
          ]),
        ),
      if (_provider.counts.isNotEmpty && (_provider.counts['urgent'] == null ||
          _provider.counts['actionRequired'] == null))
        const Text('— Tüm bildirimler için yeterli görev bilgisi yok.',
            style: TextStyle(fontSize: 12, color: AppColors.muted)),
      const SizedBox(height: 16),
      TextField(
        controller: _search,
        onChanged: _changeSearch,
        maxLength: 160,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          counterText: '',
          filled: true, fillColor: AppColors.white,
          prefixIcon: const Icon(Icons.search),
          hintText: 'Bildirimlerde ara',
          suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
            if (_provider.filters.containsKey('search'))
              IconButton(tooltip: 'Aramayı temizle', icon: const Icon(Icons.clear),
                onPressed: () {
                  _search.clear();
                  _changeSearch('');
                }),
            IconButton(
              tooltip: 'Filtreler', onPressed: _filters,
              icon: Badge(
                isLabelVisible: _provider.filters.keys.any((key) => key != 'search'),
                child: const Icon(Icons.tune),
              ),
            ),
          ]),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          _tab('all', 'Tümü'),
          _tab('unread', 'Okunmamış'),
          for (final entry in notificationCategories.entries)
            if (entry.key != 'faults' || _provider.filters['category'] == 'faults')
              _tab(entry.key, entry.value),
          _tab('announcements', 'Duyurular'),
        ]),
      ),
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('${_provider.filteredTotal ?? '—'} sonuç'),
          TextButton.icon(
            onPressed: _provider.canMarkAll ? _confirmReadAll : null,
            icon: _provider.markingAll
                ? const SizedBox.square(dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.done_all),
            label: Text(_provider.markingAll ? 'İşaretleniyor…' : 'Tümünü Okundu İşaretle'),
          ),
        ]),
      const SizedBox(height: 12),
      for (final group in _provider.groups.entries) ...[
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 10),
          child: DashboardSection(group.key),
        ),
        for (final item in group.value)
          NotificationCard(
            item, key: ValueKey(item.id),
            saving: _provider.saving == item.id,
            onOpen: _provider.busy ? null : () => _openDetail(item),
            onRead: _provider.busy ? null : (value) async {
              final success = await _provider.setRead(item, value);
              if (!success && mounted && _current) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Okunma durumu güncellenemedi. Lütfen tekrar deneyin.'),
                ));
              }
            },
          ),
      ],
      if (_provider.loading)
        const Center(child: CircularProgressIndicator())
      else if (_provider.failed) ...[
        const Center(child: Text('Bildirimler yüklenemedi.')),
        TextButton(onPressed: _provider.retry, child: const Text('Tekrar Dene')),
      ] else if (_provider.filteredTotal == 0)
        Center(child: Text(_provider.filters.isEmpty
            ? 'Henüz bildiriminiz yok.' : 'Filtrelere uygun bildirim bulunamadı.'))
      else if (_provider.result?.hasMore == true)
        OutlinedButton(
          onPressed: _provider.busy ? null : () => _provider.load(more: true),
          child: const Text('Daha Fazla Yükle'),
        ),
      const SizedBox(height: 16),
      DashboardCard(
        onTap: _settings,
        child: const Row(children: [
          Icon(Icons.tune, color: AppColors.teal),
          SizedBox(width: 10),
          Expanded(child: Text('Bildirim Tercihleri')),
          Icon(Icons.chevron_right),
        ]),
      ),
      const SizedBox(height: 12),
      Container(
        decoration: BoxDecoration(color: AppColors.teal.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.all(16),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.info_outline, color: AppColors.teal, size: 20),
            SizedBox(width: 8),
            Expanded(child: Text('Kurumsal Bilgilendirme',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.navy))),
          ]),
          SizedBox(height: 8),
          Text('Düzeltme bildirimleri zorunludur. Bildirimi okumak görevi tamamlamaz.'),
          SizedBox(height: 6),
          Text('Bildirim tercihlerinizi değiştirseniz veya cihaz bildirimlerini kapatsanız '
              'da geçmişinizi burada görebilirsiniz.'),
        ]),
      ),
    ],
  );
}
