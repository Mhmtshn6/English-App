# Bi Bak: Kilit ekranında İngilizce (eski adı: Kelime Kilidi)

![Bi Bak logosu](assets/brand/icon-1024.png)

Telefona her baktığında bir İngilizce kelime. Flutter ile yazıldı, **Android ve iPhone** aynı koddan çalışır.
**İnternetsiz de çalışır:** temel paketler uygulamayla gelir; diğer paketler internetten bir kere indirilir, sonra internetsiz kullanılır.

## Kelime içeriği: 3.354 kelime

| Paket | Seviye | Kelime | Nereden |
|---|---|---|---|
| Çekirdek | A1–C1 | 200 | 📦 uygulamayla gelir |
| A1 Temel+ | A1 | 100 | 📦 uygulamayla gelir |
| A2 Günlük Hayat | A2 | 159 | 📦 uygulamayla gelir |
| B1 Orta Seviye | B1 | 169 | ☁️ indirilir |
| B2 İyi Seviye | B2 | 151 | ☁️ indirilir |
| C1 İleri Seviye | C1 | 88 | ☁️ indirilir |
| YDS / YÖKDİL Akademik 1 + 2 | YDS | 246 | ☁️ indirilir |
| IELTS / TOEFL | IELTS | 68 | ☁️ indirilir |
| Phrasal Verbs | Phrasal | 85 | ☁️ indirilir |
| Günlük Konuşma Kalıpları | Günlük | 56 | ☁️ indirilir |
| A2 / B1 / B2 / C1 — 2. paketler | A2–C1 | 1.250 | ☁️ indirilir |
| YDS 3 (akademik), IELTS 2 | YDS / IELTS | 338 | ☁️ indirilir |
| Phrasal Verbs 2, Günlük Kalıplar 2 | Phrasal / Günlük | 327 | ☁️ indirilir |
| İş İngilizcesi | B2 | 117 | ☁️ indirilir |

Kelime seçiminde açık lisanslı listeler (NGSL, NAWL vb.) yol gösterdi; anlamlar ve örnekler özgündür.
Ayrıntı: [tool/packs_src/SOURCES.md](tool/packs_src/SOURCES.md).

**Tasarım:** "Çini" (İznik çinisi) dünyası — her cevap panoya bir karo ekler. Kurallar: [DESIGN.md](DESIGN.md).

Her kelimede Türkçe anlam, tür ve Türkçe çevirili örnek cümle var. İçerik ekibimizin özgün çalışmasıdır
(telifli YDS/IELTS kitaplarından kopya yok). Aynı kelime iki pakette varsa derleyici tekrarı otomatik atar.

**Paket eklemek:** `tool/packs_src/<id>.txt` dosyasına `ingilizce|türkçe|tür|örnek|örnek çevirisi` satırları yaz,
`tool/build_packs.js` içindeki `ORDER` listesine ekle ve `node tool/build_packs.js` çalıştır.

## Özellikler

