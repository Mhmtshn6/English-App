import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/groups.dart';
import 'package:kelime_kilidi/logic/srs.dart';
import 'package:kelime_kilidi/models/word.dart';

void main() {
  final now = DateTime(2026, 12, 4, 12).millisecondsSinceEpoch;
  final words = [
    for (final id in ['a', 'b', 'c', 'd', 'e'])
      Word(id: id, en: id, tr: id, lvl: 'A1'),
    const Word(id: 'z', en: 'z', tr: 'z', lvl: 'C1'), // seçili seviyede değil
  ];
  bool active(Word w) => w.lvl == 'A1';

  // a: biliyor, b: emin değil, c: bilmiyor (2 kez), d: hiç görülmedi,
  // e: önce bilmiyor sonra biliyor.
  var e = Srs.apply(const CardState(wordId: 'e'), Grade.dontKnow, now);
  e = Srs.apply(e, Grade.know, now + 1000);
  var c = Srs.apply(const CardState(wordId: 'c'), Grade.dontKnow, now);
  c = Srs.apply(c, Grade.dontKnow, now + 2000);
  final cards = {
    'a': Srs.apply(const CardState(wordId: 'a'), Grade.know, now),
    'b': Srs.apply(const CardState(wordId: 'b'), Grade.unsure, now),
    'c': c,
    'e': e,
  };

  List<String> ids(WordGroup g) => [
    for (final w in wordsInGroup(
      g,
      words: words,
      cards: cards,
      active: active,
      nowMs: now + 5000,
    ))
      w.id,
  ];

  test('Yeni kelimeler: yalnızca görülmemiş ve seçili seviyedekiler', () {
    expect(ids(WordGroup.fresh), ['d']);
  });

  test('Zorlandıklarım: son cevabı emin değil / bilmiyor olanlar', () {
    // c en çok yanlış yapılan, önce gelir; e son cevabı "biliyorum" olduğu için yok.
    expect(ids(WordGroup.struggling), ['c', 'b']);
  });

  test('Tekrar: görülen her kelime (biliyor, emin değil, bilmiyor)', () {
    expect(ids(WordGroup.review).toSet(), {'a', 'b', 'c', 'e'});
  });

  test('son cevabı olmayan eski kayıtlar kutudan tahmin edilir', () {
    const old = CardState(wordId: 'x', box: 1, seen: 3, wrong: 2, correct: 1);
    expect(old.isStruggling, true);
    const good = CardState(wordId: 'y', box: 3, seen: 3, correct: 3);
    expect(good.isStruggling, false);
  });

  test('son cevap JSON ile saklanır', () {
    final back = CardState.fromJson(cards['b']!.toJson());
    expect(back.lastGrade, Grade.unsure.index);
    expect(back.isStruggling, true);
  });
}
