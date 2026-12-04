import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/picker.dart';
import 'package:kelime_kilidi/logic/srs.dart';
import 'package:kelime_kilidi/logic/stats.dart';
import 'package:kelime_kilidi/models/word.dart';

DateTime d(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);

void main() {
  group('SRS', () {
    const fresh = CardState(wordId: 'x');
    final now = d(1).millisecondsSinceEpoch;

    test('ilk görüşte bilinen kelime 3. kutuya atlar', () {
      final s = Srs.apply(fresh, Grade.know, now);
      expect(s.box, 3);
      expect(s.dueAt - now, const Duration(days: 7).inMilliseconds);
      expect(s.seen, 1);
    });

    test('bilinmeyen kelime 10 dk sonra tekrar gelir', () {
      final s = Srs.apply(fresh, Grade.dontKnow, now);
      expect(s.box, 1);
      expect(s.dueAt - now, const Duration(minutes: 10).inMilliseconds);
      expect(s.wrong, 1);
    });

    test('bildikçe kutu artar, unutunca 1e düşer', () {
      var s = Srs.apply(fresh, Grade.dontKnow, now);
      s = Srs.apply(s, Grade.know, now);
      expect(s.box, 2);
      s = Srs.apply(s, Grade.know, now);
      s = Srs.apply(s, Grade.know, now);
      s = Srs.apply(s, Grade.know, now);
      expect(s.box, 5);
      expect(s.isMastered, true);
      s = Srs.apply(s, Grade.dontKnow, now);
      expect(s.box, 1);
      expect(s.isMastered, false);
    });

    test('kutu 6yı geçmez', () {
      var s = Srs.apply(fresh, Grade.know, now);
      for (var i = 0; i < 10; i++) {
        s = Srs.apply(s, Grade.know, now);
      }
      expect(s.box, Srs.maxBox);
    });

    test('JSON gidiş-dönüş', () {
      final s = Srs.apply(fresh, Grade.unsure, now);
      final r = CardState.fromJson(jsonDecode(jsonEncode(s.toJson())));
      expect(r.box, s.box);
      expect(r.dueAt, s.dueAt);
    });
  });

  group('Günlük seri', () {
    test('art arda günler seriyi artırır', () {
      final st = Stats();
      st.record(Grade.know, d(1), dailyGoal: 5);
      st.record(Grade.know, d(2), dailyGoal: 5);
      st.record(Grade.know, d(3), dailyGoal: 5);
      expect(st.currentStreak(d(3)), 3);
      expect(st.bestStreak, 3);
    });

    test('bugün çalışılmadıysa seri dünden sayılır, tehlikede uyarısı', () {
      final st = Stats();
      st.record(Grade.know, d(1), dailyGoal: 5);
      st.record(Grade.know, d(2), dailyGoal: 5);
      expect(st.currentStreak(d(3, 9)), 2);
      expect(st.streakAtRisk(d(3, 9)), true);
    });

    test('bir gün atlanınca dondurucu yoksa seri sıfırlanır', () {
      final st = Stats();
      st.record(Grade.know, d(1), dailyGoal: 5);
      st.record(Grade.know, d(2), dailyGoal: 5);
      st.record(Grade.know, d(4), dailyGoal: 5);
      expect(st.currentStreak(d(4)), 1);
      expect(st.bestStreak, 2);
    });

    test('7 günde dondurucu kazanılır ve atlanan günü kurtarır', () {
      final st = Stats();
      for (var i = 1; i <= 7; i++) {
        st.record(Grade.know, d(i), dailyGoal: 5);
      }
      expect(st.freezes, 1);
      final ev = st.record(Grade.know, d(9), dailyGoal: 5); // 8. gün atlandı
      expect(ev, contains(StatEvent.freezeUsed));
      expect(st.freezes, 0);
      expect(st.currentStreak(d(9)), 8);
    });

    test('günlük hedef bir kez +50 XP verir', () {
      final st = Stats();
      final evs = <StatEvent>[];
      for (var i = 0; i < 4; i++) {
        evs.addAll(st.record(Grade.know, d(1), dailyGoal: 3));
      }
      expect(evs.where((e) => e == StatEvent.goalMet).length, 1);
      expect(st.xp, 4 * 10 + 50);
    });

    test('bilme serisi: yanlışta sıfırlanır, rekor kalır', () {
      final st = Stats();
      for (var i = 0; i < 5; i++) {
        st.record(Grade.know, d(1), dailyGoal: 50);
      }
      st.record(Grade.unsure, d(1), dailyGoal: 50);
      expect(st.knowStreak, 5);
      st.record(Grade.dontKnow, d(1), dailyGoal: 50);
      expect(st.knowStreak, 0);
      expect(st.bestKnowStreak, 5);
    });

    test('kilit ekranından gelen eski tarihli cevap seriyi bozmaz', () {
      final st = Stats();
      st.record(Grade.know, d(2), dailyGoal: 5);
      st.record(Grade.know, d(1), dailyGoal: 5); // geç işlenen eski cevap
      expect(st.lastActiveDay, '2026-12-02');
      expect(st.currentStreak(d(2)), 2);
    });

    test('ay sonu geçişi', () {
      final st = Stats();
      st.record(Grade.know, DateTime(2026, 11, 30, 12), dailyGoal: 5);
      st.record(Grade.know, DateTime(2026, 12, 1, 12), dailyGoal: 5);
      expect(st.currentStreak(DateTime(2026, 12, 1, 20)), 2);
    });

    test('seviye hesabı', () {
      expect(Stats.levelForXp(0), 1);
      expect(Stats.levelForXp(99), 1);
      expect(Stats.levelForXp(100), 2);
      expect(Stats.levelForXp(400), 3);
    });
  });

  group('Seçici', () {
    final words = [
      for (var i = 0; i < 10; i++)
        Word(id: 'a$i', en: 'w$i', tr: 't$i', lvl: 'A1', pos: 'n'),
      for (var i = 0; i < 5; i++)
        Word(id: 'b$i', en: 'x$i', tr: 'y$i', lvl: 'B1', pos: 'v'),
    ];
    final now = d(5).millisecondsSinceEpoch;

    test('önce zamanı gelen tekrarlar, sonra yeni kelimeler', () {
      final cards = {
        'a5': CardState(wordId: 'a5', box: 1, seen: 1, dueAt: now - 1000),
        'a6': CardState(wordId: 'a6', box: 2, seen: 1, dueAt: now + 99999999),
      };
      final q = pickQueue(
        words: words,
        cards: cards,
        levels: {'A1'},
        nowMs: now,
        newAllowance: 3,
        n: 10,
        fillWithUpcoming: false,
      );
      expect(q.first.id, 'a5');
      expect(q.length, 4); // 1 tekrar + 3 yeni
      expect(q.skip(1).map((w) => w.id), [
        'a0',
        'a1',
        'a2',
      ]); // paket sırası korunur
      expect(q.any((w) => w.lvl == 'B1'), false);
      expect(q.any((w) => w.id == 'a6'), false);
    });

    test('yeni hakkı bitince yaklaşan tekrarlarla doldurur', () {
      final cards = {
        'a6': CardState(wordId: 'a6', box: 2, seen: 1, dueAt: now + 1000),
      };
      final q = pickQueue(
        words: words,
        cards: cards,
        levels: {'A1'},
        nowMs: now,
        newAllowance: 0,
        n: 5,
      );
      expect(q.map((w) => w.id), ['a6']);
    });

    test('yanlış şıklar hedef kelimeyi içermez, aynı türü tercih eder', () {
      final t = words.first;
      final ds = pickDistractors(t, words, 3);
      expect(ds.length, 3);
      expect(ds.any((w) => w.id == t.id), false);
      expect(ds.every((w) => w.pos == 'n'), true);
    });

    test('yazma notlaması', () {
      expect(gradeTyped('Apple', 'apple'), Grade.know);
      expect(gradeTyped('  to borrow ', 'borrow'), Grade.know);
      expect(gradeTyped('aple', 'apple'), Grade.unsure);
      expect(gradeTyped('enviroment', 'environment'), Grade.unsure);
      expect(gradeTyped('banana', 'apple'), Grade.dontKnow);
      expect(gradeTyped('', 'apple'), Grade.dontKnow);
    });

    test('toplu ekleme ayrıştırma', () {
      final r = parseBulk(
        'resilient ; dayanıklı\nthrive=gelişmek\n\nbozuk satır\nget over - atlatmak',
      );
      expect(r.length, 3);
      expect(r[0].en, 'resilient');
      expect(r[0].tr, 'dayanıklı');
      expect(r[2].en, 'get over');
    });
  });

  test('kelime paketi geçerli ve benzersiz', () {
    final list =
        jsonDecode(File('assets/words/core.json').readAsStringSync()) as List;
    final ws = list
        .map((e) => Word.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(ws.length, greaterThanOrEqualTo(200));
    expect(ws.map((w) => w.id).toSet().length, ws.length);
    expect(ws.map((w) => w.en.toLowerCase()).toSet().length, ws.length);
    for (final w in ws) {
      expect(['A1', 'A2', 'B1', 'B2', 'C1'], contains(w.lvl), reason: w.id);
      expect(
        w.tr.isNotEmpty && w.ex.isNotEmpty && w.exTr.isNotEmpty,
        true,
        reason: w.id,
      );
    }
  });

  test('boşluk doldurma: çekimli hali ve kalıbı yakalar', () {
    Word w(String en, String ex) =>
        Word(id: en, en: en, tr: 't', pos: 'v', lvl: 'B1', ex: ex, exTr: '');
    expect(clozeOf(w('borrow', 'She borrowed my pen.')), 'She _____ my pen.');
    expect(clozeOf(w('study', 'He studied all night.')), 'He _____ all night.');
    expect(
      clozeOf(w('mitigate', 'We must mitigate the risk.')),
      'We must _____ the risk.',
    );
    expect(
      clozeOf(w('give up', 'Never give up on your dreams.')),
      'Never _____ on your dreams.',
    );
    expect(clozeOf(w('apple', 'I like fruit.')), isNull);
  });
}
