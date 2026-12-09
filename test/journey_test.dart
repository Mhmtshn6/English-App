import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/journey.dart';

void main() {
  test('81 il adı plaka sırasıyla ve plaka metni iki haneli', () {
    expect(trCityNames.length, journeyTotal);
    expect(cityName(1), 'Adana');
    expect(cityName(34), 'İstanbul');
    expect(cityName(81), 'Düzce');
    expect(plateText(1), '01');
    expect(plateText(81), '81');
  });

  test('şehir bilgileri ve harita dosyası 81 il için tutarlı', () {
    final cities =
        jsonDecode(File('assets/tr_cities.json').readAsStringSync()) as List;
    expect(cities.length, journeyTotal);
    for (var i = 0; i < journeyTotal; i++) {
      final c = cities[i] as Map<String, dynamic>;
      expect(c['p'], i + 1);
      expect(c['n'], trCityNames[i], reason: 'plaka ${i + 1}');
      expect((c['b'] as List).length, 2);
    }
    final map =
        jsonDecode(File('assets/tr_map.json').readAsStringSync())
            as Map<String, dynamic>;
    final provinces = (map['provinces'] as List).cast<Map<String, dynamic>>();
    expect(provinces.map((e) => e['p']).toList(), [
      for (var i = 1; i <= journeyTotal; i++) i,
    ]);
    for (final p in provinces) {
      expect((p['r'] as List).isNotEmpty, isTrue, reason: 'plaka ${p['p']}');
    }
  });

  test('bölgeler 81 ili tam bir kez kapsar', () {
    final all = [for (final r in trRegions) ...r.plates]..sort();
    expect(all, [for (var i = 1; i <= journeyTotal; i++) i]);
    expect(regionOf(34).name, 'Marmara');
  });
}
