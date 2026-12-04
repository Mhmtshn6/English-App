/// Sesli pratik: söylenen kelime hedefle eşleşiyor mu?
library;

String _norm(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r"[^a-z' ]"), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .replaceFirst(RegExp(r'^(to|a|an|the) '), '');

int _levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [
        prev[j] + 1,
        cur[j - 1] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// Duyulan alternatiflerden biri hedef kelimeye yeterince yakın mı?
///
/// Tam eşleşme, cümle içinde geçmesi ("it is opportunity") veya uzun
/// kelimelerde küçük bir tanıma hatası (ör. "oportunity") kabul edilir.
bool spokenMatches(String target, Iterable<String> heard) {
  final t = _norm(target);
  if (t.isEmpty) return false;
  for (final raw in heard) {
    final h = _norm(raw);
    if (h.isEmpty) continue;
    if (h == t || ' $h '.contains(' $t ')) return true;
    if (t.length >= 4) {
      final words = h.split(' ');
      // Tek kelimelik hedef: duyulan kelimelerden birine benzerlik.
      final candidates = t.contains(' ') ? [h] : words;
      for (final c in candidates) {
        final d = _levenshtein(c, t);
        if (d <= (t.length >= 8 ? 2 : 1)) return true;
      }
    }
  }
  return false;
}
