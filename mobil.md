Bu döküman, DePIN tabanlı moleküler simülasyon platformumuzun mobil bacağını (**Mobile Lab**) sıfırdan üretime (production) hazır hale getirmek için gereken tüm katmanları, ekranları, mimariyi ve teknoloji seçimlerini içerir.

Backend katmanında hayata geçirdiğimiz **Spot-Checking**, **Donanım Seviyesi Hata Yönetimi** ve **Graceful Abort** mekanizmalarının tamamı mobil mimarinin içerisine kök hücre olarak enjekte edilmiştir.

## **🛠 1\. Teknoloji Yığını ve Mimari Seçimi**

Mobil uygulamanın hem yoğun veri akışını (WebSockets/gRPC-Web) yönetebilmesi hem de hafifletilmiş 3D render işlemlerini bataryayı eritmeden yapabilmesi için seçilen mimari:

* **Ana Çerçeve:** **Flutter (Dart)** veya **React Native**. (Çapraz platform desteği, hızlı UI prototipleme ve zengin grafik kütüphaneleri için Flutter tercih edilmiştir).  
* **Durum Yönetimi (State Management):** **BLoC (Business Logic Component)** veya **Riverpod**. (Asenkron DePIN durumlarını, hata kodlarını ve cüzdan akışlarını birbirinden bağımsız "State" yapılarına bölmek için BLoC mimarisi).  
* **Yerel Veri Tabanı (Cihaz İçi):** **Hive** veya **SQLite**. (Kullanıcının geçmiş simülasyon raporlarını ve çizdiği SMILES string formüllerini internet yokken de görebilmesi için).  
* **Ağ Katmanı:** dio (REST API), web\_socket\_channel (Canlı Progress/Validation akışı), firebase\_messaging (FCM push bildirimleri).

## **📱 2\. Mobil Uygulamanın Ekranları ve UX Akışları**

Uygulama temel olarak 4 ana sekmeden (Tab) ve bu sekmelerin alt kırılımlarından oluşur:

### **A. Kimlik Doğrulama & Karşılama (Auth & Onboarding)**

* **Özellik:** Araştırmacıların kurumsal veya akademik hesaplarıyla (Google, ORCID ID veya E-posta) sisteme güvenli giriş yapması sağlanır. JWT token'lar cihazın güvenli donanım alanında (flutter\_secure\_storage) saklanır.

### **B. Mobile Lab: Çizim ve Moleküler Modelleme Ekranı**

* **Dokunmatik Optimize Çizim Paneli:** Kullanıcı parmak jestleriyle atomları yerleştirir, aralarına tekli/çiftli bağlar çeker, benzen halkaları ekler. Bu çizim motoru arka planda anlık olarak **SMILES (Simplified Molecular-Input Line-Entry System)** string formatına (Örn: CC(=O)OC1=CC=CC=C1C(=O)O) dönüştürülür.  
* **Hafifletilmiş 3D Sahnesi (Previewer):** Devasa .pdb protein dosyalarını mobilde render etmek RAM'i çökerteceği için, burada webview tabanlı, optimize edilmiş bir **3Dmol.js** sarmalayıcısı kullanılır. Sadece hedeflenen aktif bağlanma cebi (active site) ve kullanıcının çizdiği molekül hafif bir tel kafes (wireframe) veya top-çubuk (ball-and-stick) modeliyle 3D olarak gösterilir.

### **C. Canlı Simülasyon Takip ve Dashboard Ekranı**

* **Canlı Grafik Pano:** Simülasyon tetiklendiği an devreye giren ekrandır. İş paketinin durumuna göre şekil alır.  
* **Dinamik Durum Takipçisi:** Backend'den gelen veri modeline göre çalışan dairesel yüklenme barı ve anlık moleküler enerji (current\_energy) grafik çizgisi bulunur.  
* **Gelişmiş Buton Yapısı:** Kullanıcı istediği an bu ekrandan **"Graceful Abort" (İptal)** butonuna basarak işlemi kesebilir.

### **D. Bilimsel Analiz Raporu (Karne) Ekranı**

* Simülasyon başarıyla bittiğinde açılan nihai ekrandır.  
* fl\_chart kütüphanesi kullanılarak molekülün **ADMET** (Emilim, Dağılım, Metabolizma, Boşaltım, Toksisite) risk puanları radar grafikleriyle basılır.  
* Tek dokunuşla bilimsel PDF raporu indirme butonu yer alır.

### **E. DePIN Finansal Cüzdan (Wallet) Ekranı**

* Kullanıcının mevcut kredi bakiyesi, simülasyonlar için "Bloke Edilen" miktar ve geçmiş harcamalar listelenir.  
* **Google Play Billing / In-App Purchase:** Kullanıcılar uygulama içi satın alımla saniyeler içinde yeni kredi paketleri satın alabilirler.

## **⚙️ 3\. Backend Güncellemelerine Göre Değiştirilen Kritik Kod Blokları ve Mantıklar**

Mevcut mobil uygulamada doğrudan **değiştirilmesi ve yeniden yazılması gereken** yerler tam olarak şunlardır:

### **🔄 Değişiklik 1: WebSocket Dinleyicisinde State Machine Güncellemesi (Spot-Check Adaptasyonu)**

Eski kodlarda progress \== 100 olduğunda simülasyon bitmiş kabul ediliyordu. Yeni yapıda ise status \== "VALIDATING" durumu eklendi.

**Uygulanacak BLoC Logic Değişikliği (Dart Örneği):**

