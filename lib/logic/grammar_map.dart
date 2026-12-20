import 'grammar_data.dart';

/// Haritadaki seviye türleri.
enum LevelKind { lesson, practice, quiz, review, boss }

/// Bir bölüm: birkaç konuyu bir arada işler.
class GrammarUnit {
  final int no;
  final String title;
  final List<String> topicIds;
  const GrammarUnit(this.no, this.title, this.topicIds);

  List<GrammarTopic> get topics => [
    for (final id in topicIds) grammarTopics.firstWhere((t) => t.id == id),
  ];
}

/// Haritadaki tek bir seviye (düğüm).
class GrammarLevel {
  final int n;
  final LevelKind kind;
  final GrammarUnit unit;
  final GrammarTopic? topic;
  const GrammarLevel(this.n, this.kind, this.unit, [this.topic]);

  /// İlerlemenin saklandığı anahtar. Sına seviyesi eski konu anahtarını
  /// kullanır, böylece önceki ilerleme kaybolmaz.
  String get key => switch (kind) {
    LevelKind.lesson => 'gl_${topic!.id}',
    LevelKind.practice => 'gp_${topic!.id}',
    LevelKind.quiz => 'g_${topic!.id}',
    LevelKind.review => 'gr_${unit.no}',
    LevelKind.boss => 'gb_${unit.no}',
  };

  /// Alınabilecek en yüksek puan.
  int get max => switch (kind) {
    LevelKind.lesson => 1,
    LevelKind.practice => 4,
    LevelKind.quiz => topic!.qs.length,
    LevelKind.review => 8,
    LevelKind.boss => 12,
  };

  String get label => switch (kind) {
    LevelKind.lesson => 'Lesson',
    LevelKind.practice => 'Practice',
    LevelKind.quiz => 'Quiz',
    LevelKind.review => 'Review',
    LevelKind.boss => 'Unit Test',
  };

  String get title => switch (kind) {
    LevelKind.lesson ||
    LevelKind.practice ||
    LevelKind.quiz => '${topic!.title} · $label',
    LevelKind.review => 'Bölüm ${unit.no} tekrarı',
    LevelKind.boss => 'Bölüm ${unit.no} sınavı',
  };
}

const grammarUnits = <GrammarUnit>[
  GrammarUnit(1, 'Be and Nouns', ['be', 'a_an', 'plural']),
  GrammarUnit(2, 'Demonstratives and Possessives', [
    'this_that',
    'possessive',
    'possessive_s',
  ]),
  GrammarUnit(3, 'Prepositions and Imperatives', [
    'prepositions',
    'time_prep',
    'imperative',
  ]),
  GrammarUnit(4, 'Have and Can', ['have', 'have_got', 'can', 'there']),
  GrammarUnit(5, 'Present Simple', ['present_simple', 'do_does', 'like']),
  GrammarUnit(6, 'Present Continuous and Questions', [
    'continuous',
    'wh',
    'articles',
  ]),
  GrammarUnit(7, 'Past Tenses', ['past_be', 'past_simple', 'past_cont']),
  GrammarUnit(8, 'Comparison and Quantity', [
    'comparative',
    'superlative',
    'quantity',
    'countable',
  ]),
  GrammarUnit(9, 'Future and Purpose', ['future', 'purpose', 'ing_to']),
  GrammarUnit(10, 'Present Perfect', [
    'present_perfect',
    'pp_adverbs',
    'used_to',
  ]),
  GrammarUnit(11, 'Conditionals', ['conditional1', 'conditional2']),
  GrammarUnit(12, 'Passive and Modals', ['passive', 'modals_duty']),
  GrammarUnit(13, 'Relatives and Tags', ['relative', 'tags', 'ed_ing_adj']),
];

/// Tüm seviyeler, 1'den başlayarak sürekli numaralı. Her konu 3 seviye
/// (Anla, Dene, Sına), her bölüm sonunda Tekrar ve Bölüm sınavı gelir.
final grammarLevels = _build();

List<GrammarLevel> _build() {
  final out = <GrammarLevel>[];
  var n = 1;
  for (final u in grammarUnits) {
    for (final t in u.topics) {
      out.add(GrammarLevel(n++, LevelKind.lesson, u, t));
      out.add(GrammarLevel(n++, LevelKind.practice, u, t));
      out.add(GrammarLevel(n++, LevelKind.quiz, u, t));
    }
    out.add(GrammarLevel(n++, LevelKind.review, u));
    out.add(GrammarLevel(n++, LevelKind.boss, u));
  }
  return out;
}
