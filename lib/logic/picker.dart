import 'dart:math' as math;

import '../models/word.dart';
import 'srs.dart';

/// Sıradaki kartları seçer: önce zamanı gelen tekrarlar, sonra yeni kelimeler,
/// sonra (gerekirse) zamanı yaklaşan kelimeler.
List<Word> pickQueue({
  required List<Word> words,
  required Map<String, CardState> cards,
  required Set<String> levels,
  required int nowMs,
  required int newAllowance,
  required int n,
  bool fillWithUpcoming = true,
  Set<String> exclude = const {},
  bool Function(Word)? alsoActive,
}) {
  bool active(Word w) =>
      w.custom || levels.contains(w.lvl) || (alsoActive?.call(w) ?? false);
  final out = <Word>[];
  final used = <String>{...exclude};

  void add(Word w) {
    if (out.length < n && used.add(w.id)) out.add(w);
  }

  final byId = {for (final w in words) w.id: w};

  final due =
      cards.values
          .where((c) => c.isDue(nowMs) && byId.containsKey(c.wordId))
          .toList()
        ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
  for (final c in due) {
    add(byId[c.wordId]!);
  }

  if (newAllowance > 0) {
    var added = 0;
    // Kullanıcının kendi kelimeleri önce gelir.
    // (List.sort kararlı değil; sırayı korumak için iki ayrı liste.)
    bool isFresh(Word w) => active(w) && (cards[w.id]?.isNew ?? true);
    final fresh = [
      ...words.where((w) => w.custom && isFresh(w)),
      ...words.where((w) => !w.custom && isFresh(w)),
    ];
    for (final w in fresh) {
      if (added >= newAllowance) break;
      if (!used.contains(w.id)) {
        add(w);
        added++;
      }
    }
  }

  if (fillWithUpcoming && out.length < n) {
    final upcoming =
        cards.values
            .where(
              (c) =>
                  !c.isNew &&
                  byId.containsKey(c.wordId) &&
                  active(byId[c.wordId]!),
            )
            .toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    for (final c in upcoming) {
      add(byId[c.wordId]!);
    }
  }
  return out;
}

/// Çoktan seçmeli soru için yanlış şıklar. Aynı türden kelimeler tercih edilir.
List<Word> pickDistractors(
  Word target,
  List<Word> pool,
  int count, {
  math.Random? rng,
}) {
  final r = rng ?? math.Random();
  final others =
      pool
          .where(
            (w) =>
                w.id != target.id &&
                w.tr.toLowerCase() != target.tr.toLowerCase() &&
                w.en.toLowerCase() != target.en.toLowerCase(),
          )
          .toList()
        ..shuffle(r);
  others.sort((a, b) {
    final sa = (a.pos == target.pos ? 0 : 2) + (a.lvl == target.lvl ? 0 : 1);
    final sb = (b.pos == target.pos ? 0 : 2) + (b.lvl == target.lvl ? 0 : 1);
    return sa.compareTo(sb);
  });
  return others.take(count).toList();
}

/// Yazma modu: cevabı ne kadar doğru?
Grade gradeTyped(String input, String expected) {
  String norm(String s) => s
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'^(to|a|an|the)\s+'), '')
      .replaceAll(RegExp(r'\s+'), ' ');
  final a = norm(input), b = norm(expected);
  if (a.isEmpty) return Grade.dontKnow;
  if (a == b) return Grade.know;
  final d = levenshtein(a, b);
  if (d <= (b.length >= 6 ? 2 : 1)) return Grade.unsure;
  return Grade.dontKnow;
}

int levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0);
    cur[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = math.min(
        math.min(cur[j - 1] + 1, prev[j] + 1),
        prev[j - 1] + cost,
      );
    }
    prev = cur;
  }
  return prev[b.length];
}

/// "en;tr" veya "en - tr" satırlarından kelime listesi çıkarır.
List<({String en, String tr})> parseBulk(String text) {
  final out = <({String en, String tr})>[];
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final m = RegExp(r'^(.+?)\s*(?:;|\t|=|:|\s-\s|,)\s*(.+)$').firstMatch(line);
    if (m == null) continue;
    final en = m.group(1)!.trim(), tr = m.group(2)!.trim();
    if (en.isNotEmpty && tr.isNotEmpty) out.add((en: en, tr: tr));
  }
  return out;
}

/// YDS tarzı boşluk doldurma: örnek cümlede kelimeyi "_____" ile değiştirir.
/// Kelime cümlede bulunamazsa null döner.
String? clozeOf(Word w) {
  final ex = w.ex;
  if (ex.isEmpty) return null;
  final en = w.en.trim().toLowerCase();
  if (en.contains(' ')) {
    final i = ex.toLowerCase().indexOf(en);
    if (i < 0) return null;
    return '${ex.substring(0, i)}_____${ex.substring(i + en.length)}';
  }
  // Çekimli halleri de yakala: borrow -> borrowed, study -> studied, make -> making.
  var stem = en;
  if (stem.length > 4 && (stem.endsWith('e') || stem.endsWith('y'))) {
    stem = stem.substring(0, stem.length - 1);
  }
  final re = RegExp(
    r'\b' + RegExp.escape(stem) + r'[a-z]*\b',
    caseSensitive: false,
  );
  final m = re.firstMatch(ex);
  if (m == null) return null;
  return '${ex.substring(0, m.start)}_____${ex.substring(m.end)}';
}
