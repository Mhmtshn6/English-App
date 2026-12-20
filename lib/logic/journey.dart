import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';

import '../models/word.dart';

/// Türkiye yolculuğu: her gün plaka sırasıyla bir şehir (01 Adana … 81 Düzce).
/// Günün görevi bitince şehir geçilir; günde en fazla 1 şehir ilerlenir.
const journeyTotal = 81;

/// Şehir kelimelerinin seviye etiketi. Kimlik: `city_PLAKA_SIRA`.
const cityWordLevel = 'SEHIR';

/// Her şehrin kelimeleri (assets/tr_words.json). Şehir görülünce normal
/// çalışmaya katılır.
Future<List<Word>> loadCityWords() async {
  final list =
      jsonDecode(await rootBundle.loadString('assets/tr_words.json')) as List;
  return [
    for (final e in list.cast<Map<String, dynamic>>())
      for (final (i, w)
          in (e['w'] as List).cast<Map<String, dynamic>>().indexed)
        Word(
          id: 'city_${e['p']}_$i',
          en: w['en'] as String,
          tr: w['tr'] as String,
          lvl: cityWordLevel,
          ex: (w['ex'] ?? '') as String,
        ),
  ];
}

/// Plaka kodu sırasıyla il adları (indeks = plaka - 1).
const trCityNames = <String>[
  'Adana', 'Adıyaman', 'Afyonkarahisar', 'Ağrı', 'Amasya', 'Ankara', //
  'Antalya', 'Artvin', 'Aydın', 'Balıkesir', 'Bilecik', 'Bingöl', //
  'Bitlis', 'Bolu', 'Burdur', 'Bursa', 'Çanakkale', 'Çankırı', //
  'Çorum', 'Denizli', 'Diyarbakır', 'Edirne', 'Elazığ', 'Erzincan', //
  'Erzurum', 'Eskişehir', 'Gaziantep', 'Giresun', 'Gümüşhane', 'Hakkâri', //
  'Hatay', 'Isparta', 'Mersin', 'İstanbul', 'İzmir', 'Kars', //
  'Kastamonu', 'Kayseri', 'Kırklareli', 'Kırşehir', 'Kocaeli', 'Konya', //
  'Kütahya', 'Malatya', 'Manisa', 'Kahramanmaraş', 'Mardin', 'Muğla', //
  'Muş', 'Nevşehir', 'Niğde', 'Ordu', 'Rize', 'Sakarya', //
  'Samsun', 'Siirt', 'Sinop', 'Sivas', 'Tekirdağ', 'Tokat', //
  'Trabzon', 'Tunceli', 'Şanlıurfa', 'Uşak', 'Van', 'Yozgat', //
  'Zonguldak', 'Aksaray', 'Bayburt', 'Karaman', 'Kırıkkale', 'Batman', //
  'Şırnak', 'Bartın', 'Ardahan', 'Iğdır', 'Yalova', 'Karabük', //
  'Kilis', 'Osmaniye', 'Düzce',
];

String cityName(int plate) =>
    trCityNames[(plate - 1).clamp(0, trCityNames.length - 1)];

/// Coğrafi bölgeler ve illeri (plaka kodlarıyla).
class TrRegion {
  final String id;
  final String name;
  final String emoji;
  final List<int> plates;
  const TrRegion(this.id, this.name, this.emoji, this.plates);
  int get first => plates.reduce((a, b) => a < b ? a : b);
  int get last => plates.reduce((a, b) => a > b ? a : b);

  /// Plaka sırasıyla ilerlendiği için geçilen il sayısı = plaka <= geçilen.
  int passedCount(int passed) => plates.where((p) => p <= passed).length;
}

const trRegions = <TrRegion>[
  TrRegion('marmara', 'Marmara', '🌉', [
    10,
    11,
    16,
    17,
    22,
    34,
    39,
    41,
    54,
    59,
    77,
  ]),
  TrRegion('ege', 'Ege', '🫒', [3, 9, 20, 35, 43, 45, 48, 64]),
  TrRegion('akdeniz', 'Akdeniz', '🍊', [1, 7, 15, 31, 32, 33, 46, 80]),
  TrRegion('ic', 'İç Anadolu', '🌾', [
    6,
    18,
    26,
    38,
    40,
    42,
    50,
    51,
    58,
    66,
    68,
    70,
    71,
  ]),
  TrRegion('karadeniz', 'Karadeniz', '🍵', [
    5,
    8,
    14,
    19,
    28,
    29,
    37,
    52,
    53,
    55,
    57,
    60,
    61,
    67,
    69,
    74,
    78,
    81,
  ]),
  TrRegion('dogu', 'Doğu Anadolu', '🏔️', [
    4,
    12,
    13,
    23,
    24,
    25,
    30,
    36,
    44,
    49,
    62,
    65,
    75,
    76,
  ]),
  TrRegion('gdogu', 'Güneydoğu Anadolu', '🥜', [
    2,
    21,
    27,
    47,
    56,
    63,
    72,
    73,
    79,
  ]),
];

TrRegion regionOf(int plate) =>
    trRegions.firstWhere((r) => r.plates.contains(plate));

/// Plaka kodu iki haneli: 1 → "01".
String plateText(int plate) => plate.toString().padLeft(2, '0');

class TrProvince {
  final int plate;
  final Path path;
  final Rect bounds;
  const TrProvince(this.plate, this.path, this.bounds);
}

/// Haritadaki 81 il (assets/tr_map.json, Natural Earth, kamu malı) ve
/// şehir bilgileri (assets/tr_cities.json).
class JourneyData {
  final Map<int, TrProvince> provinces;
  final Rect bounds;
  final Map<int, List<String>> facts;

  /// Şehir bilgisinin basit İngilizcesi (assets/tr_cities_en.json).
  final Map<int, String> en;
  const JourneyData(this.provinces, this.bounds, this.facts, this.en);

  static JourneyData? _cache;

  static Future<JourneyData> load() async {
    final c = _cache;
    if (c != null) return c;
    final map = jsonDecode(
      await rootBundle.loadString('assets/tr_map.json'),
    ) as Map<String, dynamic>;
    final cities = jsonDecode(
      await rootBundle.loadString('assets/tr_cities.json'),
    ) as List;
    final provinces = <int, TrProvince>{};
    Rect? all;
    for (final e in (map['provinces'] as List).cast<Map<String, dynamic>>()) {
      final path = Path();
      Rect? b;
      for (final ring in (e['r'] as List)) {
        final pts = (ring as List)
            .map(
              (p) => Offset((p[0] as num).toDouble(), (p[1] as num).toDouble()),
            )
            .toList();
        if (pts.length < 3) continue;
        path.addPolygon(pts, true);
        final r = Path()..addPolygon(pts, true);
        b = b == null ? r.getBounds() : b.expandToInclude(r.getBounds());
      }
      if (b == null) continue;
      final plate = e['p'] as int;
      provinces[plate] = TrProvince(plate, path, b);
      all = all == null ? b : all.expandToInclude(b);
    }
    final facts = <int, List<String>>{
      for (final c in cities.cast<Map<String, dynamic>>())
        c['p'] as int: (c['b'] as List).cast<String>(),
    };
    final enList = jsonDecode(
      await rootBundle.loadString('assets/tr_cities_en.json'),
    ) as List;
    final en = <int, String>{
      for (final e in enList.cast<Map<String, dynamic>>())
        e['p'] as int: e['e'] as String,
    };
    return _cache = JourneyData(provinces, all ?? Rect.zero, facts, en);
  }
}
