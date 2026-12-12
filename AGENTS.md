# ELEVORA Mobile geliştirme kuralları

1. Kod değişikliği yapmadan önce ilgili PDD dokümanlarını oku.
2. `docs/architecture/README.md` dosyasındaki mimari standartlara uy.
3. Kullanıcı tarafından onaylanmamış mimari değişiklikleri gerçekleştirme.
4. Frontend ve backend katmanlarının sorumluluklarını koru.
5. Kullanıcı talebinin kapsamı dışında işlev geliştirme.
6. Mevcut çalışan özellikleri izinsiz değiştirme.
7. Yeni bağımlılık veya teknoloji eklemeden önce kullanıcı onayı al.
8. Mevcut teknoloji sürümlerini izinsiz değiştirme.
9. Veritabanı şemasını ilgili PDD dokümanı olmadan değiştirme.
10. Mevcut CRM sistemine izinsiz müdahale etme.
11. Her resmi PDD promptunu değiştirmeden ilgili Markdown dosyasında sakla.
12. Revizyon promptlarını eski promptların üzerine yazma.
13. Gerçekleştirilen değişiklikleri ve test sonuçlarını raporla.
14. Çalıştırılmamış testleri başarılı olarak gösterme.
15. Belirsiz veya çelişkili gereksinimler bulunursa tahminde bulunmadan kullanıcıdan açıklama iste.
16. Güvenlik kontrollerini yalnızca frontend tarafına bırakma.
17. Gizli bilgileri kaynak kod veya dokümantasyonda saklama.
18. Kullanıcı istemedikçe Git commit veya push gerçekleştirme.

## Geçici süreçlerin yönetimi

Bu kurallar tüm geliştirme, test, doğrulama ve revizyon işlemlerinde geçerlidir.

19. Test veya doğrulama amacıyla başlattığın backend süreçlerini işlem tamamlandığında kapat.
20. Başlattığın Maven, Java ve diğer geçici test süreçlerinin PID değerlerini takip et.
21. İşlem başarılı olsa da başarısız olsa da başlattığın geçici süreçleri temizle.
22. Görevi tamamlamadan önce 8082 portunun durumunu kontrol et.
23. Kendi başlattığın backend sürecini açık bırakma.
24. Geliştiricinin başlattığı süreçleri izinsiz kapatma.
25. Geliştiricinin açık bıraktığı Android emülatörünü kapatma.
26. CRM projesine ait süreçlere müdahale etme.
27. Port çakışmalarını çözmek için uygulamanın port numarasını değiştirme.
28. İşlem sonundaki sonuç raporunda başlatılan geçici süreçlerin kapatılıp kapatılmadığını belirt.
