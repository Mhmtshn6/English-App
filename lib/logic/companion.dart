/// Bubu (hayalet arkadaş), günün görevi ve çini ev kuralları.
///
/// Kurallar tek yerde: ileride ev dinamiği değişirse yalnızca [HouseRules]
/// ve buradaki fonksiyonlar değişir.
library;

import 'journey.dart';
import 'stats.dart';

/// Hayaletin adı: tek yerden değişir.
const ghostName = 'Bubu';

class HouseRules {
  /// Günün görevindeki kelime sayısı.
  static const taskSize = 5;

  /// Bir kelimenin çini olması için o gün kaç kez doğru bilinmesi gerekir.
  static const correctNeeded = 3;

  /// Bir odayı tamamlayan çini sayısı.
  static const tilesPerRoom = 15;

  /// Evin odaları (sırayla tamamlanır). Ev bitince yeni kat başlar.
  static const rooms = [
    'Giriş',
    'Mutfak',
    'Oturma odası',
    'Yatak odası',
    'Kütüphane',
    'Bahçe',
  ];

  static int get tilesPerFloor => tilesPerRoom * rooms.length;

  /// Açık kat sayısı. Yeni katlar hazır olunca artırılır; o zamana kadar
  /// ev bitince çiniler sandıkta birikir.
  static const floorsOpen = 1;
}

// ---------------------------------------------------------------------------
// Bubu'nun canlılığı ve görünüşü
// ---------------------------------------------------------------------------

/// Canlılık (0.2–1.0): çalışılmayan her gün biraz solar. Çiniler ve ilerleme
/// asla kaybolmaz; yalnızca Bubu'nun rengi solar.
double companionVitality(Stats stats, DateTime now) {
  final last = stats.lastActiveDay;
  if (last == null) return 1;
  final gap = daysBetween(last, dayKey(now)); // 0 = bugün, 1 = dün
  return switch (gap) {
    <= 1 => 1.0,
    2 => 0.7,
    3 => 0.45,
    _ => 0.2,
  };
}

/// Kaç gündür hiç çalışılmadı (bugün dahil değil). 0 = bugün veya dün çalışıldı.
int daysMissed(Stats stats, DateTime now) {
  final last = stats.lastActiveDay;
  if (last == null) return 0;
  return (daysBetween(last, dayKey(now)) - 1).clamp(0, 999);
}

/// Büyüme evresi (görülen kelime sayısına göre): 0 minik, 1 normal,
/// 2 gözlüklü, 3 mezun (kep).
int companionStage(int seenWords) => switch (seenWords) {
  < 30 => 0,
  < 150 => 1,
  < 400 => 2,
  _ => 3,
};

enum Accessory {
  fez('Fes', '7 günlük seri'),
  scarf('Atkı', 'Evin ilk odasını tamamla'),
  nazar('Nazar boncuğu', '30 günlük seri'),
  glasses('Gözlük', '150 kelime gör'),
  cap('Mezuniyet kepi', '400 kelime gör'),

  // Türkiye turu bölge rozetleri: bölgeden ilk ili geçince takılır.
  pinMarmara('Marmara rozeti', 'Marmara bölgesinden bir il geç'),
  pinEge('Ege rozeti', 'Ege bölgesinden bir il geç'),
  pinAkdeniz('Akdeniz rozeti', 'Akdeniz bölgesinden bir il geç'),
  pinIc('İç Anadolu rozeti', 'İç Anadolu bölgesinden bir il geç'),
  pinKaradeniz('Karadeniz rozeti', 'Karadeniz bölgesinden bir il geç'),
  pinDogu('Doğu Anadolu rozeti', 'Doğu Anadolu bölgesinden bir il geç'),
  pinGdogu('Güneydoğu rozeti', 'Güneydoğu Anadolu bölgesinden bir il geç');

  final String title;
  final String how;
  const Accessory(this.title, this.how);
}

/// Kazanılan aksesuarlar (Bubu hepsini birlikte takar; kep fesin yerine geçer).
/// Bölge kimliği → rozeti (trRegions sırasıyla aynı).
const regionPins = <String, Accessory>{
  'marmara': Accessory.pinMarmara,
  'ege': Accessory.pinEge,
  'akdeniz': Accessory.pinAkdeniz,
  'ic': Accessory.pinIc,
  'karadeniz': Accessory.pinKaradeniz,
  'dogu': Accessory.pinDogu,
  'gdogu': Accessory.pinGdogu,
};

Set<Accessory> earnedAccessories({
  required int bestStreak,
  required int seenWords,
  required int roomsDone,
  int journeyPassed = 0,
}) => {
  for (final r in trRegions)
    if (journeyPassed >= r.first) regionPins[r.id]!,
  if (bestStreak >= 7) Accessory.fez,
  if (roomsDone >= 1) Accessory.scarf,
  if (bestStreak >= 30) Accessory.nazar,
  if (companionStage(seenWords) >= 2) Accessory.glasses,
  if (companionStage(seenWords) >= 3) Accessory.cap,
};

