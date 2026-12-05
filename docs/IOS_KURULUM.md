# iPhone (iOS) yayını: Codemagic ile, Mac gerekmez

iOS derlemesi Codemagic'in bulut Mac'inde yapılır. Widget hedefi Xcode'da elle
eklenmez, derleme sırasında `ios/scripts/add_widget_target.rb` ekler.

| | Android | iPhone |
|---|---|---|
| Kilit ekranı bildirimi (büyütünce Bildim / Emin değilim / Bilemedim) | ✅ | ❌ Apple izin vermiyor |
| Kilit ekranı widget'ı (Bubu + kelime + anlam) | — | ✅ iOS 16+ |
| Ana ekran widget'ı (küçük / orta) | ✅ | ✅ |

## Bir kerelik hazırlık (developer.apple.com, ~10 dk)

**Certificates, Identifiers & Profiles > Identifiers**

1. Sağ üstteki filtreden **App Groups** seç ve **+** ile şunu ekle: `group.com.mehmetsahin.english`
2. **App IDs** altında **+** ile `com.mehmetsahin.english` ekle (Explicit) ve **App Groups** kutusunu işaretle.
   Ardından **Configure** ile 1. adımdaki grubu seç.
3. Aynısını `com.mehmetsahin.english.WordWidget` için de yap: App Groups işaretli olsun, aynı grup seçilsin.

**App Store Connect > Uygulamalar > + > Yeni Uygulama**

4. Ad: *Bi Bak - İngilizce*. Paket kimliği: `com.mehmetsahin.english`. SKU: `bibak`. (Ad sonradan değişebilir, paket kimliği değişmez.)
5. **Genel Bilgiler > Apple Kimliği** altındaki sayıyı `codemagic.yaml` içindeki `APP_STORE_APPLE_ID` alanına yaz.
6. **Gizlilik Politikası URL'si:** `https://mehmetsahin.store/oyunlar/kelime-kilidi/gizlilik.html`

**Codemagic**

7. **Add application** ile GitHub'daki `English-App` reposunu seç ve `codemagic.yaml` yolunu kullan.
8. Kanlı Han'da kullandığın **App Store Connect entegrasyonu** (`KanliHan`) ve **`signing` grubu** (`CERTIFICATE_KEY_B64`) bu uygulamada da görünmeli.
   Grup yalnızca Kanlı Han uygulamasına tanımlıysa bu uygulamaya da ekle.
9. **Start new build > ios** ile derlemeyi başlat. İş bitince TestFlight'a kendisi yükler.

## iPhone'da widget ekleme

- **Kilit ekranı:** basılı tut > **Özelleştir** > **Kilit Ekranı** > widget alanı > **Kelime Kilidi**.
- **Ana ekran:** boş yere basılı tut > **+** > **Kelime Kilidi** (küçük ya da orta boy).

Uygulama, ana sayfadaki kartla bu adımları kendisi de gösteriyor.

## Nasıl çalışıyor?

- Uygulama her cevaptan sonra sıradaki 40 kelimeyi App Group'a yazar (`home_widget`).
- Widget sıradaki kelimeyi gösterir: Bubu, kelime, Türkçe anlam, seri ve günlük pano.
- iOS 17+: ✓ / ✕ düğmeleriyle kilit ekranından cevap verilir, kelime hemen değişir (varsayılan).
  iOS 16'da düğme olmadığından kelime 30 dakikada bir değişir. Ayarlardan 5/15/30 dk seçilebilir.
- Bundle ID'yi değiştirirsen App Group adını şu dosyaların hepsinde aynı yapmalısın:
  - `lib/platform/lock_bridge.dart`
  - `ios/WordWidget/WordWidget.swift`
  - iki `.entitlements` dosyası
  - `ios/scripts/add_widget_target.rb`
