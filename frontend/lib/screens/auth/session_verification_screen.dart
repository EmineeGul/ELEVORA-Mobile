import 'package:flutter/material.dart';

import '../../core/constants/mobile_role.dart';
import '../../providers/auth_provider.dart';

class SessionVerificationScreen extends StatelessWidget {
  const SessionVerificationScreen({
    super.key,
    required this.auth,
    required this.role,
    this.onFieldOperations,
  });

  final AuthProvider auth;
  final MobileRole role;
  final VoidCallback? onFieldOperations;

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
              if (role == MobileRole.companyAdmin &&
                  auth.profile?.role == role &&
                  onFieldOperations != null)
                OutlinedButton(
                  onPressed: auth.busy ? null : onFieldOperations,
                  child: const Text('Atanmış arıza ve servis görevlerim'),
                ),
              FilledButton(
                onPressed: auth.busy
                    ? null
                    : () async {
                        await auth.logout();
                        if (context.mounted && auth.profile == null) {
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