// ---------------------------------------------------------------------------
// Günün görevi ve ev
// ---------------------------------------------------------------------------

class DailyTask {
  final String day;
  final List<String> ids;
  final Map<String, int> correct;

  DailyTask({required this.day, required this.ids, Map<String, int>? correct})
    : correct = correct ?? {};

  int countOf(String id) => correct[id] ?? 0;
  bool isDone(String id) => countOf(id) >= HouseRules.correctNeeded;
  int get doneCount => ids.where(isDone).length;
  bool get complete => ids.isNotEmpty && doneCount == ids.length;

  /// Toplam ilerleme (0–1): her kelime 3 doğru.
  double get progress => ids.isEmpty
      ? 0
      : ids
                .map((i) => countOf(i).clamp(0, HouseRules.correctNeeded))
                .fold<int>(0, (a, b) => a + b) /
            (ids.length * HouseRules.correctNeeded);

  factory DailyTask.fromJson(Map<String, dynamic> j) => DailyTask(
    day: j['day'] as String,
    ids: (j['ids'] as List).cast<String>(),
    correct: (j['c'] as Map? ?? {}).map(
      (k, v) => MapEntry(k as String, v as int),
    ),
  );

  Map<String, dynamic> toJson() => {'day': day, 'ids': ids, 'c': correct};
}

/// Bubu'nun evi: yerleştirilen çiniler sırayla (her çini bir kelime).
///
/// Şimdilik tek kat var. Ev bitince yeni çiniler "çini sandığında" birikir;
/// yeni katlar eklenince sandıktakiler oraya yerleşir (hiçbir emek kaybolmaz).
class House {
  final List<String> tiles;
  House([List<String>? tiles]) : tiles = tiles ?? [];

  /// Şu an açık olan katlardaki toplam yuva.
  static int get capacity => HouseRules.tilesPerFloor * HouseRules.floorsOpen;

  int get placed => tiles.length < capacity ? tiles.length : capacity;

  /// Açık katların hepsi döşendi mi (devamı gelecek).
  bool get complete => tiles.length >= capacity;

  /// Ev bittikten sonra sandıkta bekleyen çini sayısı.
  int get stored => tiles.length - placed;

  /// Şu an döşenen oda (0..rooms-1). Ev bittiyse son oda.
  int get roomIndex => complete
      ? HouseRules.rooms.length - 1
      : (placed % HouseRules.tilesPerFloor) ~/ HouseRules.tilesPerRoom;
  int get tilesInRoom =>
      complete ? HouseRules.tilesPerRoom : placed % HouseRules.tilesPerRoom;

  /// Tamamlanan oda sayısı.
  int get roomsDone => placed ~/ HouseRules.tilesPerRoom;

  /// Bir odanın çinileri (kelime id'leri).
  List<String> roomTiles(int room) {
    final start = room * HouseRules.tilesPerRoom;
    if (start >= placed) return const [];
    final end = (start + HouseRules.tilesPerRoom).clamp(0, placed);
    return tiles.sublist(start, end);
  }

  String get roomName => HouseRules.rooms[roomIndex];

  factory House.fromJson(List<dynamic>? j) =>
      House([...(j ?? const []).cast<String>()]);
  List<String> toJson() => tiles;
}

/// Görev cevabının sonucu (arayüz kutlama gösterir).
enum TaskEvent {
  tilePlaced,
  roomDone,

  /// Ev (açık katların hepsi) bu çiniyle tamamlandı.
  houseDone,

  /// Ev zaten bitmişti, çini sandığa kondu.
  tileStored,
  taskDone,
}

/// Günün görev kelimelerini seçer: önce zorlanılanlar (en fazla 2), sonra
/// yeniler; yetmezse tekrar kelimeleri. Evde zaten çini olanlar tercih edilmez.
List<String> pickTaskWords({
  required List<String> struggling,
  required List<String> fresh,
  required List<String> review,
  required Set<String> inHouse,
  int size = HouseRules.taskSize,
}) {
  final out = <String>[];
  void take(Iterable<String> src, int max) {
    for (final id in src) {
      if (out.length >= size || max <= 0) return;
      if (inHouse.contains(id) || out.contains(id)) continue;
      out.add(id);
      max--;
    }
  }

  take(struggling, 2);
  take(fresh, size);
  take(review, size);
  // Hâlâ eksikse evdekiler de olabilir (tüm kelimeler çiniyse).
  for (final id in [...struggling, ...fresh, ...review]) {
    if (out.length >= size) break;
    if (!out.contains(id)) out.add(id);
  }
  return out;
}
