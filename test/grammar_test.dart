import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/grammar_data.dart';

void main() {
  test('dilbilgisi sorulari tutarli', () {
    final ids = <String>{};
    for (final g in grammarTopics) {
      expect(ids.add(g.id), isTrue, reason: g.id);
      expect(g.qs.length, greaterThanOrEqualTo(8), reason: g.id);
      for (final q in g.qs) {
        expect(q.q.contains('___'), isTrue, reason: q.q);
        expect(q.opts.length >= 2, isTrue, reason: q.q);
        expect(q.opts.toSet().length, q.opts.length, reason: q.q);
      }
    }
  });
}