| | |
|---|---|
| 🔒 **Kilit ekranı kartı** (Android) | Ekranı açınca kelime kartı çıkar: dokun, anlamını gör, Biliyorum / Emin değilim / Bilmiyorum |
| 📱 **Kilit ekranı widget'ı** (iPhone + Android) | Yarım saatte bir yeni kelime |
| 🔔 **"Serin tehlikede" bildirimi** | O gün çalışmadıysan seçtiğin saatte (varsayılan 20:00) hatırlatır; serin varsa 22:30'da son uyarı. Uygulama birkaç gün açılmasa da 3 gün ilerisi planlıdır |
| 🧠 Aralıklı tekrar (SRS) | Bilmediğin kelime 10 dk sonra, bildiğin günler/haftalar sonra tekrar gelir |
| 🃏 6 çalışma modu | Kartlar, Quiz, **Boşluk doldurma (YDS tarzı)**, **Dinle ve seç**, Ters Quiz, Yazma |
| 🎯 Hedef | YDS / IELTS / Genel / İş seçilir, uygun paketler otomatik iner; sınav tarihine geri sayım |
| 📦 Toplu indirme | Tüm paketler ya da bir grup tek dokunuşla; her paket tek başına "Çalış" |
| 🔊 Gerçek insan sesi | Kelimeler Wiktionary kayıtlarıyla (CC BY-SA), cümleler telefonun en iyi İngilizce sesiyle; aksan ve hız ayarı |
| 🔥 Günlük seri + 🧊 dondurucu, 🎳 bilme serisi, ⭐ XP, 🏅 rozetler | Motivasyon |
| 📚 **İngilizce sözlük** (internet) | Okunuş, İngilizce tanımlar, eş/zıt anlamlılar (dictionaryapi.dev, ücretsiz) |
| 🌐 **Otomatik çeviri** (internet) | Kendi kelimeni eklerken Türkçesini otomatik bulur (MyMemory, ücretsiz) |
| 💬 **Gerçek örnek cümleler** (internet) | Her kelime için Türkçe çevirili cümleler (Tatoeba, ücretsiz) |

Ayarlar > İnternet'ten tüm internet özellikleri tek tuşla kapatılabilir; o zaman uygulama tamamen internetsiz çalışır.

## Sitede yayın (mehmetsahin.store)

Web sürümü ve paketler sitenin `wwwroot/oyunlar/kelime-kilidi/` klasöründe durur:

- Uygulama: `https://mehmetsahin.store/oyunlar/kelime-kilidi/`
- Paketler: `https://mehmetsahin.store/oyunlar/kelime-kilidi/packs/` (Android/iPhone uygulaması da buradan indirir)

Güncellemek için:

```powershell
node tool/build_packs.js
flutter build web --release --base-href /oyunlar/kelime-kilidi/
```

Sonra `build/web` içeriğini (canvaskit klasörü hariç, CDN'den gelir) ve `packs/*.json` dosyalarını sitedeki
klasöre kopyala. Sürüm numarası artan paketlerde uygulamada "Güncelle" düğmesi çıkar.

**Ücretsiz örnek cümleler:** kelime ayrıntısındaki gerçek cümleler Tatoeba.org'dan gelir (CC BY 2.0 FR, anahtarsız).
Yerelde denemek için: `node tool/serve_packs.js` → adres `http://localhost:8790/`

## Çalıştırma

```powershell
flutter pub get
flutter run            # bağlı telefonda çalıştırır
flutter test           # 28 mantık testi
flutter build apk      # Android kurulum dosyası
```

- **iPhone:** Mac + Xcode gerekir: [docs/IOS_KURULUM.md](docs/IOS_KURULUM.md).
- **Android kilit ekranı:** *Ayarlar > Kilit ekranı*. "Diğer uygulamaların üzerinde göster" izni gerekir.
  Xiaomi/Redmi'de ayrıca *Diğer izinler > Kilit ekranında göster* ve *Otomatik başlatma* açılmalı.

## Mimari

```
lib/
  app_state.dart            durum, kaydetme, paket yönetimi, kilit ekranı senkronu
  logic/                    srs (tekrar), stats (seri/XP), picker (kelime seçimi), badges
  models/                   word, pack, settings
  services/online.dart      sözlük + çeviri + paket indirme (http)
  services/reminders.dart   "serin tehlikede" bildirimleri
  platform/lock_bridge.dart Flutter ↔ native köprü
  ui/                       ekranlar (ana sayfa, çalışma, kelimeler, paketler, ayrıntı, istatistik, ayarlar)
android/…/kotlin/           LockService, LockCardActivity, LockStore, WordWidgetProvider
ios/WordWidget/             iOS kilit ekranı widget'ı
tool/                       paket kaynakları, derleyici, yerel paket sunucusu
packs/                      internete konacak paketler (derleyici üretir)
```
