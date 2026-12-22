enum AuthFailure implements Exception {
  initialPassword('İlk giriş için geçici şifrenizi değiştirin.'),
  passwordPolicy('Geçici şifreden farklı, şirketin şifre kurallarına uygun bir şifre seçin.'),
  invalidInput('Giriş bilgilerinizi kontrol ediniz.'),
  invalidCredentials('E-posta adresiniz veya şifreniz hatalı.'),
  forbidden('Bu uygulamaya erişim yetkiniz bulunmamaktadır.'),
  connection('İnternet bağlantınızı kontrol ediniz.'),
  timeout('Bağlantı zaman aşımına uğradı. Lütfen tekrar deneyiniz.'),
  rateLimited(
    'Çok fazla giriş denemesi yaptınız. Lütfen daha sonra tekrar deneyiniz.',
  ),
  unavailable(
    'Giriş hizmeti şu anda kullanılamıyor. Lütfen daha sonra tekrar deneyiniz.',
  ),
  notFound('Görev bulunamadı veya artık bu göreve erişiminiz yok.'),
  conflict('Görevin durumu değişti veya görev şu anda başlatılamıyor.'),
  unexpected('Beklenmeyen bir hata oluştu. Lütfen tekrar deneyiniz.');

  const AuthFailure(this.message);

  final String message;

  static AuthFailure fromStatus(int status) => switch (status) {
    400 => invalidInput,
    401 => invalidCredentials,
    403 => forbidden,
    404 => notFound,
    409 => conflict,
    429 => rateLimited,
    503 => unavailable,
    _ => unexpected,
  };
}
