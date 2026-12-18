import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/grammar_world.dart';

void main() {
  test('evren: ada ve sorular tutarli', () {
    for (final w in grammarWorlds) {
      expect(w.islands.length, 10);
      final finals = w.islands.where((i) => i.finale).length;
      expect(finals, 1);
      for (final i in w.islands) {
        if (i.finale) continue;
        expect(i.steps.length, greaterThanOrEqualTo(6), reason: i.name);
        for (final s in i.steps) {
          expect(s.kind, i.kind, reason: s.text);
          switch (s.kind) {
            case StepKind.choice:
              expect(s.text.contains('___'), isTrue, reason: s.text);
              expect(s.opts.toSet().length, s.opts.length, reason: s.text);
              expect(s.opts.length >= 2, isTrue, reason: s.text);
            case StepKind.listen:
              expect(s.opts.first, s.text, reason: s.text);
              expect(s.opts.toSet().length, s.opts.length, reason: s.text);
            case StepKind.write:
              expect(s.text.contains('___'), isTrue, reason: s.text);
              expect(s.answers, isNotEmpty, reason: s.text);
            case StepKind.order:
              expect(s.text.split(' ').length >= 3, isTrue, reason: s.text);
          }
        }
      }
      final all = [for (final i in w.islands) ...i.steps];
      for (final k in StepKind.values) {
        expect(all.where((s) => s.kind == k).length, greaterThanOrEqualTo(3),
            reason: 'finale icin $k');
      }
    }
  });
}
