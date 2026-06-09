# Mobile Lab - Geliştirme Yol Haritası ve Görev Listesi

Bu dosya, DePIN tabanlı moleküler simülasyon platformunun mobil bacağı için sıfırdan üretime (production) hazır hale gelmesini sağlayan tüm aşamaları, API ve State yönetimleriyle birlikte en ince detayına kadar listeler. Projede **Araştırmacı Modu** ve **GPU Sahibi (Provider) Modu** tek bir uygulama altında (Rol tabanlı) BLoC mimarisi ile yürütülecektir.

---

## 🏗️ Faz 1: Proje Temelleri, Mimari ve Konfigürasyon

- [x] **Flutter Proje Kurulumu**: Temel `flutter create` ve bağımlılıkların (`pubspec.yaml`) eklenmesi (`flutter_bloc`, `dio`, `hive`, `web_socket_channel`, `firebase_core`, `firebase_messaging`, `flutter_webview_plugin`, `flutter_secure_storage`, `fl_chart`).
- [x] **Klasör Mimarisi (Feature-First)**: `features/auth`, `features/drawing`, `features/simulation`, `features/wallet`, `features/provider`, `core/network`, `core/theme` yapısının kurulması.
- [x] **Ağ Katmanı (Network Core)**: `dio` HTTP istemcisinin ayarlanması ve REST API istekleri için `auth_interceptor` (JWT token ekleme/yenileme) yazılması.
- [x] **Yerel Depolama (Local DB)**: `flutter_secure_storage` (güvenli veriler) entegrasyonu ve internetsiz gösterimler (geçmiş raporlar/formüller) için `Hive` box'larının oluşturulması.
- [x] **Rol Tabanlı Yönlendirme (Routing)**: `GoRouter` paketi kullanılarak Research Modu (Araştırmacı) ve Provider Modu (GPU Sağlayıcı) arası geçiş guard'larının tanımlanması.
- [x] **Tema (Design System)**: Proje tipografisinin (Fontlar), renk paletinin ve global tekrar kullanılabilir widget'ların (CustomButton vb.) tasarlanması.

---

## 🔐 Faz 2: Auth & Karşılama Ekranları (Araştırmacı & Provider Ortak)

- [x] **Login Akışı**: Google, ORCID ID ve Kurumsal E-posta ile giriş butonlarının tasarlanması ve ilgili backend servislerinin bağlanması.
- [x] **Token Kaydı**: Login sonrası dönen JWT token'ların `flutter_secure_storage`'a kaydedilmesi ve uygulamanın auth state'inin (oturum açık/kapalı) ayarlanması.
- [x] **Onboarding Ekranları**: Sistemin Spot-checking, DePIN ağı ve molekül modelleme süreçlerini anlatan tanıtım (kaydırmalı ekranlar) akışı.
- [x] **Rol Seçim Ekranı**: Onboarding sonrasında, login seçeneklerinden önce çıkacak 2 seçenekli (Araştırmacı Modu ve Provider Modu) giriş tercih ekranının eklenmesi. Provider seçeneği "Yakında" alt metni ile erişime kapalı (disabled) olacak.
- [x] **Kayıt/Doğrulama Akışı**: Login işlemlerinde doğrudan araştırmacı moduna geçmek yerine hesap doğrulama veya hesabı bağlama işlemlerini sağlayacak ara akışların eklenmesi.

---

## 🧪 Faz 3: Mobile Lab - Çizim ve 3D Modelleme (Araştırmacı Modu)

