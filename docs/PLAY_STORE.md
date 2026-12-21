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

## Mağaza kaydı metinleri (Play)

Kısa açıklama (74/80):

```
Kilit ekranında kelime, dilbilgisi evrenleri ve küçük oyunlarla İngilizce.
```

Uzun açıklama (2022/4000): App Store açıklamasıyla aynı metin (docs/APP_STORE.md, "Açıklama"). Not: mağaza metinlerinde "reklamsız" ya da "tamamen ücretsiz" deme; reklam ileride eklenecek.

Sürüm notları (1.0.7):

```
Dilbilgisi artık 18 evren ve 184 adadan oluşuyor: her adada kısa ders, sorular, dinleme, yazma ve cümle sıralama var.
Evrenlerin sonunda 10 soruluk final testi var; canlar sayesinde sırayla ilerliyorsun.
Konu anlatımlarında "Anladın mı?" adımı ve daha basit ek anlatımlar eklendi.
Ders ve soru ekranlarına küçük resimler ve hafif animasyonlar geldi.
Dilbilgisi cümleleri doğal sesle okunuyor.
Tanıtım turu Dilbilgisi ve Oyunlar bölümlerini de anlatıyor.
Oyun sonu ve bazı uyarı pencereleri düzeltildi.
```

Görseller: `C:\Users\mehme\Desktop\Magaza-Gorselleri\Play-telefon-1080x2160\` (8 telefon ekran görüntüsü), `Play-ozel-gorsel\ozel-gorsel-1024x500.png` (öne çıkan görsel), `ikon-512.png`.
