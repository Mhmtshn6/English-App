import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/confusables.dart';
import 'package:kelime_kilidi/logic/placement.dart';

void main() {
  test('seviye testi: bulunan seviye ve bir altından başlama', () {
    expect(placementDetected({}), 'A1');
    expect(
      placementDetected({'A1': 3, 'A2': 3, 'B1': 2, 'B2': 2, 'C1': 1}),
      'B2',
    );
    // Bir seviyede takılınca üstündekiler sayılmaz.
    expect(placementDetected({'A1': 3, 'A2': 1, 'B1': 3, 'B2': 3}), 'A1');
    expect(placementStart('B2'), 'B1');
    expect(placementStart('C1'), 'B2');
    expect(placementStart('A1'), 'A1');
  });

  test('akıllı hatırlatma: çalışılan saatin yarım saat öncesi', () {
    expect(smartReminderTime([22 * 60, 22 * 60]), isNull);
    // Genelde 22:00 civarı → 21:30.
    final t = smartReminderTime([
      21 * 60 + 55,
      22 * 60,
      22 * 60 + 10,
      22 * 60 + 5,
    ]);
    expect((t!.hour, t.minute), (21, 30));
    // Gece yarısına yakın çalışan: en geç 22:00.
    final late = smartReminderTime([
      23 * 60 + 50,
      23 * 60 + 40,
      23 * 60 + 55,
      23 * 60,
    ]);
    expect((late!.hour, late.minute), (22, 0));
    // Sabahçı: en erken 09:00.
    final early = smartReminderTime([7 * 60, 7 * 60, 7 * 60 + 10, 6 * 60 + 50]);
    expect((early!.hour, early.minute), (9, 0));
  });

  test('karıştırılan kelimeler: iki yönde bulunur, eşi doğru', () {
    final c = confusionFor('Effect')!;
    expect(c.partnerOf('effect'), 'affect');
    expect(confusionFor('borrow')!.partnerOf('borrow'), 'lend');
    expect(confusionFor('apple'), isNull);
    // Her çiftte iki farklı kelime ve bir ipucu var.
    for (final x in confusions) {
      expect(x.a == x.b, isFalse);
      expect(x.tip, isNotEmpty);
    }
  });
}
