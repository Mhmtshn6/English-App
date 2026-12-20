import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/companion.dart';
import 'package:kelime_kilidi/logic/stats.dart';
import 'package:kelime_kilidi/services/reminders.dart';

void main() {
  group('Bubu canlılığı', () {
    final now = DateTime(2026, 12, 10, 12);
    Stats last(String? day) => Stats(lastActiveDay: day);

    test('bugün veya dün çalışıldıysa tam canlı', () {
      expect(companionVitality(last('2026-12-10'), now), 1.0);
      expect(companionVitality(last('2026-12-09'), now), 1.0);
      expect(companionVitality(last(null), now), 1.0);
    });

    test('çalışılmayan her gün biraz daha solar', () {
      expect(companionVitality(last('2026-12-08'), now), 0.7);
      expect(companionVitality(last('2026-12-07'), now), 0.45);
      expect(companionVitality(last('2026-12-01'), now), 0.2);
      expect(daysMissed(last('2026-12-07'), now), 2);
    });
  });

  test('büyüme ve aksesuarlar', () {
    expect(companionStage(10), 0);
    expect(companionStage(200), 2);
    expect(earnedAccessories(bestStreak: 8, seenWords: 500, roomsDone: 1), {
      Accessory.fez,
      Accessory.scarf,
      Accessory.glasses,
      Accessory.cap,
    });
    expect(
      earnedAccessories(bestStreak: 0, seenWords: 0, roomsDone: 0),
      isEmpty,
    );
  });

  test('günün görevi: 3 doğru = çini, ilerleme', () {
    final t = DailyTask(day: 'd', ids: ['a', 'b']);
    t.correct['a'] = 3;
    t.correct['b'] = 1;
    expect(t.isDone('a'), true);
    expect(t.doneCount, 1);
    expect(t.complete, false);
    expect(t.progress, closeTo(4 / 6, 1e-9));
    final back = DailyTask.fromJson(t.toJson());
    expect(back.countOf('b'), 1);
  });

  test(
    'ev: 15 çinide oda; ev bitince yeni kat açılmaz, çiniler sandıkta birikir',
    () {
      final h = House([for (var i = 0; i < 16; i++) 'w$i']);
      expect(h.roomsDone, 1);
      expect(h.roomIndex, 1);
      expect(h.roomName, 'Mutfak');
      expect(h.tilesInRoom, 1);
      expect(h.roomTiles(0).length, 15);
      expect(h.roomTiles(1), ['w15']);
      expect(h.roomTiles(2), isEmpty);
      final full = House([for (var i = 0; i < House.capacity + 4; i++) 'w$i']);
      expect(full.complete, true);
      expect(full.stored, 4);
      expect(full.roomsDone, HouseRules.rooms.length);
      expect(full.roomIndex, HouseRules.rooms.length - 1);
      expect(
        full.roomTiles(HouseRules.rooms.length - 1).length,
        HouseRules.tilesPerRoom,
      );
    },
  );

  test(
    'görev kelimeleri: önce en fazla 2 zor, sonra yeni; evdekiler atlanır',
    () {
      final ids = pickTaskWords(
        struggling: ['h1', 'h2', 'h3'],
        fresh: ['n1', 'n2', 'n3', 'n4'],
        review: ['r1'],
        inHouse: {'n1'},
      );
      expect(ids, ['h1', 'h2', 'n2', 'n3', 'n4']);
    },
  );

  test('bildirimler Bubu ağzından ve kaç gün kaçırıldığına göre', () {
    final today = Reminders.message(
      dayOffset: 0,
      lastCall: false,
      streak: 5,
      studiedToday: false,
      missedBeforeToday: 0,
    );
    expect(today.title, contains('5 günlük serimiz'));
    final tomorrowAfterStudy = Reminders.message(
      dayOffset: 1,
      lastCall: false,
      streak: 5,
      studiedToday: true,
      missedBeforeToday: 0,
    );
    expect(tomorrowAfterStudy.title, contains('bekliyor'));
    final tomorrowNoStudy = Reminders.message(
      dayOffset: 1,
      lastCall: false,
      streak: 0,
      studiedToday: false,
      missedBeforeToday: 0,
    );
    expect(tomorrowNoStudy.title, contains('soldu'));
    final gone = Reminders.message(
      dayOffset: 2,
      lastCall: false,
      streak: 0,
      studiedToday: false,
      missedBeforeToday: 1,
    );
    expect(gone.title, contains('kayboluyor'));
  });
}
