# Yapılacaklar (sıradaki fikirler)

Kararlaştırılmış ama henüz yapılmamış işler. Yapıldıkça buradan silinir.

## Sıradakiler

- **Hızlı tur (30 saniye):** Süre bitene kadar art arda quiz. En iyi skoru Bubu hatırlar
  ve rekor kırılınca kutlar. Sıra beklerken ya da otobüste oynanacak kısa bir mod.
- **Günlük görevler ayrı kaynaktan ve daha zor:** Görevler ayrı bir yerden çekilecek
  (ekstra bölüm). Şu anki 5 kelime / 3 doğru kuralından daha zorlayıcı olacak.
  Kelime seçimi şu an `lib/logic/companion.dart` içindeki `pickTaskWords` fonksiyonunda.
  Zorlaştırma fikirleri:
  - 3. turda yazarak cevap
  - süre sınırı
  - hatasız seri şartı
  - daha fazla kelime
- **Android kilit kartında gerçek insan sesi:** Kilit kartındaki "Dinle" düğmesi şu an
  telefonun robot sesini kullanıyor. Uygulamadaki gibi Wiktionary kayıtlarını çalsın.
- **"Evimi gör" paylaşım kartı:** Ev, seri ve kelime sayısı tek görselde
  (Instagram hikâyesi ve WhatsApp için).
- **App Store ekran görüntüleri ve tanıtım videosu** (Bubu'lu).

## Ev

- Şimdilik tek kat açık (`HouseRules.floorsOpen = 1`). Ev bitince çiniler sandıkta birikir.
  Yeni kat hazır olunca bu değer artırılır ve sandıktaki çiniler oraya yerleşir.
- Ev dinamiği tekrar düşünülecek.

## Bilinen sınırlar

- iPhone, telefonun kilitlendiğini ya da açıldığını uygulamalara bildirmiyor. Bu yüzden widget'taki
  kelime "her açılışta" değişemiyor. Varsayılan: kelime cevap verilince (✓ / ✕) değişir;
  iOS 16'da 30 dakikada bir.
