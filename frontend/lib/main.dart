import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/routes/auth_navigation.dart';
import 'core/storage/secure_store.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'repositories/auth_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/session_verification_screen.dart';
import 'services/auth_api.dart';

void main() => runApp(const ElevoraApp());

class ElevoraApp extends StatefulWidget {
  const ElevoraApp({super.key, this.repository, this.onAuthenticated});

  final AuthRepository? repository;
  final AuthenticatedDestination? onAuthenticated;

  @override
  State<ElevoraApp> createState() => _ElevoraAppState();
}

class _ElevoraAppState extends State<ElevoraApp> {
  late final _auth = AuthProvider(
    widget.repository ??
        MobileAuthRepository(
          const AuthApi(ApiClient(AppConfig.backendUrl)),
          const AndroidSecureStore(),
          backendOrigin: AppConfig.backendUrl,
        ),
  );

  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ELEVORA Mobile',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    home: LoginScreen(
      auth: _auth,
      onAuthenticated:
          widget.onAuthenticated ??
          (context, role) {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) =>
                    SessionVerificationScreen(auth: _auth, role: role),
              ),
            );
          },
    ),
  );
}
