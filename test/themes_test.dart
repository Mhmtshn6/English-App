import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/themes.dart';
import 'package:kelime_kilidi/models/settings.dart';
import 'package:kelime_kilidi/ui/theme.dart';

void main() {
  test('üç tema baştan açık, diğerleri odalarla açılır', () {
    final free = AppPalette.values.where((p) => p.unlockedWith(0)).toList();
    expect(free, [AppPalette.lacivert, AppPalette.turkuaz, AppPalette.zumrut]);
    expect(AppPalette.nar.unlockedWith(0), isFalse);
    expect(AppPalette.nar.unlockedWith(1), isTrue);
    expect(palettesUnlockedAt(1), [AppPalette.nar]);
    expect(palettesUnlockedAt(3), [AppPalette.lale]);
    expect(palettesUnlockedAt(4), [AppPalette.gece]);
    expect(palettesUnlockedAt(2), isEmpty);
  });

  test('kilitli ya da bilinmeyen tema varsayılana düşer', () {
    expect(effectivePalette('gece', 2), AppPalette.lacivert);
    expect(effectivePalette('gece', 6), AppPalette.gece);
    expect(effectivePalette('yok', 6), AppPalette.lacivert);
  });

  test('tema ayarı kaydedilip geri okunur', () {
    final s = AppSettings()..palette = 'nar';
    expect(AppSettings.fromJson(s.toJson()).palette, 'nar');
    expect(AppSettings.fromJson({}).palette, 'lacivert');
  });

  test('her tema açık ve koyu modda kurulur, doğru/yanlış renkleri sabit', () {
    for (final p in AppPalette.values) {
      for (final b in Brightness.values) {
        final th = themeFor(p, b);
        expect(th.brightness, b);
        final c = th.extension<Cini>()!;
        final base = Cini.forPalette(AppPalette.lacivert, b);
        expect(c.green, base.green);
        expect(c.bole, base.bole);
        expect(c.unsure, base.unsure);
      }
    }
  });

  test('ana yazı rengi her temada okunur (kontrast >= 4.5)', () {
    double lum(Color c) => c.computeLuminance();
    double ratio(Color a, Color b) {
      final x = lum(a), y = lum(b);
      return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
    }

    for (final p in AppPalette.values) {
      for (final b in Brightness.values) {
        final s = themeFor(p, b).colorScheme;
        expect(
          ratio(s.primary, s.surface),
          greaterThan(4.5),
          reason: '$p $b primary',
        );
        expect(
          ratio(s.onPrimary, s.primary),
          greaterThan(4.5),
          reason: '$p $b onPrimary',
        );
        expect(
          ratio(s.secondary, s.surface),
          greaterThan(3),
          reason: '$p $b secondary',
        );
      }
    }
  });
}
