import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/special_days.dart';
import 'package:kelime_kilidi/services/reminders.dart';

void main() {
  test('özel günler: sabit tarihler, bayramlar, sınav günü', () {
    expect(specialDayOn(DateTime(2026, 12, 31))?.outfit, Outfit.partyHat);
    expect(specialDayOn(DateTime(2027, 1, 1))?.outfit, Outfit.partyHat);
    expect(specialDayOn(DateTime(2026, 10, 29))?.outfit, Outfit.flag);
    expect(specialDayOn(DateTime(2026, 10, 31))?.outfit, Outfit.pumpkin);
    expect(specialDayOn(DateTime(2027, 4, 23, 22, 30))?.outfit, Outfit.flag);
    expect(specialDayOn(DateTime(2026, 12, 5)), isNull);
    // Ramazan Bayramı 3, Kurban Bayramı 4 gün sürer.
    expect(specialDayOn(DateTime(2027, 3, 11))?.name, 'Ramazan Bayramı');
    expect(specialDayOn(DateTime(2027, 3, 12)), isNull);
    expect(specialDayOn(DateTime(2027, 5, 19))?.name, 'Kurban Bayramı');
    expect(specialDayOn(DateTime(2027, 5, 20)), isNull);
    // Sınav günü her şeyin önünde.
    expect(
      specialDayOn(DateTime(2026, 10, 29), examDay: '2026-10-29')?.outfit,
      Outfit.exam,
    );
  });

  test('haftalık rapor: sıradaki pazar 19:00', () {
    // 5 Aralık 2026 cumartesi.
    expect(
      Reminders.nextWeekly(DateTime(2026, 12, 5, 10)),
      DateTime(2026, 12, 6, 19),
    );
    // Pazar 18:00 ise aynı gün, 20:00 ise bir sonraki pazar.
    expect(
      Reminders.nextWeekly(DateTime(2026, 12, 6, 18)),
      DateTime(2026, 12, 6, 19),
    );
    expect(
      Reminders.nextWeekly(DateTime(2026, 12, 6, 20)),
      DateTime(2026, 12, 13, 19),
    );
  });

  test('haftalık rapor metni', () {
    final busy = Reminders.weeklyMessage(
      const WeekReport(
        answers: 84,
        newWords: 23,
        activeDays: 6,
        streak: 12,
        hardest: 'wary',
        roomsDone: 1,
      ),
    );
    expect(busy.title, contains('Harika'));
    expect(busy.body, contains('84 cevap'));
    expect(busy.body, contains('23 yeni kelime'));
    expect(busy.body, contains('wary'));

    final idle = Reminders.weeklyMessage(
      const WeekReport(
        answers: 0,
        newWords: 0,
        activeDays: 0,
        streak: 0,
        hardest: '',
        roomsDone: 0,
      ),
    );
    expect(idle.body, contains('özledim'));
  });
}
