import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/daily_task.dart';

void main() {
  final pool = TaskPool.fromJson(
    jsonDecode(File('assets/tasks/pool.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  test('havuz dolu ve her cümlenin boşluk kelimesi cümlede var', () {
    expect(pool.words.length, greaterThan(60));
    expect(pool.sentences.length, greaterThan(40));
    for (final s in pool.sentences) {
      final key = pool.meta[s.id]!.key;
      expect(blankSentence(s.en, key), contains('_____'), reason: s.en);
      expect(sentenceTokens(s.en).length, lessThanOrEqualTo(11));
    }
  });

  test('günün görevi: 2 zor + 1 orta kelime, 1 zor + 1 orta cümle', () {
    final ids = pool.pickDay(used: {}, knownEn: {}, rng: math.Random(1));
    expect(ids.length, 5);
    final metas = ids.map((i) => pool.meta[i]!).toList();
    expect(metas.where((m) => !m.sentence && m.hard).length, 2);
    expect(metas.where((m) => !m.sentence && !m.hard).length, 1);
    expect(metas.where((m) => m.sentence && m.hard).length, 1);
    expect(metas.where((m) => m.sentence && !m.hard).length, 1);
  });

  test('daha önce çıkanlar ve paketlerde olan kelimeler önce elenir', () {
    final first = pool.pickDay(used: {}, knownEn: {}, rng: math.Random(2));
    final second = pool.pickDay(
      used: first.toSet(),
      knownEn: {},
      rng: math.Random(2),
    );
    expect(second.toSet().intersection(first.toSet()), isEmpty);

    final hardWord = pool.words.firstWhere((w) => pool.meta[w.id]!.hard);
    for (var seed = 0; seed < 20; seed++) {
      final ids = pool.pickDay(
        used: {},
        knownEn: {hardWord.en.toLowerCase()},
        rng: math.Random(seed),
      );
      expect(ids, isNot(contains(hardWord.id)));
    }
  });

  test('havuz bitince eskiler tekrar gelir (görev boş kalmaz)', () {
    final all = {
      for (final w in [...pool.words, ...pool.sentences]) w.id,
    };
    final ids = pool.pickDay(used: all, knownEn: {}, rng: math.Random(3));
    expect(ids.length, 5);
  });

  test('yazma: tam doğru, büyük harf, uzun kelimede tek harf hatası', () {
    expect(spellMatches('serendipity', 'Serendipity'), isTrue);
    expect(spellMatches('serendipity', 'serendipty'), isTrue);
    expect(spellMatches('serendipity', 'serenity'), isFalse);
    expect(spellMatches('nap', 'nab'), isFalse);
    expect(spellMatches('jot down', 'jot  down'), isTrue);
    expect(spellMatches('nap', ''), isFalse);
    expect(spellHint('nap'), 'n _ _');
  });

  test('cümle dizme ve boşluk', () {
    const s = 'Had I known, I would have called you.';
    expect(sentenceTokens(s), [
      'Had',
      'I',
      'known',
      'I',
      'would',
      'have',
      'called',
      'you',
    ]);
    expect(sentenceEnd(s), '.');
    expect(orderMatches(sentenceTokens(s), s), isTrue);
    expect(
      orderMatches(['I', 'Had', ...sentenceTokens(s).skip(2)], s),
      isFalse,
    );
    expect(blankSentence(s, 'known'), 'Had I _____, I would have called you.');
    expect(
      blankSentence("You needn't have bought me a present.", "needn't"),
      'You _____ have bought me a present.',
    );
  });

  test('soru tipleri: ilk tur tanıtıcı, aynı tip art arda gelmez', () {
    const hardWord = TaskMeta(sentence: false, hard: true);
    const hardSentence = TaskMeta(sentence: true, hard: true, key: 'x');
    final rng = math.Random(5);
    expect(nextQuestion(hardWord, 0, null, rng), TaskQ.meaning);
    expect(nextQuestion(hardSentence, 0, null, rng), TaskQ.translation);
    for (var i = 0; i < 50; i++) {
      expect(nextQuestion(hardWord, 1, TaskQ.spell, rng), isNot(TaskQ.spell));
      expect(
        questionTypes(hardSentence),
        contains(nextQuestion(hardSentence, 2, null, rng)),
      );
    }
  });
}
