# Kalıcılık

V7 sonrasında V8__task_workflow.sql iki boş bırakılabilir görev sütunu ekler. ck_ony_3 ve ck_ony_4 yerel kararları kapsar. Önceki kayıtlar dönüştürülmez. gorevler.bitis_tarihi saha bitişi, onay_islemleri.degerlendirme_tarihi karar zamanıdır.

Görev, taslak sürümü, onay, geçmiş ve bildirim tek transaction içinde yazılır. onay_islemleri.form_surumu gönderim sırasını, bakim_form_surumu veya ariza_form_surumu kaynak formu gösterir. gonderim_icerigi formu, kontrol maddelerini, süreyi, ek üst verilerini ve malzemeleri saklar. Dosya ikilileri çoğaltılmaz. Eski karar isteği yeni gönderime uygulanamaz.
