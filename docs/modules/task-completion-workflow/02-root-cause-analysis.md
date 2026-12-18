# Kök neden

PDD-011 ve PDD-012 ekranlarındaki _verify, taslak ve readiness sonrasında gelecekteki özet ekranını duyuruyordu. TaskController yalnızca başlangıcı yazıyordu. Formu onaya gönderme, aralık kapatma ve karar işlemleri henüz geliştirilmemişti.

TaskElapsedTime ilk başlangıcı telefon saatinden çıkarıyordu. Durmuş bir işi açınca geçen tüm zamanı sayması ayrı bir hesaplama hatasıydı. Şimdi sunucu aktif süreyi ve çalışma durumunu birlikte döndürüyor.