Dart  
void \_onWebSocketMessageReceived(Map\<String, dynamic\> json) {  
  final status \= json\['status'\];  
  final progress \= json\['progress'\];  
  final errorDetails \= json\['error\_details'\];

  if (status \== "RUNNING") {  
    emit(SimulationRunningState(progress: progress));  
  }   
  else if (status \== "VALIDATING") {  
    // ESKİDEN BURASI YOKTU\! Yeni eklenen Spot-Check ara yüzü  
    emit(SimulationValidatingState(message: "Sonuçlar DePIN ağı tarafından çapraz doğrulanıyor..."));  
  }   
  else if (status \== "COMPLETED") {  
    emit(SimulationCompletedState(jobId: json\['job\_id'\]));  
  }   
  else if (status \== "FAILED") {  
    emit(SimulationFailedState(errorCode: errorDetails\['code'\]));  
  }  
}

### **🚨 Değişiklik 2: Donanım Hata Kodlarının Yakalanması ve UI Re-routing**

Backend'den gelen ERR\_THERMAL\_LIMIT, ERR\_HARDWARE\_FAULT ve ERR\_OUT\_OF\_VRAM kodları için eski düz "Hata oluştu" pop-up'ı kaldırıldı, yerine akıllı yönlendirme eklendi:

* ERR\_THERMAL\_LIMIT veya ERR\_HARDWARE\_FAULT geldiğinde: UI'da simülasyon kapatılmaz. Ekrana sarı renkli soft bir uyarı bandı düşer: *"Bağlı donanımda sıcaklık sınırı aşıldı. İşiniz ağ tarafından otomatik olarak yeni bir temiz düğüme aktarılıyor, lütfen bekleyin."*  
* ERR\_OUT\_OF\_VRAM geldiğinde: Kırmızı bir modal açılır. *"Molekül boyutu atanan GPU sınırlarını aştı."* denerek simülasyon sonlandırılır ve kullanıcı Çizim ekranına geri fırlatılır.

### **🛑 Değişiklik 3: Graceful Abort ve Cüzdan Tetikleme Entegrasyonu**

Kullanıcı iptal butonuna bastığında hem HTTP isteği atılmalı, hem WebSocket kapatılmalı, hem de bakiye yenilenmelidir.

**İptal Akış Diyagramı ve Sıralaması:**

1. Kullanıcı Abort butonuna basar \-\> UI kilitlenir (Loading...).  
2. POST /api/v1/simulations/{id}/abort API'sine istek atılır.  
3. Yanıt 200 OK geldiğinde WebSocket bağlantısı .close() edilir.  
4. Cüzdanı güncel tutmak için WalletBloc.add(FetchWalletBalances()) tetiklenerek kullanıcının iade edilen kredisi ekrana yansıtılır.  
5. Kullanıcı ana sayfaya yönlendirilir ve bir snackbar gösterilir: *"Simülasyon durduruldu, işlem saniyelerindeki bakiye dışındaki miktar cüzdanınıza iade edildi."*

### **🔔 Değişiklik 4: FCM Push Notification Payload İşleme (Deep Linking)**

Uygulama arka planda kapalıyken gelen Firebase bildirimlerinin gövdesi güncellendi. Artık mobil tarafın onBackgroundMessage işleyicisi gelen data payload'unu okumak zorundadır.

* **Gelen Veri:** { "click\_action": "FLUTTER\_NOTIFICATION\_CLICK", "type": "SIMULATION\_COMPLETED", "job\_id": "12345" }  
* **Mobil Aksiyon:** Kullanıcı bildirime tıkladığı an uygulama Splash ekranını geçer, job\_id parametresini okur ve doğrudan SimulationDetailScreen(jobId: "12345") sayfasına yönlendirme (Deep Linking) yapar. Kullanıcı ana sayfada kaybolmaz.

## **🛠 4\. Adım Adım Mobil Uygulama Oluşturma Yol Haritası**

Projeyi hayata geçirirken izlenecek mühendislik adımları sırasıyla şunlardır:

### **1\. Adım: Proje Altyapısının Kurulması**

* Temel klasör yapısının (Clean Architecture / Feature-First) kurulması: features/auth, features/drawing, features/simulation, features/wallet.  
* Ağ servislerinin, HTTP interceptor'larının (JWT Token yenileme mekanizmaları için) yazılması.

### **2\. Adım: UI ve Bilimsel Çizim Modülünün İnşası**

* Dokunmatik hassasiyeti yüksek 2D çizim tuvalinin (Canvas) kodlanması.  
* SMILES dönüştürücü kütüphanelerin entegrasyonu.  
* flutter\_webview içine gömülü hafif 3Dmol.js motorunun ayağa kaldırılması ve örnek bir protein yapısıyla test edilmesi.

### **3\. Adım: Canlı Haberleşme ve DePIN Katmanı**

* WebSocket istemcisinin yazılması, sunucu odalarına abone olunması.  
* Yukarıda güncellediğimiz **Spot-Check (VALIDATING)** ve **Hata Matrisi** durum makinelerinin BLoC katmanında kodlanması.  
* Graceful Abort endpoint'inin bağlanması.

### **4\. Adım: Bildirimler ve Finans**

* Firebase Core ve FCM SDK entegrasyonları. Background handler ve Deep Linking rotalarının yazılması.  
* Google Play Billing entegrasyonunun tamamlanarak test ürünleriyle bakiye yükleme senaryolarının işletilmesi.

### **5\. Adım: Test ve Dağıtım (Production)**

* Bağlantı kopması (Network disconnection) testleri: Simülasyon sırasında internet gidip geldiğinde WebSocket'in reconnect mantığı ve state'i koruma yeteneği sınanır.  
* Google Play Console üzerinden dahili test (Internal Testing) sürümünün çıkarılması.

