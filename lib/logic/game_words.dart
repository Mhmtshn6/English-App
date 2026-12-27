import 'dart:math' as math;

import '../app_state.dart';
import '../models/word.dart';
import 'daily_task.dart';
import 'journey.dart';
import 'stats.dart';

/// Oyunların kelime kaynağı: kullanıcının seviyesindeki ve gördüğü kelimeler,
/// yetmezse tüm kelimeler. Cümleler, görev ve şehir kelimeleri, kendi
/// eklediklerin ve boşluklu/tireli ifadeler oyunlara girmez.
/// Yalnızca bulmacada kullanılan ek kelimelerin seviye etiketi.
const puzzleWordLevel = 'BULMACA';

class GameWords {
  static final _pure = RegExp(r'^[a-z]+$');
  static const _cefr = ['A1', 'A2', 'B1', 'B2', 'C1'];

  static bool _usable(AppState s, Word w) =>
      !w.custom &&
      w.lvl != taskWordLevel &&
      w.lvl != taskSentenceLevel &&
      w.lvl != cityWordLevel &&
      !s.isSentence(w.id) &&
      _pure.hasMatch(w.en) &&
      w.tr.trim().isNotEmpty &&
      w.tr.length <= 22;

  /// Oyun havuzu (en az [minLen], en çok [maxLen] harfli kelimeler).
  static List<Word> pool(AppState s, {int minLen = 3, int maxLen = 10}) {
    final all = <Word>[];
    final seenEn = <String>{};
    for (final w in s.words) {
      if (w.en.length < minLen || w.en.length > maxLen) continue;
      if (!_usable(s, w) || !seenEn.add(w.en)) continue;
      all.add(w);
    }
    return all;
  }

  /// Kelime bulmaca havuzu: yarışma gibi seviye ayrımı yok, eldeki bütün
  /// kelimeler (görev ve şehir kelimeleri dahil). Kendi eklediklerin girmez.
  static List<Word> puzzlePool(AppState s) {
    final seenEn = <String>{};
    return [
      for (final w in [...s.words, ...s.puzzleExtra])
        if (!w.custom &&
            !s.isSentence(w.id) &&
            w.en.length >= 4 &&
            w.en.length <= 6 &&
            _pure.hasMatch(w.en) &&
            w.tr.trim().isNotEmpty &&
            w.tr.length <= 22 &&
            seenEn.add(w.en))
          w,
    ];
  }

  static bool _isSeen(AppState s, Word w) => !(s.cards[w.id]?.isNew ?? true);

  /// [n] farklı kelime seç. Önce senin seviyendeki ve gördüğün kelimeler;
  /// yaklaşık %60'ı gördüklerinden gelir (pekişsin), kalanı yeni olur.
  static List<Word> pick(
    AppState s,
    int n, {
    int minLen = 3,
    int maxLen = 10,
    Set<String> exclude = const {},
  }) {
    final rng = math.Random();
    final all = pool(
      s,
      minLen: minLen,
      maxLen: maxLen,
    ).where((w) => !exclude.contains(w.id)).toList();
    var preferred = [
      for (final w in all)
        if (s.settings.levels.contains(w.lvl) || _isSeen(s, w)) w,
    ];
    if (preferred.length < n + 4) preferred = all;
    final seen = [
      for (final w in preferred)
        if (_isSeen(s, w)) w,
    ]..shuffle(rng);
    final fresh = [
      for (final w in preferred)
        if (!_isSeen(s, w)) w,
    ]..shuffle(rng);
    final out = <Word>[];
    final trs = <String>{};
    void add(Word w) {
      if (out.length < n && trs.add(w.tr.toLowerCase())) out.add(w);
    }

    for (final w in seen.take((n * 0.6).ceil())) {
      add(w);
    }
    for (final w in fresh) {
      add(w);
    }
    for (final w in seen) {
      add(w);
    }
    for (final w in all..shuffle(rng)) {
      add(w);
    }
    return out..shuffle(rng);
  }

  /// Yanlış şıklar için aynı havuzdan rastgele kelimeler.
  static List<Word> distractors(AppState s, Word target, int n) {
    final rng = math.Random();
    final others =
        pool(s)
            .where(
              (w) =>
                  w.id != target.id &&
                  w.en != target.en &&
                  w.tr.toLowerCase() != target.tr.toLowerCase(),
            )
            .toList()
          ..shuffle(rng);
    return others.take(n).toList();
  }

  // ------------------------------------------------------------------
  // Günün kelimesi
  // ------------------------------------------------------------------

  /// Günün kelimesi adayları: 5 harfli, yalnızca a-z harfli, Türkçe anlamı
  /// kısa olan ortak kelimeler. Önce kullanıcının seviyesi; yetmezse
  /// kolaydan zora doğru diğer seviyeler eklenir.
  static List<Word> dailyCandidates(AppState s) {
    final five = [
      for (final w in pool(s, minLen: 5, maxLen: 5))
        if (_cefr.contains(w.lvl)) w,
    ]..sort((a, b) => a.en.compareTo(b.en));
    final mine = s.settings.levels.where(_cefr.contains).toSet();
    var out = [
      for (final w in five)
        if (mine.contains(w.lvl)) w,
    ];
    if (out.length < 15) {
      // Seviyeni genişlet: A1'den başlayıp B2'ye kadar ekle.
      final allowed = {...mine};
      for (final l in _cefr.take(4)) {
        allowed.add(l);
        out = [
          for (final w in five)
            if (allowed.contains(w.lvl)) w,
        ];
        if (out.length >= 15) break;
      }
    }
    return out.isEmpty ? five : out;
  }

