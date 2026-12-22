import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/errors/auth_failure.dart';
import '../../models/auth_models.dart';

bool _expired(Object error) => error == AuthFailure.invalidCredentials;

class PasswordDialog extends StatefulWidget {
  const PasswordDialog({super.key, required this.submit, required this.onExpired});

  final Future<void> Function(String, String) submit;
  final VoidCallback? onExpired;

  @override
  State<PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  final _visible = <TextEditingController>{};
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  String? _validate(TextEditingController field) {
    final value = field.text;
    if (value.trim().isEmpty) return 'Bu alanı doldurun.';
    if (utf8.encode(value).length > 72) return 'En fazla 72 UTF-8 baytı kullanın.';
    if (field == _next) {
      if (value.length < 8) return 'En az 8 karakter girin.';
      if (value == _current.text) return 'Mevcut şifrenizden farklı bir şifre girin.';
    }
    if (field == _repeat && value != _next.text) return 'Şifreler eşleşmiyor.';
    return null;
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _visible.clear();
      _error = null;
    });
    try {
      await widget.submit(_current.text, _next.text);
    } catch (error) {
      if (!mounted) return;
      if (_expired(error)) {
        widget.onExpired?.call();
        return;
      }
      if (error is! AuthFailure || !error.isTemporary) _current.clear();
      setState(() {
        _saving = false;
        _error = switch (error) {
          AuthFailure.conflict => 'Mevcut şifreniz hatalı.',
          AuthFailure.invalidInput => 'Şifre kurallarını kontrol edin.',
          AuthFailure.rateLimited => 'Çok fazla deneme yaptınız. Biraz bekleyin.',
          AuthFailure.timeout || AuthFailure.connection =>
            'Sonuç doğrulanamadı. Bağlantınızı kontrol edin. '
            'Oturum kapandıysa yeni şifrenizle giriş yapmayı deneyin.',
          AuthFailure failure => failure.message,
          _ => 'Şifre değiştirilemedi. Lütfen tekrar deneyin.',
        };
      });
    }
  }

  Widget _field(String label, TextEditingController field) {
    final visible = _visible.contains(field);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: field,
        enabled: !_saving,
        obscureText: !visible,
        keyboardType: TextInputType.visiblePassword,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        autofillHints: null,
        validator: (_) => _validate(field),
        textInputAction: field == _repeat ? TextInputAction.done : TextInputAction.next,
        decoration: InputDecoration(
          labelText: label,
          errorMaxLines: 3,
          suffixIcon: IconButton(
            tooltip: visible ? 'Şifreyi gizle' : 'Şifreyi göster',
            icon: Icon(visible ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: _saving ? null : () => setState(() {
              if (!_visible.remove(field)) _visible.add(field);
            }),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      title: const Text('Şifre Değiştir'),
      content: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('En az 8 karakter ve en fazla 72 UTF-8 baytı kullanın. '
                'Şifreniz değiştiğinde tüm cihazlarda oturumunuz kapanır.'),
            const SizedBox(height: 18),
            _field('Mevcut şifre', _current),
            _field('Yeni şifre', _next),
            _field('Yeni şifre tekrar', _repeat),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            if (_saving) const LinearProgressIndicator(semanticsLabel: 'Şifre değiştiriliyor'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: const Text('Şifreyi Değiştir'),
        ),
      ],
    ),
  );
}

class SessionDialog extends StatefulWidget {
  const SessionDialog({super.key, required this.load, required this.onExpired});

  final Future<SessionInfo> Function() load;
  final VoidCallback? onExpired;

  @override
  State<SessionDialog> createState() => _SessionDialogState();
}

class _SessionDialogState extends State<SessionDialog> {
  SessionInfo? _session;
  String? _failure;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_failure != null) setState(() => _failure = null);
    try {
      final info = await widget.load();
      if (mounted) setState(() => _session = info);
    } catch (error) {
      if (!mounted) return;
      if (_expired(error)) {
        widget.onExpired?.call();
        return;
      }
      setState(() => _failure = error is AuthFailure
          ? error.message : 'Oturum bilgileri alınamadı.');
    }
  }

  String? _date(DateTime? date) {
    if (date == null) return null;
    final local = MaterialLocalizations.of(context);
    return '${local.formatMediumDate(date)} · ${local.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
  }

  Widget _row(String label, String? value) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: Text(value ?? 'Bilgi bulunmuyor'),
  );

  @override
  Widget build(BuildContext context) {
    final info = _session;
    return AlertDialog(
      scrollable: true,
      title: const Text('Oturum Bilgileri'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (info != null) ...[
            _row('Cihaz', info.deviceName),
            _row('Platform', info.platform),
            _row('İşletim sistemi sürümü', info.osVersion),
            _row('Uygulama sürümü', info.appVersion),
            const Divider(),
            const Text('Saatler cihazınızın yerel saatine göredir.'),
            _row('Oturum başlangıcı', _date(info.startedAt)),
            _row('Son giriş veya yenileme', _date(info.lastSeenAt)),
            _row('Yenilenmezse oturum bitişi', _date(info.expiresAt)),
          ] else if (_failure case final message?) ...[
            Text(message),
            TextButton(onPressed: _load, child: const Text('Tekrar Dene')),
          ] else
            const LinearProgressIndicator(semanticsLabel: 'Oturum yükleniyor'),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Kapat')),
      ],
    );
  }
}
