# Google Play'e yayın adımları (Bi Bak)

Paket adı: `com.msahinweb.bibak` (kalıcı, bir kez seçilir; Apple'daki `com.mehmetsahin.english` ayrı).
Kod tarafındaki iç ad (`namespace`) `com.kelimekilit.kelime_kilidi` olarak kaldı; mağazada görünmez.

## Play Console formu
- Uygulama adı: Bi Bak · Paket adı: com.msahinweb.bibak · Varsayılan dil: Türkçe (tr-TR)
- Uygulama · Ücretsiz (sonradan ücretliye çevrilemez)

## Yapılacaklar (sırayla)
1. [ ] Gerçek yükleme anahtarı (upload keystore) oluştur: `android/key.properties` (keyAlias, keyPassword, storeFile, storePassword) dosyası varsa derleme onunla imzalanır, yoksa debug anahtarıyla (git bu dosyaları zaten yok sayar). Şifreyi ve .jks yedeğini güvenli sakla.
2. [x] Play için AAB derlemesi hazır: `flutter build appbundle --release --dart-define=PLAY_STORE=true` (çıktı `build/app/outputs/bundle/release/app-release.aab`). Uygulama içi APK güncellemesi bu derlemede kapalı.
3. [x] Play derlemesinde `REQUEST_INSTALL_PACKAGES` izni otomatik çıkıyor (`android/app/src/play/AndroidManifest.xml`, yalnızca `bundle` derlemesinde). Siteden dağıtılan APK'da izin duruyor.
4. [ ] Mağaza kaydı: kısa açıklama (80), uzun açıklama, 512x512 ikon, 1024x500 öne çıkan görsel, en az 2 telefon ekran görüntüsü, kategori, iletişim e-postası.
5. [ ] Politika formları: gizlilik politikası adresi (sitede `gizlilik.html`), Veri güvenliği (mikrofon, internet, Web3Forms geri bildirimi), içerik derecelendirme, hedef kitle, reklam beyanı (reklam yok).
6. [ ] Kapalı test: yeni kişisel hesaplarda üretimden önce en az 12 test kullanıcısı, 14 gün üst üste (güncel şartı Play Console'dan teyit et).
7. [ ] İnceleme ve yayın.

## Notlar
- Siteden kurulan test APK'sı eski paket adıyla (`com.kelimekilit.kelime_kilidi`) kurulmuş olabilir; yeni paket adı ayrı bir uygulama sayılır, yeni APK'yı elle kur, eskisini sil.
- Reklam videoları `C:\Users\mehme\app-promo-reels\` altında; mağaza görseli için de bakılabilir.
