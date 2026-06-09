# Öğrenilen Dersler ve Düzeltmeler

Bu dosya, `@CLAUDE.md` "Self-Improvement Loop" kuralları gereği, geliştirme sırasında yapılan hataları ve kullanıcı uyarılarını not almak, gelecekte tekrarlanmasını önlemek amacıyla oluşturulmuştur.

## [2026-06-07] - Verification Before Done Kuralı İhlali
- **Durum:** Faz 3 ve Faz 4 görevleri bitirildiğinde, kodun çalışıp çalışmadığını doğrulamak için `flutter analyze` veya build testleri çalıştırılmadan "Tamamlandı" olarak işaretlendi.
- **Sonuç:** Kullanıcının uyarısı üzerine `flutter analyze` çalıştırıldığında; `Icons.3d_rotation` kullanım hatası, BLoC event'lerindeki `_` (private) değişken erişim hataları ve `test/widget_test.dart` içindeki sınıf ismi hatası tespit edildi.
- **Alınan Ders (Kalıcı Kural):** Bir dosyayı oluşturduktan veya fazı tamamladıktan sonra `todo.md`'ye "Tamamlandı" işareti koymadan önce kesinlikle `flutter analyze` komutu arka planda çalıştırılacak ve statik analizden geçirilecektir. Hata varsa önce düzeltilecek, ardından kullanıcıya "Faz Tamamlandı" mesajı verilecektir. Hiçbir zaman doğrulama atlanmayacak.
