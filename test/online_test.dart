import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/models/pack.dart';
import 'package:kelime_kilidi/services/online.dart';
import 'package:kelime_kilidi/services/reminders.dart';

void main() {
  group('Hatırlatıcı planı', () {
    test('bugün çalışılmadıysa bugün akşam + son uyarı + sonraki 2 gün', () {
      final p = Reminders.plan(
        now: DateTime(2026, 12, 3, 10),
        studiedToday: false,
        hour: 20,
        minute: 0,
        streak: 5,
      );
      expect(p.map((e) => e.id), [100, 101, 102, 110]);
      expect(p.first.at, DateTime(2026, 12, 3, 20));
      expect(p.last.at, DateTime(2026, 12, 3, 22, 30));
    });

    test('bugün çalışıldıysa bugünkü bildirim yok', () {
      final p = Reminders.plan(
        now: DateTime(2026, 12, 3, 10),
        studiedToday: true,
        hour: 20,
        minute: 0,
        streak: 5,
      );
      expect(p.map((e) => e.id), [101, 102]);
      expect(p.first.at, DateTime(2026, 12, 4, 20));
    });

    test('saat geçtiyse bugünkü atlanır, seri yoksa son uyarı yok', () {
      final p = Reminders.plan(
        now: DateTime(2026, 12, 3, 21),
        studiedToday: false,
        hour: 20,
        minute: 0,
        streak: 0,
      );
      expect(p.map((e) => e.id), [101, 102]);
    });

    test('ay sonu geçişi', () {
      final p = Reminders.plan(
        now: DateTime(2026, 12, 31, 23),
        studiedToday: false,
        hour: 20,
        minute: 0,
        streak: 3,
      );
      expect(p.first.at, DateTime(2027, 1, 1, 20));
    });
  });

  test('sözlük yanıtı ayrıştırma', () {
    const body =
        '[{"word":"resilient","phonetic":"/rɪˈzɪliənt/","phonetics":[],'
        '"meanings":[{"partOfSpeech":"adjective","definitions":[{"definition":"Able to recover quickly.",'
        '"example":"She is resilient.","synonyms":["tough"]}],"synonyms":["flexible"],"antonyms":["fragile"]}]}]';
    final e = Online.parseDictionary(body)!;
    expect(e.phonetic, '/rɪˈzɪliənt/');
    expect(e.senses.single.definition, 'Able to recover quickly.');
    expect(e.senses.single.example, 'She is resilient.');
    expect(e.synonyms, containsAll(['tough', 'flexible']));
    expect(e.antonyms, ['fragile']);
    expect(Online.parseDictionary('{"title":"No Definitions Found"}'), isNull);
  });

  test('tüm paket dosyaları geçerli, kimlikler benzersiz', () {
    final index = jsonDecode(
      File('packs/index.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final ids = <String>{};
    final keys = <String>{};
    final core =
        jsonDecode(File('assets/words/core.json').readAsStringSync()) as List;
    for (final w in core) {
      ids.add(w['id'] as String);
      keys.add('${(w['en'] as String).toLowerCase()}|${w['pos']}');
    }
    var total = core.length;
    for (final p in (index['packs'] as List).cast<Map<String, dynamic>>()) {
      final pack = InstalledPack.fromJson(
        jsonDecode(File('packs/${p['id']}.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      expect(pack.words.length, p['count'], reason: p['id'] as String);
      for (final w in pack.words) {
        expect(ids.add(w.id), true, reason: 'tekrar eden id ${w.id}');
        expect(
          keys.add('${w.en.toLowerCase()}|${w.pos}'),
          true,
          reason: 'tekrar eden kelime ${w.en}',
        );
        expect(w.ex.isNotEmpty && w.exTr.isNotEmpty, true, reason: w.id);
      }
      total += pack.words.length;
      if (p['offline'] == true) {
        expect(File('assets/packs/${p['id']}.json').existsSync(), true);
      }
    }
    expect(total, greaterThanOrEqualTo(1200));
  });

  test('Tatoeba yanıtı: yalnızca Türkçe çevirisi olan cümleler alınır', () {
    const body =
        '{"data":[{"text":"I am resilient.","translations":[{"lang":"tur","text":"Ben dayanıklıyım."}]},'
        '{"text":"No tr.","translations":[{"lang":"deu","text":"x"}]}]}';
    final l = Online.parseTatoeba(body);
    expect(l.length, 1);
    expect(l.first.en, 'I am resilient.');
    expect(l.first.tr, 'Ben dayanıklıyım.');
    expect(Online.parseTatoeba('{}'), isEmpty);
  });
}
