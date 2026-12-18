import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/grammar_data.dart';
import 'package:kelime_kilidi/logic/grammar_map.dart';

void main() {
  test('harita: her konu tam bir bolumde, seviyeler sirali', () {
    final used = <String>[];
    for (final u in grammarUnits) {
      used.addAll(u.topicIds);
      expect(u.topics.length, u.topicIds.length);
    }
    expect(used.toSet().length, used.length, reason: 'konu iki kez');
    expect(used.toSet(), grammarTopics.map((t) => t.id).toSet());
    for (var i = 0; i < grammarLevels.length; i++) {
      expect(grammarLevels[i].n, i + 1);
    }
    final keys = grammarLevels.map((l) => l.key).toSet();
    expect(keys.length, grammarLevels.length, reason: 'anahtar cakismasi');
    for (final u in grammarUnits) {
      final pool = u.topics.fold<int>(0, (a, t) => a + t.qs.length);
      expect(pool, greaterThanOrEqualTo(12), reason: 'bolum ${u.no}');
    }
  });
}
