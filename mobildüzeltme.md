# 🟠 Mobil Düzeltme Raporu — GPU Sahibi Perspektifi Eksik

**Öncelik:** ORTA — Mevcut mobil belge tamamen araştırmacı (müşteri) odaklı. GPU sahibi için mobil deneyim tanımlı değil.

---

## 1\. Mevcut Durum

Mobil belgesi 4 ana sekme tanımlıyor:

- A. Kimlik Doğrulama → ✅ Araştırmacı odaklı  
- B. Mobile Lab (Çizim) → ✅ Araştırmacı odaklı  
- C. Canlı Simülasyon Takip → ✅ Araştırmacı odaklı  
- D. Bilimsel Analiz Raporu → ✅ Araştırmacı odaklı  
- E. DePIN Finansal Cüzdan → ⚠️ Sadece araştırmacı bakiyesi (kredi yükleme)

**GPU sahipleri (Worker operatörleri) için mobil arayüz hiç tanımlanmamış.**

---

## 2\. Karar Noktası: GPU Sahibi İçin Mobil Uygulama Gerekli mi?
evet ancak uygulama arayüzünde bir seçim ekranı olarak kalacak . tıklanamaz olacak ve yanına veya altında küçük yazılarla yakında yazılacak.

### Seçenek A: Ayrı Mobil Uygulama (Önerilmez — başlangıç için)

Worker zaten localhost:8080'de yerel bir dashboard sunuyor. İkinci bir mobil uygulama geliştirmek başlangıçta gereksiz maliyet.

### Seçenek B: Mevcut Uygulamaya "Provider Mode" Ekleme (Önerilen)

Aynı mobil uygulama içinde rol tabanlı bir ayrım:

- **Araştırmacı Modu** → Mevcut tüm ekranlar  
- **Provider (GPU Sahibi) Modu** → Kazanç takibi, çekim, worker durumu

Bu seçenek uygulanırsa eklenecek ekranlar:

---

## 3\. Eklenecek Mobil Ekranlar (Provider Mode)

### A. Provider Dashboard

- Worker'ın çevrimiçi/çevrimdışı durumu (Backend REST sorgula)  
- Son 24 saatte tamamlanan iş sayısı  
- Toplam kazanç özeti (pending \+ confirmed)  
- Anlık GPU sıcaklığı ve yük durumu (Backend üzerinden)

### B. Kazanç Geçmişi

- İş bazlı kazanç listesi (job\_id, net\_amount, tarih, durum)  
- Filtreleme: Tarih aralığı, durum (Pending/Confirmed/Paid)  
- Aylık kazanç grafiği (fl\_chart)

### C. Çekim Ekranı

- Mevcut çekilebilir bakiye  
- Çekim formu: miktar, hedef (cüzdan adresi), para birimi  
- Çekim geçmişi ve durum takibi  
- Push bildirim: "Çekim işleminiz tamamlandı ✅"

### D. Worker Ayarları (Uzaktan)

- Worker'ın max\_temp ve max\_gpu\_usage ayarlarını mobil üzerinden değiştiremez (güvenlik nedeniyle, sadece localhost'tan)  
- Sadece cüzdan adresi ve ödeme tercihi güncellenebilir

---

## 4\. Backend API Gereksinimleri

Provider Mode için mobil uygulamanın çağıracağı endpoint'ler (bunlar `backenddüzeltme.md`'de tanımlandı):

GET  /api/v1/workers/{id}/wallet        → bakiye

GET  /api/v1/workers/{id}/earnings      → kazanç geçmişi

POST /api/v1/workers/{id}/withdraw      → çekim talebi

GET  /api/v1/workers/{id}/withdrawals   → çekim durumları

---

## 5\. FCM Push Bildirim Genişletmesi

Mevcut FCM payload'ları sadece simülasyon durumu için. GPU sahibine özel bildirimler eklenmeli:

{ "type": "EARNING\_CONFIRMED", "job\_id": "...", "amount": "0.12 USDT" }

{ "type": "WITHDRAWAL\_COMPLETED", "tx\_hash": "0x...", "amount": "25 USDT" }

{ "type": "WORKER\_OFFLINE\_WARNING", "message": "Worker'ınız 10 dakikadır çevrimdışı" }

{ "type": "REPUTATION\_DROP", "new\_score": 65, "reason": "Termal hata sayısı arttı" }

---

## 6\. BLoC State Güncellemesi

// Yeni BLoC: ProviderBloc

abstract class ProviderEvent {}

class FetchWalletBalance extends ProviderEvent {}

class FetchEarningsHistory extends ProviderEvent {}

class RequestWithdrawal extends ProviderEvent {

  final double amount;

  final String destination;

}

abstract class ProviderState {}

class ProviderLoading extends ProviderState {}

class ProviderWalletLoaded extends ProviderState {

  final double pending;

  final double confirmed;

  final double totalEarned;

}

class WithdrawalRequested extends ProviderState {

  final String withdrawalId;

}

---

## Özet: Mobil'e Eklenecek Bileşenler

| \# | Bileşen | Öncelik |
| :---- | :---- | :---: |
| 1 | Rol tabanlı mod ayrımı (Araştırmacı / Provider) | 🟠 Orta |
| 2 | Provider Dashboard ekranı | 🟠 Orta |
| 3 | Kazanç geçmişi ekranı | 🟠 Orta |
| 4 | Çekim ekranı | 🟠 Orta |
| 5 | GPU sahibine özel FCM bildirimleri | 🟡 Düşük |
| 6 | ProviderBloc state management | 🟠 Orta |

