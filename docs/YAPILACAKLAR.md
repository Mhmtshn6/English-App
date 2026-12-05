# Yapılacaklar (sıradaki fikirler)

Kararlaştırılmış ama henüz yapılmamış işler. Yapıldıkça buradan silinir.

## Sıradakiler

- **Kelime yakalama** (ana sayfada "Yakında" kartı olarak duruyor): Diziden, şarkıdan ya da
  kitaptan bir paragraf yapıştırılır; uygulama bilinmeyen kelimeleri bulup "Elle eklediklerim"e
  ekler. Kart `lib/ui/home_screen.dart` içinde `_ComingSoonCard`; özellik gelince kart kalkar.
- **Görev havuzunu büyütmek:** Şu an 47 zor kelime, 47 orta kelime, 60 cümle (yaklaşık 3 hafta
  yeni içerik). Yeni içerik `tool/make_task_pool.py` ile üretilir; sitede
  `oyunlar/kelime-kilidi/packs/tasks.json` güncellenip `version` artırılınca uygulama
  yeniden yayınlanmadan alır.
- **Android kilit bildiriminde "Dinle" düğmesi:** Bildirime gerçek insan sesiyle
  (Wiktionary kayıtları) telaffuz düğmesi eklensin.
- **"Evimi gör" paylaşım kartı:** Ev, seri ve kelime sayısı tek görselde
  (Instagram hikâyesi ve WhatsApp için).
- **App Store ekran görüntüleri ve tanıtım videosu** (Bubu'lu).

## İleride

- **Arkadaşınla seri:** İki kişi aynı seriyi tutar; biri girmezse ikisinin serisi tehlikeye
  girer. Sunucu (hesap ve eşleşme) gerektirir.

## Özel günler

- Bayram tarihleri `lib/logic/special_days.dart` içinde 2030'a kadar yazılı (Diyanet takvimine
  göre yaklaşık). 2030'dan önce yeni yıllar eklenmeli.

## Ev

- Şimdilik tek kat açık (`HouseRules.floorsOpen = 1`). Ev bitince çiniler sandıkta birikir.
  Yeni kat hazır olunca bu değer artırılır ve sandıktaki çiniler oraya yerleşir.
- Ev dinamiği tekrar düşünülecek.

## Bilinen sınırlar

- iPhone, telefonun kilitlendiğini ya da açıldığını uygulamalara bildirmiyor. Bu yüzden widget'taki
  kelime "her açılışta" değişemiyor. Varsayılan: kelime cevap verilince (✓ / ✕) değişir;
  iOS 16'da 30 dakikada bir.
- Haftalık rapor, uygulamanın en son açıldığı andaki verilerle hazırlanır. Kullanıcı hafta boyunca
  hiç açmazsa rapor önceki haftanın sayılarını gösterebilir.
