import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';

/// Türkiye yolculuğu: her gün plaka sırasıyla bir şehir (01 Adana … 81 Düzce).
/// Günün görevi bitince şehir geçilir; günde en fazla 1 şehir ilerlenir.
const journeyTotal = 81;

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
  const JourneyData(this.provinces, this.bounds, this.facts);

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
    return _cache = JourneyData(provinces, all ?? Rect.zero, facts);
  }
}
