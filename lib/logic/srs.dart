/// Aralıklı tekrar (Leitner kutuları). Her kelimenin bir "kutusu" vardır;
/// bildikçe üst kutuya çıkar ve daha seyrek sorulur.
library;

enum Grade { know, unsure, dontKnow }

Grade gradeFromInt(int v) => Grade.values[v.clamp(0, 2)];

class CardState {
  final String wordId;
  final int box; // 0 = hiç görülmedi, 1..6
  final int dueAt; // epoch ms
  final int seen;
  final int correct;
  final int wrong;
  final int lastSeen; // epoch ms
  /// Son verilen cevap (Grade.index); eski kayıtlarda yok (null).
  final int? lastGrade;

  const CardState({
    required this.wordId,
    this.box = 0,
    this.dueAt = 0,
    this.seen = 0,
    this.correct = 0,
    this.wrong = 0,
    this.lastSeen = 0,
    this.lastGrade,
  });

  bool get isNew => seen == 0;
  bool get isMastered => box >= Srs.masteredBox;
  bool get isLearning => !isNew && !isMastered;
  bool isDue(int nowMs) => !isNew && dueAt <= nowMs;

  /// Son cevap "emin değilim" veya "bilmiyorum" ise zorlanılan kelimedir.
  /// Eski kayıtlarda son cevap yoksa kutudan tahmin edilir.
  bool get isStruggling {
    if (isNew || isMastered) return false;
    final g = lastGrade;
    if (g != null) return g != Grade.know.index;
    return box <= 1 || wrong > correct;
  }

  factory CardState.fromJson(Map<String, dynamic> j) => CardState(
    wordId: j['w'] as String,
    box: (j['b'] ?? 0) as int,
    dueAt: (j['d'] ?? 0) as int,
    seen: (j['s'] ?? 0) as int,
    correct: (j['c'] ?? 0) as int,
    wrong: (j['x'] ?? 0) as int,
    lastSeen: (j['l'] ?? 0) as int,
    lastGrade: j['g'] as int?,
  );

  Map<String, dynamic> toJson() => {
    'w': wordId,
    'b': box,
    'd': dueAt,
    's': seen,
    'c': correct,
    'x': wrong,
    'l': lastSeen,
    if (lastGrade != null) 'g': lastGrade,
  };
}

class Srs {
  static const int maxBox = 6;
  static const int masteredBox = 5;
  static const Duration relearn = Duration(minutes: 10);

  /// Kutu -> bir sonraki tekrar aralığı.
  static Duration interval(int box) => switch (box) {
    <= 1 => const Duration(days: 1),
    2 => const Duration(days: 3),
    3 => const Duration(days: 7),
    4 => const Duration(days: 16),
    5 => const Duration(days: 35),
    _ => const Duration(days: 90),
  };

  static CardState apply(CardState s, Grade g, int nowMs) {
    int box;
    int due;
    switch (g) {
      case Grade.know:
        // İlk görüşte biliniyorsa zaten bildiği bir kelimedir: hızlı ilerlet.
        box = s.isNew ? 3 : (s.box + 1).clamp(1, maxBox);
        due = nowMs + interval(box).inMilliseconds;
      case Grade.unsure:
        box = s.box < 1 ? 1 : s.box;
        final half = interval(box).inMilliseconds ~/ 2;
        due =
            nowMs + (box <= 1 ? const Duration(hours: 4).inMilliseconds : half);
      case Grade.dontKnow:
        box = 1;
        due = nowMs + relearn.inMilliseconds;
    }
    return CardState(
      wordId: s.wordId,
      box: box,
      dueAt: due,
      seen: s.seen + 1,
      correct: s.correct + (g == Grade.know ? 1 : 0),
      wrong: s.wrong + (g == Grade.dontKnow ? 1 : 0),
      lastSeen: nowMs,
      lastGrade: g.index,
    );
  }
}
