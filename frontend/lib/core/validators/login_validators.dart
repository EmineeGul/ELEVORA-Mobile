abstract final class LoginValidators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'E-posta adresinizi giriniz.';
    if (email.length > 254 || !_email.hasMatch(email)) {
      return 'Geçerli bir e-posta adresi giriniz.';
    }
    return null;
  }

  static String? password(String? value) =>
      value == null || value.isEmpty ? 'Şifrenizi giriniz.' : null;
}
