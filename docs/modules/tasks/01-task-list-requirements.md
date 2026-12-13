# PDD-009 — Görevlerim gereksinimleri

Saha personeli kendi şirketindeki atamalarını listeler ve görevleri numara, metin, müşteri veya asansör referansıyla arar. Durum, tür, öncelik, müşteri ve tarih filtreleri sunucuya uygulanır. Kullanıcı sonuçları önceliğe veya planlanan tarihe göre sıralar ve sayfalı olarak yükler.

| Gereksinim | Bu sürümün kapsamı |
| --- | --- |
| FR-009–FR-011, FR-015, FR-025, FR-027 | Ana sayfa özetiyle eşleşen geçiş, atanmış görev listesi, gerçek durum, öncelik ve tamamlanma |
| FR-017, FR-029–FR-031, FR-041, FR-050 | Birleşik filtreler ve yetkili bakım, arıza, müşteri ve asansör referansları |
| BR-002, BR-008, DR-005, DR-006, DR-011 | Yetkili şirket ve atama kapsamı, mevcut görev değerleri ve kontrol listesi ilişkileri |
| NFR-001–NFR-005, NFR-009–NFR-016, NFR-018, NFR-020–NFR-021 | Katmanlı REST, uyarlanabilir Türkçe arayüz, backend güvenliği, hata durumları, test ve PDD arşivi |

Görev Detayı geçici bir rota ile görev kimliğini taşır. Görev düzenleme, atama, saha işlemleri, yönetici onayı ve müşteri ile asansör ayrıntıları sonraki modüllerin kapsamındadır.