  /// Günün kelimesi kaydı: gün, kelime kimliği, durum, deneme sayısı.
  static ({String day, String id, String state, int tries})? dailyRecord(
    AppState s,
  ) {
    final p = s.settings.dailyWord.split('|');
    if (p.length < 4) return null;
    return (day: p[0], id: p[1], state: p[2], tries: int.tryParse(p[3]) ?? 0);
  }

  /// Bugünün kelimesini belirler (gün içinde değişmez, kaydedilir).
  static Word? dailyWord(AppState s) {
    final today = dayKey(s.now);
    final rec = dailyRecord(s);
    if (rec != null && rec.day == today) {
      final w = s.wordById(rec.id);
      if (w != null) return w;
    }
    final c = dailyCandidates(s);
    if (c.isEmpty) return null;
    final h = today.codeUnits.fold<int>(
      17,
      (a, b) => (a * 31 + b) & 0x7fffffff,
    );
    // Son birkaç günün kelimesi tekrar etmesin diye gün sayısıyla kaydır.
    final w = c[h % c.length];
    s.settings.dailyWord = '$today|${w.id}||0';
    return w;
  }

  static Future<void> saveDaily(AppState s, Word w, String state, int tries) =>
      s.updateSettings(
        (x) => x.dailyWord = '${dayKey(s.now)}|${w.id}|$state|$tries',
      );

  // ------------------------------------------------------------------
  // Şehir bilmecesi
  // ------------------------------------------------------------------

  static String _fold(String t) => t
      .replaceAll('İ', 'I')
      .replaceAll('ı', 'i')
      .replaceAll('Ş', 'S')
      .replaceAll('ş', 's')
      .replaceAll('Ğ', 'G')
      .replaceAll('ğ', 'g')
      .replaceAll('Ü', 'U')
      .replaceAll('ü', 'u')
      .replaceAll('Ö', 'O')
      .replaceAll('ö', 'o')
      .replaceAll('Ç', 'C')
      .replaceAll('ç', 'c')
      .replaceAll('â', 'a')
      .replaceAll('Â', 'A');

  /// İpucu metninde şehir adı geçiyorsa "this city" ile gizler.
  static String maskCity(String text, String city) {
    final names = {city, _fold(city)};
    var out = text;
    for (final n in names) {
      out = out.replaceAll(
        RegExp(RegExp.escape(n), caseSensitive: false),
        'this city',
      );
    }
    return out;
  }
}

/// Hareketli oyunlar için kelime torbası: aynı kelimeyi arka arkaya vermez,
/// en az gösterilenleri tercih eder. Hedef kelimeler için ayrı bir "yakın
/// zamanda sorulanlar" listesi tutar.
class WordBag {
  final List<Word> pool;
  final int recentTarget;
  final int recentShown;
  final _rng = math.Random();
  final Map<String, int> _count = {};
  final List<String> _recentTargets = [];
  final List<String> _recentShown = [];
  WordBag(this.pool, {this.recentTarget = 5, this.recentShown = 4});

  Word _least(Iterable<Word> c) {
    final list = c.toList()..shuffle(_rng);
    list.sort((a, b) => (_count[a.id] ?? 0).compareTo(_count[b.id] ?? 0));
    final min = _count[list.first.id] ?? 0;
    final tied = list.where((w) => (_count[w.id] ?? 0) == min).toList();
    return tied[_rng.nextInt(tied.length)];
  }

  /// Yeni soru kelimesi (son sorulanlar hariç).
  Word target({Set<String> avoid = const {}}) {
    var c = pool.where(
      (w) => !_recentTargets.contains(w.id) && !avoid.contains(w.id),
    );
    if (c.isEmpty) c = pool.where((w) => !avoid.contains(w.id));
    if (c.isEmpty) c = pool;
    final w = _least(c);
    _count[w.id] = (_count[w.id] ?? 0) + 1;
    _recentTargets.add(w.id);
    if (_recentTargets.length > recentTarget) _recentTargets.removeAt(0);
    return w;
  }

  /// Ekrana konacak yanlış/oyalayıcı kelime (ekrandakiler ve hedef hariç).
  Word other({Set<String> avoid = const {}}) {
    var c = pool.where(
      (w) => !avoid.contains(w.id) && !_recentShown.contains(w.id),
    );
    if (c.isEmpty) c = pool.where((w) => !avoid.contains(w.id));
    if (c.isEmpty) c = pool;
    final w = _least(c);
    _count[w.id] = (_count[w.id] ?? 0) + 1;
    _recentShown.add(w.id);
    if (_recentShown.length > recentShown) _recentShown.removeAt(0);
    return w;
  }
}