- [x] **2D Dokunmatik Çizim Tuvali (Canvas)**: Parmak jestleriyle uyumlu; atom yerleştirme, tekli/çiftli bağ çizme ve benzen halkası ekleme araçlarının olduğu interaktif panelin geliştirilmesi.
- [x] **Gelişmiş Element Seçimi**: Çizim ekranında sadece Karbon değil, diğer elementlerin de (Oksijen, Azot, vb.) seçilebilmesi için araç çubuğuna element paleti eklenmesi.
- [x] **Hazır Molekül Şablonları**: Tasarım sürecini hızlandırmak için bilinen moleküllerden (örn. benzen halkası vb.) hızlı seçim yapılmasını sağlayacak hazır şablon menüsü eklenmesi.
- [x] **Bağ Oluşturma Aracının Düzeltilmesi**: Elementleri birbirine bağlayan aracın tekli, ikili veya üçlü bağlar çizebilecek şekilde düzeltilmesi/aktif hale getirilmesi.
- [x] **Mevcut Bağları Düzenleme**: Tuval üzerindeki mevcut bir bağa tıklandığında bağın tipinin (tekli, çiftli, üçlü vb.) değiştirilebilmesini sağlayacak tıklama etkileşiminin geliştirilmesi.
- [x] **Kimyasal Geçerlilik Doğrulaması (Pre-validation)**: Çizilen molekülün hatalı işlenmesini önlemek adına, simülasyona gönderilmeden önce kimyasal kuralları (ör. valans değerlikleri) sağlayıp sağlamadığını denetleyen bir ön kontrol mekanizmasının eklenmesi.
- [x] **SMILES Dönüşüm Motoru**: Kullanıcının tuvalde çizdiği molekül geometrisini anlık olarak backend'in anlayabileceği `SMILES string` (örn: `CC(=O)OC1=CC=CC=C1C(=O)O`) formatına çeviren modülün entegrasyonu.
- [x] **3D Sahnesi (Previewer)**: `flutter_webview` aracılığıyla, RAM dostu optimize edilmiş `3Dmol.js` sarmalayıcısının entegre edilmesi.
- [x] **Molekül Render**: Çizilen molekülün ve aktif bağlanma cebinin (active site) webview üzerinde `wireframe` veya `ball-and-stick` formatında 3D olarak görüntülenmesi.

---

## 🔌 Faz 4: Canlı Simülasyon, WebSocket ve Hata Yönetimi (Araştırmacı)

- [x] **WebSocket Client Entegrasyonu**: `web_socket_channel` kütüphanesiyle canlı ilerleme ve log akışına bağlanılması (kopma anında reconnect mantığıyla birlikte).
- [x] **SimulationBloc Kurulumu**: Gelen WS mesajlarını ayrıştıran `_onWebSocketMessageReceived` metodunun kodlanması.
- [x] **Spot-Check (VALIDATING) Durumu**: Simülasyon `progress == 100` olduğunda işi bitti saymak yerine durumu `VALIDATING` state'ine alarak, "Sonuçlar DePIN ağı tarafından çapraz doğrulanıyor..." bilgisinin UI'da işlenmesi.
- [x] **Donanım Hata Yönlendirmeleri (Error Re-routing)**:
  - [x] `ERR_THERMAL_LIMIT` / `ERR_HARDWARE_FAULT` kodları gelirse: Uygulamayı durdurmadan sarı bilgi bandı gösterilmesi ("Sıcaklık sınırı aşıldı. Temiz düğüme aktarılıyor...").
  - [x] `ERR_OUT_OF_VRAM` kodu gelirse: Kırmızı modal açılarak ("Molekül boyutu atanan GPU sınırlarını aştı.") simülasyonun kesilip çizim ekranına dönülmesi.
- [x] **Canlı Grafik Pano (Dashboard)**: Backend'den gelen veri yapısına uygun; dairesel yüklenme barı ve anlık moleküler enerjiyi (`current_energy`) gösteren zaman tüneli grafiği.
- [x] **Graceful Abort (İptal) Mekanizması**:
  - [x] İptal butonuna basıldığında UI'ın kilitlenip loading state'ine geçmesi.
  - [x] `POST /api/v1/simulations/{id}/abort` uç noktasına istek atılması.
  - [x] İstek `200 OK` döndüğünde WebSocket'in (`.close()`) kapatılması.
  - [x] `WalletBloc.add(FetchWalletBalances())` tetiklenerek iade miktarının kullanıcı cüzdanına yansıtılması ve iptal Snackbar'ının gösterilmesi.

---

## 📊 Faz 5: Bilimsel Raporlama ve Finansal Cüzdan (Araştırmacı)

- [x] **Bilimsel Rapor (Karne) Ekranı**: Simülasyon başarıyla tamamlandığında (`COMPLETED` state), `fl_chart` kullanılarak ADMET (Emilim, Dağılım, Metabolizma, Boşaltım, Toksisite) risk skorlarının radar grafiğine basılması.
- [x] **PDF Çıktısı**: Detaylı simülasyon raporunun tek tıkla bilimsel PDF olarak cihaza indirilmesi.
- [x] **DePIN Cüzdan (Wallet) Ekranı**: Kullanıcının mevcut bakiyesi, harcanan krediler ve simülasyonlarda bloke edilen bakiye miktarının gösterimi.
- [x] **Kredi Satın Alma (In-App Purchase)**: Google Play Billing kütüphanesi entegre edilerek mobil cihaz üzerinden anında kredi bakiyesi satın alım akışı.

---

## ⚙️ Faz 6: Provider (GPU Sahibi) Modu Ekranları

