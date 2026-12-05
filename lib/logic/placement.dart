import 'dart:math' as math;

/// Seviye belirleme mini testi ve akıllı hatırlatma saati (saf fonksiyonlar).

/// Testteki seviyeler (kolaydan zora).
const placementLevels = ['A1', 'A2', 'B1', 'B2', 'C1'];

/// Her seviyeden sorulan kelime sayısı.
const placementPerLevel = 3;

/// Testin bulduğu seviye: kolaydan başlayarak her seviyede en az 2/3 doğru
/// yapılan en yüksek seviye. Bir seviyede takılınca üstüne bakılmaz.
String placementDetected(Map<String, int> correctByLevel) {
  var found = '';
  for (final l in placementLevels) {
    if ((correctByLevel[l] ?? 0) >= 2) {
      found = l;
    } else {
      break;
    }
  }
  return found.isEmpty ? 'A1' : found;
}

/// Önerilen başlangıç: bulunan seviyenin bir altı, rahat başlamak için
/// (B2 çıktıysa B1). En düşük A1.
String placementStart(String detected) {
  final i = placementLevels.indexOf(detected);
  return placementLevels[math.max(0, i - 1)];
}

/// Akıllı hatırlatma: kullanıcının genelde çalıştığı saatin yarım saat
/// öncesi. Yeterli veri yoksa (4 günden az) null.
({int hour, int minute})? smartReminderTime(List<int> studyMinutes) {
  if (studyMinutes.length < 4) return null;
  final sorted = [...studyMinutes]..sort();
  final median = sorted[sorted.length ~/ 2];
  // Yarım saat önce, 09:00 ile 22:00 arasında, en yakın çeyreğe yuvarlanmış.
  var m = median - 30;
  m = m.clamp(9 * 60, 22 * 60);
  m = (m / 15).round() * 15;
  return (hour: m ~/ 60, minute: m % 60);
}
