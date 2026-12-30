enum AuthFailure implements Exception {
  initialPassword('İlk giriş için geçici şifrenizi değiştirin.'),
  passwordPolicy('Geçici şifreden farklı, şirketin şifre kurallarına uygun bir şifre seçin.'),
  invalidInput('Giriş bilgilerinizi kontrol ediniz.'),
  invalidCredentials('E-posta adresiniz veya şifreniz hatalı.'),
  sessionRejected('Oturumunuz sona erdi. Lütfen tekrar giriş yapın.'),
  logoutUnconfirmed(
    'Bu cihazdan çıkış yapıldı. Sunucudaki oturumun kapatıldığı doğrulanamadı. '
    'Bekleyen iptal kaydı varsa uygulama açıkken tekrar denenecek.',
  ),
  logoutStorage('Cihazdaki oturum bilgilerinin temizlendiği doğrulanamadı.'),
  verificationFailed('Oturum doğrulanamadı. Lütfen daha sonra tekrar deneyin.'),
  refreshUncertain(
    'Oturum yenileme sonucu alınamadı. Bağlantınızı kontrol edip yeniden giriş yapın.',
  ),
  forbidden('Bu işlem için erişim yetkiniz bulunmamaktadır.'),
  connection('İnternet bağlantınızı kontrol ediniz.'),
  timeout('Bağlantı zaman aşımına uğradı. Lütfen tekrar deneyiniz.'),
  rateLimited(
    'Çok fazla giriş denemesi yaptınız. Lütfen daha sonra tekrar deneyiniz.',
  ),
  unavailable(
    'Hizmet şu anda kullanılamıyor. Lütfen daha sonra tekrar deneyiniz.',
  ),
  notFound('Görev bulunamadı veya artık bu göreve erişiminiz yok.'),
  conflict('Görevin durumu değişti veya görev şu anda başlatılamıyor.'),
  unexpected('Beklenmeyen bir hata oluştu. Lütfen tekrar deneyiniz.');

  const AuthFailure(this.message);

  final String message;

  bool get isTemporary => this == connection || this == timeout ||
      this == unavailable || this == rateLimited || this == refreshUncertain ||
      this == verificationFailed;

  static AuthFailure fromStatus(int status) => switch (status) {
    400 => invalidInput,
    401 => invalidCredentials,
    403 => forbidden,
    404 => notFound,
    408 => timeout,
    409 => conflict,
    429 => rateLimited,
    500 => unexpected,
    >= 500 && < 600 => unavailable,
    _ => unexpected,
  };
}
