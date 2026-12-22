import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/errors/auth_failure.dart';
import '../../core/routes/auth_navigation.dart';
import '../../core/validators/login_validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/labeled_form_field.dart';
import '../../widgets/primary_action_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth, this.onAuthenticated});

  final AuthProvider auth;
  final AuthenticatedDestination? onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmation = TextEditingController();
  bool _changing = false;
  bool _remember = false;
  bool _hidden = true;
  bool _initializing = true;
  AuthFailure? _startupFailure;
  bool _restored = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initialize();
    });
  }

  Future<void> _initialize() async {
    if (widget.auth.busy) return;
    if (_startupFailure != null) setState(() => _startupFailure = null);
    await widget.auth.initializeLogin();
    if (!mounted) return;
    final failure = widget.auth.failure;
    if (failure != null && (failure.isTemporary || failure == AuthFailure.unexpected)) {
      setState(() => _startupFailure = failure);
      return;
    }
    await _finishInitialization();
  }

  Future<void> _finishInitialization() async {
    if (_startupFailure != null) setState(() => _startupFailure = null);
    final remembered = await widget.auth.rememberedEmail();
    if (!mounted) return;
    setState(() {
      if (remembered != null && remembered.isNotEmpty) {
        _email.text = remembered;
        _remember = true;
      }
      _initializing = false;
      _restored = widget.auth.profile != null;
    });
    if (_restored) _notifyDestination();
  }

  void _notifyDestination() {
    final profile = widget.auth.profile;
    if (profile != null) widget.onAuthenticated?.call(context, profile.role);
  }

  Future<void> _submit() async {
    if (_initializing ||
        widget.auth.busy ||
        widget.auth.profile != null ||
        !(_form.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    await widget.auth.login(
      _email.text.trim(),
      _password.text,
      rememberEmail: _remember,
      newPassword: _changing ? _newPassword.text : null,
      confirmation: _changing ? _confirmation.text : null,
    );
    if (!mounted) return;
    if (widget.auth.failure == AuthFailure.initialPassword) {
      setState(() {
        _hidden = true;
        _changing = true;
      });
      return;
    }
    if (_changing && widget.auth.failure != AuthFailure.passwordPolicy) {
      _newPassword.clear();
      _confirmation.clear();
      setState(() => _changing = false);
    }
    if (widget.auth.profile == null) return;
    TextInput.finishAutofillContext(shouldSave: false);
    _password.clear();
    setState(() => _hidden = true);
    _notifyDestination();
  }

  void _toggleRemember() {
    setState(() => _remember = !_remember);
    if (!_remember) widget.auth.forgetEmail();
  }

  void _showInfo(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _newPassword.dispose();
    _confirmation.dispose();
    _password.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (_, constraints) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
                maxWidth: AppSpacing.formMaxWidth,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  (AppSpacing.header - MediaQuery.paddingOf(context).top).clamp(
                    AppSpacing.small,
                    AppSpacing.header,
                  ),
                  AppSpacing.page,
                  AppSpacing.medium,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Brand(),
                        const SizedBox(height: AppSpacing.large),
                        if (_initializing ||
                            (_restored && widget.auth.profile != null &&
                                ModalRoute.isCurrentOf(context) == false))
                          _startupStatus()
                        else ...[
                          _welcome(context),
                          const SizedBox(height: AppSpacing.large),
                          ListenableBuilder(
                            listenable: widget.auth,
                            builder: (context, _) => _buildForm(context),
                          ),
                          const SizedBox(height: AppSpacing.page),
                          _support(context),
                          const SizedBox(height: AppSpacing.medium),
                        ],
                      ],
                    ),
                    const _Footer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _startupStatus() {
    final failure = _startupFailure;
    if (failure == null) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Oturum kontrol ediliyor'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(failure.message, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.medium),
        PrimaryActionButton(
          label: 'Tekrar Dene',
          loading: false,
          onPressed: _initialize,
          icon: Icons.refresh,
        ),
        TextButton(onPressed: _finishInitialization, child: const Text('Giriş Ekranına Dön')),
      ],
    );
  }

  Widget _welcome(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('Hoş Geldiniz', style: text.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          'Hesabınıza giriş yaparak görevlerinizi ve bakım süreçlerinizi yönetin.',
          style: text.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final auth = widget.auth;
    final signedIn = auth.profile != null;
    final enabled = !_initializing && !auth.busy && !signedIn;
    return AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledFormField(
              label: 'E-posta Adresi',
              hint: 'E-posta adresinizi giriniz',
              icon: Icons.mail_outline,
              controller: _email,
              contextMenuBuilder: _loginMenu,
              validator: LoginValidators.email,
              autofillHints: null,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: enabled && !_changing,
            ),
            const SizedBox(height: AppSpacing.medium),
            LabeledFormField(
              label: _changing ? 'Geçici Şifre' : 'Şifre',
              hint: 'Şifrenizi giriniz',
              icon: Icons.lock_outline,
              controller: _password,
              contextMenuBuilder: _loginMenu,
              validator: LoginValidators.password,
              autofillHints: null,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              enabled: enabled,
              obscureText: _hidden,
              onSubmitted: (_) => _submit(),
              trailing: IconButton(
                tooltip: _hidden ? 'Şifreyi göster' : 'Şifreyi gizle',
                onPressed: enabled
                    ? () => setState(() => _hidden = !_hidden)
                    : null,
                icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            if (_changing) ...[
              for (final confirm in [false, true]) ...[
                LabeledFormField(
                  label: confirm ? 'Yeni Şifre Tekrarı' : 'Yeni Şifre',
                  hint: confirm ? 'Yeni şifrenizi tekrar girin' : 'Yeni şifrenizi girin',
                  icon: Icons.lock_outline,
                  controller: confirm ? _confirmation : _newPassword,
                  validator: (value) {
                    if (confirm && value != _newPassword.text) return 'Şifreler eşleşmiyor.';
                    if (value == _password.text) return 'Geçici şifreden farklı bir şifre seçin.';
                    if (value != null && utf8.encode(value).length > 72) {
                      return 'Şifre UTF-8 olarak 72 baytı aşmamalıdır.';
                    }
                    return LoginValidators.password(value);
                  },
                  autofillHints: null,
                  keyboardType: TextInputType.visiblePassword,
                  textInputAction: confirm ? TextInputAction.done : TextInputAction.next,
                  enabled: enabled,
                  obscureText: true,
                  onSubmitted: confirm ? (_) => _submit() : null,
                ),
                const SizedBox(height: AppSpacing.small),
              ],
              TextButton(
                onPressed: enabled ? () {
                  _newPassword.clear();
                  _confirmation.clear();
                  _password.clear();
                  setState(() => _changing = false);
                } : null,
                child: const Text('Girişe dön'),
              ),
            ],
            _options(enabled),
            const SizedBox(height: AppSpacing.medium),
            if (auth.failure case final failure? when _changing ||
                (failure != AuthFailure.initialPassword && failure != AuthFailure.passwordPolicy))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.medium),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    failure.message,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ),
            if (signedIn)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.small),
                child: Semantics(
                  liveRegion: true,
                  child: const Text(
                    'Oturumunuz doğrulandı.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            PrimaryActionButton(
              label: signedIn ? 'Çıkış Yap' : _changing ? 'Şifreyi Değiştir ve Giriş Yap' : 'Giriş Yap',
              loading: auth.busy,
              onPressed: signedIn ? auth.logout : (enabled ? _submit : null),
              icon: signedIn ? null : Icons.arrow_forward_rounded,
            ),
          ],
        ),
      ),
    );
  }

  Widget _loginMenu(BuildContext context, EditableTextState state) {
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: state.contextMenuAnchors,
      buttonItems: state.contextMenuButtonItems.map((item) {
        final action = item.onPressed;
        if (action == null ||
            (item.type != ContextMenuButtonType.copy &&
                item.type != ContextMenuButtonType.paste)) {
          return item;
        }
        return item.copyWith(onPressed: () {
          state.hideToolbar(true);
          action();
        });
      }).toList(),
    );
  }

  Widget _options(bool enabled) => Row(
    children: [
      Expanded(
        child: MergeSemantics(
          child: Row(
            children: [
              SizedBox(
                width: 36,
                child: Checkbox(
                  value: _remember,
                  onChanged: enabled ? (_) => _toggleRemember() : null,
                ),
              ),
              Flexible(
                child: GestureDetector(
                  excludeFromSemantics: true,
                  behavior: HitTestBehavior.opaque,
                  onTap: enabled ? _toggleRemember : null,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Beni Hatırla',
                      style: TextStyle(color: AppColors.navy),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      Flexible(
        child: Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _showInfo(
              'Şifremi Unuttum',
              'Şifrenizi sıfırlamak için şirket yöneticinizle iletişime geçiniz.',
            ),
            child: const Text('Şifremi Unuttum', textAlign: TextAlign.end),
          ),
        ),
      ),
    ],
  );

  Widget _support(BuildContext context) => Column(
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          const Icon(
            Icons.support_agent_outlined,
            size: 17,
            color: AppColors.muted,
          ),
          Text(
            'Giriş yapmakta sorun mu yaşıyorsunuz?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
      TextButton(
        onPressed: () => _showInfo(
          'Destek',
          'Giriş konusunda yardım almak için şirket yöneticinizle iletişime geçiniz.',
        ),
        child: const Text(
          'Yöneticinizle iletişime geçin',
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Image.asset(
        'assets/images/elevora_logo.png',
        width: 286,
        fit: BoxFit.contain,
        semanticLabel: 'ELEVORA logosu',
      ),
      const SizedBox(height: AppSpacing.small),
      Text(
        'ELEVORA Mobile',
        style: Theme.of(context).textTheme.titleMedium,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AppSpacing.small),
      Container(
        width: 32,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.teal,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ],
  );
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => Text(
    'ELEVORA CRM\nAsansör Yönetim ve Bakım Sistemi\n© 2026 ELEVORA',
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodySmall,
  );
}
