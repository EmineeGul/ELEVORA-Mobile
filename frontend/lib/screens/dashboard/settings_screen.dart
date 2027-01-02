import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/privacy_documents.dart';
import '../../core/constants/mobile_role.dart';
import '../../core/errors/auth_failure.dart';
import '../../core/storage/photo_quality.dart';
import '../../providers/auth_provider.dart';
import '../../models/auth_models.dart';
import '../../widgets/dashboard_cards.dart';
import 'account_security_dialogs.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.profile,
    this.notificationsOnly = false,
    this.onPerformance,
    required this.preferences,
    required this.retryPreferences,
    required this.onCheckConnection,
    required this.loading,
    required this.failed,
    required this.onRefresh,
    required this.onSession,
    required this.onChangePassword,
    required this.onLogout,
  });

  final AuthProfile profile;
  final bool notificationsOnly;
  final VoidCallback? onPerformance;
  final AuthProvider preferences;
  final VoidCallback retryPreferences;
  final Future<void> Function() onCheckConnection;
  final bool loading;
  final bool failed;
  final Future<void> Function() onRefresh;
  final Future<SessionInfo> Function() onSession;
  final Future<void> Function(String, String) onChangePassword;
  final VoidCallback? onLogout;

  static const _heading = TextStyle(
    color: AppColors.navy,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );
  static const _note = TextStyle(color: AppColors.muted, fontSize: 12);
  static const _securityInfo = 'Şifrenizi kimseyle paylaşmayın. Şirket ve müşteri '
      'bilgilerini yalnızca yetkili kişilerle paylaşın. '
      'Ortak cihazlarda işiniz bittiğinde çıkış yapın.';

  @override
  Widget build(BuildContext context) {
    final enabled = !preferences.loadingPreferences && !preferences.savingPreference;
    Widget option(String key, String title) {
      final value = key == 'approvals' ? preferences.approvals : preferences.notificationOption(key);
      if (value == null) return const SizedBox.shrink();
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        title: Text(title),
        value: value,
        onChanged: enabled ? (next) => key == 'approvals'
            ? _save(context, approvals: next)
            : _save(context, option: key, value: next) : null,
      );
    }

    Widget locked(String title) => ListTile(
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      title: Text(title),
      trailing: const Icon(Icons.lock_outline, semanticLabel: 'Zorunlu', color: AppColors.muted),
    );

    final notificationSection = _section(Icons.notifications_none, 'Bildirim Tercihleri', [
      if (preferences.approvals == null ||
          ['tasks', 'sound', 'haptic', if (profile.role == MobileRole.fieldPersonnel) 'maintenance']
              .any((key) => preferences.notificationOption(key) == null))
        _unavailable('Bildirim tercihleri'),
      option('tasks', 'Yeni Görev ve Plan Değişiklikleri'),
      locked('Acil Arıza Bildirimleri'),
      if (profile.role == MobileRole.fieldPersonnel)
        option('maintenance', 'Bakım Hatırlatmaları (1 gün önce)'),
      option('approvals', 'Yönetici Onayları'),
      locked('Düzeltme Talepleri'),
      if (preferences.notificationOption('sound') != null) ...[
        const Divider(),
        const Text('Bu cihazda uygulama açıkken', style: _note),
      ],
      option('sound', 'Bildirim Sesi'),
      option('haptic', 'Titreşim'),
        ], open: true);
    if (notificationsOnly) return notificationSection;

    final name = '${profile.firstName} ${profile.lastName}';
    final initials = [profile.firstName, profile.lastName]
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .map((part) => part.characters.first)
        .join()
        .replaceAll('i', 'İ')
        .toUpperCase();
    final packageVersion = preferences.deviceStatus['version'];
    final version = packageVersion == null || packageVersion == 'unknown'
        ? const String.fromEnvironment('FLUTTER_BUILD_NAME')
        : packageVersion;
    final versionLabel = version.isEmpty ? 'Sürüm bilgisi mevcut değil' : 'Sürüm $version';
    final measuring = preferences.measuringCache;
    final bytes = preferences.cacheBytes;
    final role = switch (profile.role) {
      MobileRole.companyAdmin => 'Şirket Yöneticisi',
      MobileRole.fieldPersonnel => 'Saha Personeli',
    };
    final status = switch (profile.accountActive) {
      true => 'Aktif',
      false => 'Pasif',
      null => '—',
    };
    final quality = preferences.quality;
    final checking = loading || preferences.readingDevice;
    final updated = preferences.profileUpdatedAt;
    final local = MaterialLocalizations.of(context);

    final content = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Profil ve Ayarlar', style: _heading.copyWith(fontSize: 23)),
            ),
            const DashboardIcon(Icons.settings_outlined, AppColors.teal),
          ],
        ),
        const Text('Personel bilgilerinizi ve uygulama tercihlerinizi görüntüleyin.',
            style: _note),
        const SizedBox(height: 16),
        if (loading)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: LinearProgressIndicator(
              color: AppColors.teal,
              semanticsLabel: 'Profil yükleniyor',
            ),
          ),
        if (failed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DashboardCard(
              outlined: true,
              child: Column(
                children: [
                  const Text('Profil güncellenemedi. Bilgiler eksik veya eski olabilir.'),
                  TextButton.icon(
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            ),
          ),
        DashboardCard(
          outlined: true,
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.navy,
                    foregroundColor: AppColors.white,
                    child: Text(initials),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: _heading.copyWith(fontSize: 19)),
                        Text(role, style: const TextStyle(color: AppColors.teal)),
                        Text(profile.organizationName, style: _note),
                        const SizedBox(height: 4),
                        Text('Hesap durumu: $status', style: _note.copyWith(
                          color: profile.accountActive == true
                              ? AppColors.teal
                              : AppColors.muted,
                        )),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.mail_outline, size: 17, color: AppColors.muted),
                  const SizedBox(width: 8),
                  Expanded(child: Text(profile.email, style: _note)),
                ],
              ),
            ],
          ),
        ),
        if (onPerformance != null && profile.role == MobileRole.fieldPersonnel)
          ListTile(
            leading: const Icon(Icons.insights_rounded, color: AppColors.teal),
            title: const Text('Performansım'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onPerformance,
          ),
        const SizedBox(height: 20),
        const Row(
          children: [
            Expanded(child: Text('Çalışma Özetim', style: _heading)),
            Text('Bu ay', style: _note),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stat('Tamamlanan', Icons.task_alt, profile.monthlyCompletedTasks),
            const SizedBox(width: 8),
            _stat('Bakım', Icons.build_outlined, profile.monthlyCompletedMaintenance),
            const SizedBox(width: 8),
            _stat('Arıza/Servis', Icons.handyman_outlined,
                profile.monthlyCompletedFaultService),
          ],
        ),
        const SizedBox(height: 12),
        _section(Icons.business_outlined, 'Şirket ve Personel Bilgileri', [
          _detail('Şirket', profile.organizationName),
          _detail('Personel', name),
          _detail('E-posta', profile.email),
          _detail('Telefon', profile.phone),
          _detail('Personel Kodu', profile.personnelCode),
          _detail('Departman', profile.department),
          _detail('Pozisyon', profile.position),
          _detail('Rol', role),
          _detail('Hizmet Bölgesi', profile.serviceRegion),
          _detail('Hesap Durumu', status),
        ]),
        _section(Icons.security, 'Hesap ve Güvenlik', [
          _action('Kişisel Bilgilerim', Icons.person_outline, () {
            showDialog<void>(
              context: context,
              builder: (dialog) => AlertDialog(
                title: const Text('Kişisel Bilgilerim'),
                scrollable: true,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detail('Ad Soyad', name),
                    _detail('E-posta', profile.email),
                    _detail('Telefon', profile.phone),
                    _detail('Şirket', profile.organizationName),
                    _detail('Rol', role),
                    _detail('Hesap Durumu', status),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialog),
                    child: const Text('Kapat'),
                  ),
                ],
              ),
            );
          }),
          _action('Şifre Değiştir', Icons.lock_outline, () {
            showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => PasswordDialog(
                submit: onChangePassword,
                onExpired: onLogout,
              ),
            );
          }),
          _action('Oturum Bilgileri', Icons.devices_outlined, () {
            showDialog<void>(
              context: context,
              builder: (_) => SessionDialog(load: onSession, onExpired: onLogout),
            );
          }),
          _pending('Biyometrik Giriş', 'Biyometrik giriş henüz desteklenmiyor.'),
        ], open: true),
        notificationSection,
        _section(Icons.tune, 'Uygulama Tercihleri', [
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Uygulama Dili'),
            trailing: Text('Türkçe'),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Görünüm'),
            trailing: Text('Açık Tema'),
          ),
          if (quality == null)
            _unavailable('Fotoğraf Yükleme Kalitesi')
          else
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fotoğraf Yükleme Kalitesi'),
              subtitle: const Text('Bu cihazda yeni seçilen fotoğraflara uygulanır.'),
              onTap: enabled ? () => _selectQuality(context, quality) : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_qualityLabels[quality]!, style: _note),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          _pending('Büyük dosyaları yalnızca Wi-Fi üzerinden yükle',
              'Bağlantı türüne göre yükleme henüz desteklenmiyor.'),
        ], open: true),
        _section(Icons.phone_android, 'Cihaz İzinleri', [
          if (preferences.readingDevice) const LinearProgressIndicator(),
          _permission('Kamera', 'camera', 'Fotoğraf çekimi sistem kamerasıyla yapılır.'),
          _permission('Fotoğraflar', 'photos', 'Yalnızca seçtiğiniz fotoğraflar alınır.'),
          _permission('Dosyalar', 'files', 'Belgeler sistem dosya seçicisiyle açılır.'),
          _permission('Konum', 'location', 'Uygulama doğrudan konum erişimi istemiyor.'),
          _permission('Sistem bildirimleri', 'notifications',
              'Uygulama içi tercihlerden bağımsızdır.'),
          OutlinedButton.icon(
            onPressed: () => _managePermissions(context),
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Cihaz İzinlerini Yönet'),
          ),
        ]),
        _section(Icons.cloud_outlined, 'Bağlantı ve Veri Durumu', [
          _status('İnternet bağlantısı', preferences.readingDevice
              ? 'Kontrol ediliyor…'
              : switch (preferences.deviceStatus['internet']) {
                  'validated' => 'Bağlı',
                  'offline' => 'Aktif ağ yok',
                  'portal' => 'Ağda oturum açılması gerekiyor',
                  'unverified' => 'İnternet erişimi doğrulanamadı',
                  _ => 'Bilinmiyor',
                }),
          _status('Sunucu erişimi', _serverStatus),
          _status('Son profil güncellemesi', updated == null
              ? 'Bu oturumda henüz yok'
              : '${local.formatCompactDate(updated)} · '
                '${local.formatTimeOfDay(TimeOfDay.fromDateTime(updated))}'),
          _status('Bekleyen yüklemeler', 'Bilgi bulunmuyor'),
          if (checking) const LinearProgressIndicator(),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: checking ? null : onCheckConnection,
            icon: const Icon(Icons.sync),
            label: const Text('Bağlantıyı Kontrol Et'),
          ),
        ], open: true),
        _section(Icons.storage, 'Depolama ve Veri Kullanımı', [
          if (measuring)
            const LinearProgressIndicator(semanticsLabel: 'Önbellek ölçülüyor'),
          _status('Uygulama önbelleği', measuring
              ? 'Hesaplanıyor…'
              : bytes == null ? 'Ölçülemedi' : _formatBytes(bytes)),
          _status('Güvenle silinebilen geçici dosyalar', 'Ayrı ölçülemiyor'),
          _status('Bekleyen yüklemeler', 'Bilgi bulunmuyor'),
          TextButton.icon(
            onPressed: measuring ? null : preferences.measureCache,
            icon: const Icon(Icons.refresh),
            label: Text(bytes == null && !measuring ? 'Tekrar Dene' : 'Yeniden Ölç'),
          ),
          OutlinedButton.icon(
            onPressed: null,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Önbelleği Temizle'),
          ),
          const Text('Geçici dosyalar bekleyen yüklemelerden güvenle '
              'ayırt edilemediği için temizleme kapalıdır.', style: _note),
        ], onOpen: preferences.measureCache),
        _section(Icons.help_outline, 'Yardım ve Destek', [
          _pending('Kullanım Kılavuzu', 'Uygulamada yayımlanmış bir kılavuz bulunmuyor.'),
          _info(context, 'Sıkça Sorulan Sorular', Icons.quiz_outlined,
              'Şifremi unuttum. Ne yapmalıyım?\n'
              'Şifrenizi sıfırlamak için şirket yöneticinizle iletişime geçiniz.\n\n'
              'Şifremi değiştirirsem diğer cihazlarda ne olur?\n'
              'Şifreniz değiştiğinde tüm cihazlarda oturumunuz kapanır.\n\n'
              'Düzeltme taleplerini kapatabilir miyim?\n'
              'Zorunlu bildirimler kapatılamaz.'),
          _info(context, 'Teknik Destek', Icons.support_agent,
              'Giriş konusunda yardım almak için şirket yöneticinizle iletişime geçiniz.'),
          _pending('Yöneticimle İletişime Geç', 'Yönetici iletişim bilgileri bulunmuyor.'),
          _pending('Sorun Bildir', 'Uygulama içi sorun bildirme kanalı bulunmuyor.'),
        ]),
        _section(Icons.policy_outlined, 'Gizlilik ve Yasal Bilgiler', [
          for (final doc in privacyDocuments.entries)
            _info(context, doc.key, Icons.description_outlined, doc.value),
          _info(context, 'Veri Güvenliği Bilgilendirmesi',
              Icons.verified_user_outlined, _securityInfo),
          _action('Açık Kaynak Lisansları', Icons.description_outlined, () {
            showLicensePage(
              context: context,
              applicationName: 'ELEVORA Mobile',
              applicationVersion: versionLabel,
            );
          }),
          _info(context, 'Uygulama Hakkında', Icons.info_outline,
              'ELEVORA Mobile\n$versionLabel'),
        ]),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.teal.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.verified_user_outlined, color: AppColors.teal),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kurumsal Veri Güvenliği', style: _heading),
                    SizedBox(height: 6),
                    Text(_securityInfo),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onLogout == null ? null : () => _confirmLogout(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            backgroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.error),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            minimumSize: const Size.fromHeight(50),
          ),
          icon: const Icon(Icons.logout),
          label: const Text('Çıkış Yap'),
        ),
        const SizedBox(height: 18),
        Text(
          'ELEVORA Mobile • $versionLabel',
          textAlign: TextAlign.center,
          style: _note,
        ),
      ],
    );
    return RefreshIndicator(
      color: AppColors.teal,
      onRefresh: onRefresh,
      child: content,
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes bayt';
    var value = bytes.toDouble();
    for (final unit in const ['KiB', 'MiB', 'GiB', 'TiB']) {
      value /= 1024;
      if (value < 1024 || unit == 'TiB') {
        return "${value.toStringAsFixed(2).replaceAll('.', ',')} $unit";
      }
    }
    return '$bytes bayt';
  }

  Widget _info(BuildContext context, String title, IconData icon, String text) =>
      _action(title, icon, () {
        showDialog<void>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            title: Text(title),
            content: Text(text),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Kapat'),
              ),
            ],
          ),
        );
      });

  String get _serverStatus {
    if (loading) return 'Kontrol ediliyor…';
    return switch (preferences.profileFailure) {
      AuthFailure.invalidCredentials || AuthFailure.forbidden => 'Yetkilendirme gerekli',
      AuthFailure.timeout => 'Zaman aşımı',
      AuthFailure.connection => 'Bağlantı kurulamadı',
      AuthFailure.rateLimited => 'İstek sınırına ulaşıldı',
      AuthFailure.unavailable => 'Hizmet kullanılamıyor',
      null => preferences.profileUpdatedAt == null ? 'Bilinmiyor' : 'Son kontrol başarılı',
      _ => 'Erişim doğrulanamadı',
    };
  }

  Widget _status(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(child: Text(label, style: _note)),
        const SizedBox(width: 8),
        Flexible(child: Text(value, textAlign: TextAlign.end,
            style: _note.copyWith(color: AppColors.navy, fontWeight: FontWeight.w600))),
      ],
    ),
  );

  Widget _permission(String label, String key, String hint) {
    final value = preferences.deviceStatus[key];
    final status = switch (value) {
      'granted' => 'İzin verildi',
      'denied' => 'İzin verilmedi',
      'foreground' => 'Kullanım sırasında',
      'selected' => 'Seçili fotoğraflar',
      'unneeded' => 'Gerekmiyor',
      _ => 'Bilinmiyor',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _status(label, status),
        if (status == 'Bilinmiyor')
          const Text('Cihaz bu izin bilgisini sağlayamadı.', style: _note)
        else if (value == 'unneeded' || key == 'notifications')
          Text(hint, style: _note),
      ],
    );
  }

  Future<void> _managePermissions(BuildContext context) async {
    final opened = await preferences.openDeviceSettings();
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu cihazda uygulama ayarları açılamadı.')),
      );
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Çıkış yapılsın mı?'),
        content: const Text('Kaydedilmemiş değişiklikler kaybolabilir. '
            'Gönderilmeyi bekleyen işlemlerinizi kontrol edin. '
            'Kayıtlı veriler ve bekleyen yüklemeler silinmez.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
    if (context.mounted && confirmed == true) onLogout?.call();
  }

  Widget _action(String title, IconData icon, VoidCallback open) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: AppColors.navy),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right),
    onTap: onLogout == null ? null : open,
  );

  Widget _stat(String label, IconData icon, int? count) => Expanded(
    child: DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardIcon(icon, AppColors.teal),
          const SizedBox(height: 8),
          Text(count?.toString() ?? '—', style: _heading.copyWith(fontSize: 22)),
          Text(label, style: _note),
        ],
      ),
    ),
  );

  Widget _section(IconData icon, String title, List<Widget> rows,
      {bool open = false, VoidCallback? onOpen}) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: AppColors.border),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        key: PageStorageKey(title),
        initiallyExpanded: open,
        onExpansionChanged: (expanded) {
          if (expanded) onOpen?.call();
        },
        shape: shape,
        collapsedShape: shape,
        backgroundColor: AppColors.white,
        collapsedBackgroundColor: AppColors.white,
        leading: DashboardIcon(icon, AppColors.teal),
        title: Text(title, style: _heading.copyWith(fontSize: 14)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [const Divider(), ...rows],
      ),
    );
  }

  Widget _detail(String label, String? value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(label, style: _note), Text(value ?? 'Bilgi bulunmuyor')],
    ),
  );

  Widget _pending(String title, String explanation) => ListTile(
    enabled: false,
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    subtitle: Text(explanation, style: _note),
  );

  Widget _unavailable(String title) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    subtitle: preferences.loadingPreferences
        ? const LinearProgressIndicator()
        : const Text('Tercih okunamadı.'),
    trailing: preferences.loadingPreferences ? null : IconButton(
      tooltip: 'Tekrar Dene',
      onPressed: preferences.savingPreference ? null : retryPreferences,
      icon: const Icon(Icons.refresh),
    ),
  );

  static const _qualityLabels = {
    PhotoQuality.economy: 'Veri Tasarrufu',
    PhotoQuality.standard: 'Standart',
    PhotoQuality.high: 'Yüksek Kalite',
  };

  Future<void> _selectQuality(BuildContext context, PhotoQuality current) async {
    final choice = await showDialog<PhotoQuality>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: const Text('Fotoğraf Yükleme Kalitesi'),
        children: [
          for (final entry in _qualityLabels.entries)
            ListTile(
              title: Text(entry.value),
              selected: current == entry.key,
              trailing: current == entry.key ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(dialog, entry.key),
            ),
        ],
      ),
    );
    if (context.mounted && choice != null && choice != current) {
      await _save(context, quality: choice);
    }
  }

  Future<void> _save(BuildContext context, {bool? approvals, PhotoQuality? quality,
      String? option, bool? value}) async {
    var message = 'Tercihiniz kaydedildi.';
    try {
      if (option != null) {
        await preferences.saveNotificationOption(option, value!);
      } else {
        await preferences.savePreference(approvals: approvals, quality: quality);
      }
    } catch (error) {
      if (!context.mounted) return;
      if (error == AuthFailure.invalidCredentials) {
        onLogout?.call();
        return;
      }
      message = error is AuthFailure ? error.message : 'Tercih kaydedilemedi. Önceki değere dönüldü.';
    }
    if (!context.mounted || preferences.profile == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
