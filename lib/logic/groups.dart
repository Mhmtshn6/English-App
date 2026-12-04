import '../models/word.dart';
import 'srs.dart';

/// Çalışma grupları: ne çalışmak istediğini kullanıcı seçer.
enum WordGroup {
  /// Hiç görülmemiş kelimeler (seçili seviyelerden).
  fresh('new', 'Yeni kelimeler', 'Hiç görmediğin kelimeler'),

  /// Son cevabı "emin değilim" veya "bilmiyorum" olanlar.
  struggling(
    'hard',
    'Zorlandıklarım',
    'Emin olmadığın ve bilmediğin kelimeler',
  ),

  /// Şimdiye kadar görülen her kelime: biliyor, emin değil, bilmiyor.
  review('review', 'Tekrar', 'Şimdiye kadar gördüğün tüm kelimeler');

  final String id;
  final String title;
  final String subtitle;
  const WordGroup(this.id, this.title, this.subtitle);

  static WordGroup? byId(String id) {
    for (final g in values) {
      if (g.id == id) return g;
    }
    return null;
  }
}

/// Bir grubun kelimelerini çalışma sırasıyla döndürür.
List<Word> wordsInGroup(
  WordGroup g, {
  required List<Word> words,
  required Map<String, CardState> cards,
  required bool Function(Word) active,
  required int nowMs,
}) {
  switch (g) {
    case WordGroup.fresh:
      bool fresh(Word w) => active(w) && (cards[w.id]?.isNew ?? true);
      // Kullanıcının kendi eklediği kelimeler önce.
      return [
        ...words.where((w) => w.custom && fresh(w)),
        ...words.where((w) => !w.custom && fresh(w)),
      ];
    case WordGroup.struggling:
      final list =
          words.where((w) => cards[w.id]?.isStruggling ?? false).toList()..sort((
            a,
            b,
          ) {
            final ca = cards[a.id]!, cb = cards[b.id]!;
            // En çok karıştırılan önce, eşitse en uzun süredir görülmeyen önce.
            final byWrong = cb.wrong.compareTo(ca.wrong);
            return byWrong != 0 ? byWrong : ca.lastSeen.compareTo(cb.lastSeen);
          });
      return list;
    case WordGroup.review:
      final list = words.where((w) => !(cards[w.id]?.isNew ?? true)).toList()
        ..sort((a, b) {
          final ca = cards[a.id]!, cb = cards[b.id]!;
          // Önce tekrar zamanı gelenler, sonra en uzun süredir görülmeyenler.
          final da = ca.isDue(nowMs), db = cb.isDue(nowMs);
          if (da != db) return da ? -1 : 1;
          if (da) return ca.dueAt.compareTo(cb.dueAt);
          return ca.lastSeen.compareTo(cb.lastSeen);
        });
      return list;
  }
}