- [x] **ProviderBloc Mimarisinin Kurulması**: Provider state yönetimi için `ProviderEvent` (`FetchWalletBalance`, `FetchEarningsHistory`, `RequestWithdrawal`) ve `ProviderState` (`ProviderLoading`, `ProviderWalletLoaded`, `WithdrawalRequested`) kodlanması.
- [x] **Provider Dashboard (Kontrol Paneli)**:
  - [x] Worker cihazının çevrimiçi/çevrimdışı durumunun izlenmesi.
  - [x] Backend üzerinden anlık GPU sıcaklığı, yük yüzdesi.
  - [x] Son 24 saat içinde tamamlanan iş istatistikleri ve genel kazanç (`pending` + `confirmed`) gösterimi.
- [x] **Kazanç Geçmişi Ekranı (`GET /api/v1/workers/{id}/earnings`)**:
  - [x] İş bazlı kazançların detaylı listelenmesi (job_id, miktar, tarih).
  - [x] Bekleyen/Onaylanan/Ödenen filtreleri ve tarih aralığı kontrolü.
  - [x] `fl_chart` ile aylık bazlı kazanç istatistik grafiği.
- [x] **Çekim (Withdrawal) Ekranı**:
  - [x] Mevcut "çekilebilir" bakiyenin `GET /api/v1/workers/{id}/wallet` ile gösterimi.
  - [x] Miktar, Kripto Ağ, Cüzdan Adresi seçilerek `POST /api/v1/workers/{id}/withdraw` isteği gönderilmesi.
  - [x] Geçmiş çekimlerin takibi (`GET /api/v1/workers/{id}/withdrawals`).
- [x] **Uzaktan Worker Ayarları Ekranı**: Güvenlik gereği donanım limitleri yerine sadece cüzdan adresi ve ödeme tercihi güncellemesi.

---

## 🛡️ Faz 7: Admin (Sistem Yöneticisi) Modu Ekranları

- [x] **Admin Dashboard (Küresel Ağ İzleme)**: `backend.md`'de bahsedilen tüm ağın toplam FLOPS gücünün ve ortalama donanım sıcaklıklarının (Redis üzerinden canlı) mobil ekranda izlenmesi.
- [x] **Spot-Check ve Hile Karantina Ekranı**: Doğrulama Servisi'nden (Spot-checking) geçemeyen worker'ların, hileli (fraud) işlemlerin ve bloke edilen/men edilen cihazların (Permanent Blacklist) listelendiği yönetim ekranı.
- [x] **Canlı Kuyruk ve Ledger İzleme**: RabbitMQ üzerindeki `pending_simulations` kuyruk yoğunluğunun ve veritabanı ledger hareketlerinin (bloklanan/iade edilen bakiyeler) admin yetkisiyle takibi.

---

## 🔔 Faz 8: FCM Bildirimleri ve Deep Linking

- [ ] **Firebase Cloud Messaging Entegrasyonu**: FCM SDK kurulumu ve kullanıcı token'larının arka uca iletilmesi.
- [ ] **FCM Payload İşleyicisi**: `onBackgroundMessage` ile kapalı uygulamadayken payload'ların ayrıştırılması.
  - [ ] **Araştırmacı İçin**: `{ "type": "SIMULATION_COMPLETED", "job_id": "12345" }`
  - [ ] **Provider İçin**: `{ "type": "EARNING_CONFIRMED" }`, `{ "type": "WITHDRAWAL_COMPLETED" }`, `{ "type": "WORKER_OFFLINE_WARNING" }`, `{ "type": "REPUTATION_DROP" }`
- [ ] **Deep Linking Entegrasyonu**: Bildirime tıklandığında uygulamanın Splash üzerinden yönlenip (örneğin tamamlanan simülasyon detay ekranına) doğrudan ilgili içeriği açması.

---

## 🛠️ Faz 9: Test, Güvenlik ve Release Hazırlığı

- [ ] **Ağ Kopması (Network Disconnect) Testi**: Simülasyon sırasında cihaz internet bağlantısı koparılarak WebSocket'in otomatik reconnect yapması ve BLoC state'inin korunması testleri.
- [ ] **Bellek Sızıntısı (Memory Leak) Testleri**: 3Dmol.js barındıran `flutter_webview` ekranına art arda gir-çık yapılarak RAM optimizasyonunun sınanması.
- [ ] **Provider / Araştırmacı Güvenlik Testi**: Modlar arası geçiş yapıldığında veya çıkış yapıldığında local yetki verilerinin sıfırlanıp sıfırlanmadığı.
- [ ] **Google Play Console Release**: İmzalanmış (Signed APK/AAB) paket üretimi ve Internal Testing (Dahili Test) sürümü olarak Play Store'a yüklenmesi.
