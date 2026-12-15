import 'package:flutter/material.dart';

class EntryExitGuard extends StatelessWidget {
  const EntryExitGuard({
    required this.child,
    required this.save,
    this.files = false,
    super.key,
  });
  final Widget child;
  final VoidCallback? save;
  final bool files;
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final result = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(
            files
                ? 'Kaydedilmemiş Dosyalar'
                : 'Kaydedilmemiş değişiklikler var',
          ),
          content: Text(
            files
                ? 'Eklediğiniz dosyalarda kaydedilmemiş değişiklikler bulunuyor. Ekrandan ayrılmadan önce değişikliklerinizi kaydetmek ister misiniz?'
                : 'Bu kaydı saklamak istiyor musunuz?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('İşleme Dön'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Kaydetmeden Çık'),
            ),
            FilledButton(
              onPressed: save == null ? null : () => Navigator.pop(c, true),
              child: const Text('Kaydet ve Çık'),
            ),
          ],
        ),
      );
      if (!context.mounted || result == null) return;
      if (result) {
        save?.call();
      } else {
        Navigator.pop(context);
      }
    },
    child: child,
  );
}
