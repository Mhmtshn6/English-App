import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/grammar_world.dart';
import 'package:kelime_kilidi/logic/lesson_help.dart';

void main() {
  test('her ders sayfasinin ek anlatimi var, baslik ve id benzersiz', () {
    final titles = <String>[];
    for (final w in grammarWorlds) {
      for (final i in w.islands) {
        for (final p in i.lesson) {
          titles.add(p.title);
          expect(lessonHelp[p.title], isNotNull, reason: p.title);
        }
      }
    }
    expect(titles.toSet().length, titles.length);
    expect(grammarWorlds.map((w) => w.id).toSet().length, grammarWorlds.length);
  });
}
