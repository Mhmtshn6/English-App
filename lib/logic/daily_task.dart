import 'dart:math' as math;

import '../models/word.dart';

/// Görev havuzundaki kelimelerin seviye etiketi (normal paketlerde yok).
const taskWordLevel = 'GOREV';

/// Görev cümlelerinin seviye etiketi (kelime listesine girmez).
const taskSentenceLevel = 'CUMLE';

/// Görevdeki bir maddenin türü.
class TaskMeta {
  final bool sentence;
  final bool hard;

  /// Cümlelerde boşluk doldurmada gizlenen kelime.
  final String key;
  const TaskMeta({required this.sentence, required this.hard, this.key = ''});
}

/// Günlük görevin ayrı kaynağı: normal paketlerde olmayan zor kelimeler ve
/// cümleler (assets/tasks/pool.json, internetten güncellenebilir).
class TaskPool {
  final int version;
  final List<Word> words;
  final List<Word> sentences;
  final Map<String, TaskMeta> meta;

  const TaskPool({
    required this.version,
    required this.words,
    required this.sentences,
    required this.meta,
  });

  static const empty = TaskPool(version: 0, words: [], sentences: [], meta: {});

  bool get isEmpty => words.isEmpty && sentences.isEmpty;

  factory TaskPool.fromJson(Map<String, dynamic> j) {
    final meta = <String, TaskMeta>{};
    final words = <Word>[];
    for (final e in (j['words'] as List? ?? const [])) {
      final m = e as Map<String, dynamic>;
      final w = Word(
        id: m['id'] as String,
        en: m['en'] as String,
        tr: m['tr'] as String,
        pos: (m['pos'] ?? '') as String,
        lvl: taskWordLevel,
        ex: (m['ex'] ?? '') as String,
        exTr: (m['exTr'] ?? '') as String,
      );
      words.add(w);
      meta[w.id] = TaskMeta(sentence: false, hard: m['k'] == 'hard');
    }
    final sentences = <Word>[];
    for (final e in (j['sentences'] as List? ?? const [])) {
      final m = e as Map<String, dynamic>;
      final w = Word(
        id: m['id'] as String,
        en: m['en'] as String,
        tr: m['tr'] as String,
        lvl: taskSentenceLevel,
      );
      sentences.add(w);
      meta[w.id] = TaskMeta(
        sentence: true,
        hard: m['k'] == 'hard',
        key: (m['key'] ?? '') as String,
      );
    }
    return TaskPool(
      version: (j['version'] ?? 1) as int,
      words: words,
      sentences: sentences,
      meta: meta,
    );
  }

  List<Word> _of({required bool sentence, required bool hard}) => [
    for (final w in sentence ? sentences : words)
      if (meta[w.id]!.hard == hard) w,
  ];

  /// Günün 5 maddesi: 3 kelime (2 zor, 1 orta) ve 2 cümle (1 zor, 1 orta).
  /// Daha önce görevde çıkanlar ([used]) ve normal paketlerde zaten olan
  /// kelimeler ([knownEn]) önce elenir; havuz biterse en eskiler tekrar gelir.
  List<String> pickDay({
    required Set<String> used,
    required Set<String> knownEn,
    required math.Random rng,
  }) {
    final out = <String>[];
    void take(List<Word> from, int n) {
      final fresh = [
        for (final w in from)
          if (!used.contains(w.id) &&
              !knownEn.contains(w.en.toLowerCase()) &&
              !out.contains(w.id))
            w,
      ]..shuffle(rng);
      final rest = [
        for (final w in from)
          if (!out.contains(w.id) && !fresh.contains(w)) w,
      ]..shuffle(rng);
      out.addAll([...fresh, ...rest].take(n).map((w) => w.id));
    }

    take(_of(sentence: false, hard: true), 2);
    take(_of(sentence: false, hard: false), 1);
    take(_of(sentence: true, hard: true), 1);
    take(_of(sentence: true, hard: false), 1);
    return out..shuffle(rng);
  }
}

/// Görevde sorulabilecek soru tipleri.
enum TaskQ {
  /// Kart: anlamını biliyor musun (kendin değerlendir).
  card,

  /// İngilizce kelime, Türkçe anlamını seç.
  meaning,

