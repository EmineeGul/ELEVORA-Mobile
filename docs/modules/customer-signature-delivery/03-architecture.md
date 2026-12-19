# Katmanlar ve veri akışı

DeliveryScreen, raporu OperationSummaryScreen üzerinden alır. DeliveryProvider durum, form, beyan ve eşzamanlı istek korumasını yönetir. SignaturePad noktaları bellekte tutar. DeliveryRepository arayüzü üzerinden TaskApi ve ApiClient kullanılır.

DeliveryController DTO doğrulamasını başlatır. DeliveryServiceImpl kimliği TenantContext üzerinden alır, atanan görevi kilitler, ReportService üzerinden güncel raporu okur ve DeliveryRepository ile yeni sürüm ekler. PrivateAttachmentStorage imzaları ayrı bir dizine yazar.

WorkflowServiceImpl aynı görev kilidinde ReportService.snapshot ve DeliveryService.bind çağırır. İki çağrı mevcut transaction gerektirir. İkinci bir bitirme servisi veya sayaç yoktur.
