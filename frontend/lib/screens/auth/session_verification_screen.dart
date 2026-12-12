import 'package:flutter/material.dart';

import '../../core/constants/mobile_role.dart';
import '../../providers/auth_provider.dart';

class SessionVerificationScreen extends StatelessWidget {
  const SessionVerificationScreen({
    super.key,
    required this.auth,
    required this.role,
  });

  final AuthProvider auth;
  final MobileRole role;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Oturum doğrulandı'),
      ),
      body: Center(
        child: ListenableBuilder(
          listenable: auth,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(switch (role) {
                MobileRole.companyAdmin => 'COMPANY_ADMIN',
                MobileRole.fieldPersonnel => 'FIELD_PERSONNEL',
              }),
              if (auth.failure case final failure?) Text(failure.message),
              FilledButton(
                onPressed: auth.busy
                    ? null
                    : () async {
                        await auth.logout();
                        if (context.mounted && auth.failure == null) {
                          Navigator.of(context).pop();
                        }
                      },
                child: const Text('Çıkış yap'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