  /// Türkçe anlam, İngilizcesini seç.
  english,

  /// Türkçesi verilir, İngilizcesini yaz.
  spell,

  /// İngilizce cümle, doğru çeviriyi seç.
  translation,

  /// Cümlede eksik kelimeyi seç.
  blank,

  /// Karışık kelimeleri doğru sıraya diz.
  order,
}

/// Maddenin türüne göre sorulabilecek tipler. Zorlar daha zor tiplerle gelir.
List<TaskQ> questionTypes(TaskMeta? m) {
  if (m == null) return const [TaskQ.card, TaskQ.meaning, TaskQ.english];
  if (m.sentence) {
    return m.hard
        ? const [TaskQ.order, TaskQ.blank, TaskQ.order, TaskQ.translation]
        : const [TaskQ.blank, TaskQ.translation, TaskQ.order];
  }
  // Yazma sorusu kaldırıldı (elle yazmak çok zorluyordu): yalnızca seçmeli.
  return m.hard
      ? const [TaskQ.meaning, TaskQ.english]
      : const [TaskQ.card, TaskQ.meaning, TaskQ.english];
}

/// Sıradaki soru tipi: her seferinde karışık, ama aynı tip art arda gelmez.
/// İlk turda zor bir tip yerine tanıtıcı bir tip seçilir.
TaskQ nextQuestion(TaskMeta? m, int round, TaskQ? last, math.Random rng) {
  final types = questionTypes(m);
  if (round == 0) {
    if (m == null) return TaskQ.card;
    if (m.sentence) return TaskQ.translation;
    return m.hard ? TaskQ.meaning : TaskQ.card;
  }
  final options = [
    for (final t in types)
      if (t != last) t,
  ];
  return options[rng.nextInt(options.length)];
}

/// Cümlenin kelimeleri (noktalama sondan atılır, küçük/büyük harf korunur).
List<String> sentenceTokens(String sentence) => [
  for (final t in sentence.split(RegExp(r'\s+')))
    if (t.isNotEmpty) t.replaceAll(RegExp(r'[.,!?;:]+$'), ''),
];

/// Cümlenin sonundaki noktalama ("." "?" gibi), dizmede sabit gösterilir.
String sentenceEnd(String sentence) =>
    RegExp(r'[.!?]+$').firstMatch(sentence.trim())?.group(0) ?? '';

/// Dizilen kelimeler doğru mu (büyük/küçük harf önemsiz).
bool orderMatches(List<String> placed, String sentence) {
  final want = sentenceTokens(sentence).map((t) => t.toLowerCase()).toList();
  final got = placed.map((t) => t.toLowerCase()).toList();
  if (want.length != got.length) return false;
  for (var i = 0; i < want.length; i++) {
    if (want[i] != got[i]) return false;
  }
  return true;
}

/// Boşluklu cümle: anahtar kelimenin ilk geçtiği yer "_____" olur.
String blankSentence(String sentence, String key) {
  final re = RegExp(r"(?<![\w'])" + RegExp.escape(key) + r"(?![\w'])");
  return sentence.replaceFirst(re, '_____');
}

String _norm(String s) => s
    .toLowerCase()
    .trim()
    .replaceAll(RegExp(r"[^a-z' ]"), '')
    .replaceAll(RegExp(r'\s+'), ' ');

/// Yazılan kelime doğru mu. Uzun kelimelerde tek harf hatası affedilir.
bool spellMatches(String target, String typed) {
  final a = _norm(target), b = _norm(typed);
  if (b.isEmpty) return false;
  if (a == b) return true;
  return a.length >= 7 && _lev(a, b) <= 1;
}

int _lev(String a, String b) {
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = [i, ...List.filled(b.length, 0)];
    for (var j = 1; j <= b.length; j++) {
      cur[j] = math.min(
        math.min(cur[j - 1] + 1, prev[j] + 1),
        prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
      );
    }
    prev = cur;
  }
  return prev[b.length];
}

/// Yazma sorusunda ipucu: ilk harf ve harf sayısı ("r _ _ _ _ _").
String spellHint(String target) {
  final parts = target.split(' ');
  return parts
      .map((p) => p.isEmpty ? '' : '${p[0]}${' _' * (p.length - 1)}')
      .join('   ');
}
