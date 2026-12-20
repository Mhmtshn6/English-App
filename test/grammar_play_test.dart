import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/app_state.dart';
import 'package:kelime_kilidi/logic/grammar_world.dart';
import 'package:kelime_kilidi/ui/games/game_common.dart';
import 'package:kelime_kilidi/ui/island_game.dart';
import 'package:kelime_kilidi/ui/island_screen.dart';
import 'package:kelime_kilidi/ui/lesson_screen.dart';
import 'package:kelime_kilidi/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Her adayı baştan sona oynar: her soru çözülebiliyor, ekranlar taşmıyor.
Future<void> wait(WidgetTester t, [int ms = 600]) async {
  await t.pump();
  await t.pump(Duration(milliseconds: ms));
}

Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await wait(t);
}

void main() {
  for (final w in grammarWorlds) {
    testWidgets('play ${w.id}', (t) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await t.runAsync(() => state.load(assetJson: '[]'));
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final layout = <String>{};
      var where = '';
      final old = FlutterError.onError;
      FlutterError.onError = (d) =>
          layout.add('$where: ${d.exceptionAsString().split('\n').first}');

      Future<void> show(Widget home) async {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          AppScope(
            state: state,
            child: MaterialApp(
              theme: themeFor(state.palette, Brightness.light),
              home: home,
            ),
          ),
        );
        await wait(t);
      }

      final all = [for (final i in w.islands) ...i.steps];
      final problems = <String>[];
      for (var n = 0; n < w.islands.length; n++) {
        final isl = w.islands[n];
        where = '${isl.name} island';
        await show(IslandScreen(w, n));
        if (isl.lesson.isNotEmpty) {
          where = '${isl.name} lesson';
          await show(LessonScreen(w, n));
          for (var p = 1; p < isl.lesson.length; p++) {
            await tap(t, find.text('İleri'));
          }
          await tap(t, find.text('Bitirdim'));
          await tap(t, find.text('Anlamadım'));
          for (final p in isl.lesson) {
            await tap(t, find.widgetWithText(OutlinedButton, p.title));
          }
        }
        where = '${isl.name} game';
        await show(IslandGame(w, n));
        var guard = 0;
        while (find.byType(AlertDialog).evaluate().isEmpty && guard++ < 25) {
          bool shown(String s) => find.text(s).evaluate().isNotEmpty;
          bool tiles(IslandStep s) => s.opts.every(
            (o) => find.widgetWithText(OptionTile, o).evaluate().isNotEmpty,
          );
          final writing = find.byType(TextField).evaluate().isNotEmpty;
          final ordering = !writing && shown('Kontrol et');
          final listening = shown('Ne duydun?');
          final found = all.where(
            (s) => switch (s.kind) {
              StepKind.write => writing && shown(s.text),
              StepKind.order => ordering && shown(s.tr!),
              StepKind.listen => listening && tiles(s),
              StepKind.choice =>
                !writing && !listening && shown(s.text) && tiles(s),
            },
          );
          if (found.isEmpty) {
            problems.add('$where: soru tanınmadı');
            break;
          }
          final s = found.first;
          switch (s.kind) {
            case StepKind.write:
              await t.enterText(find.byType(TextField), s.answers.first);
              await tap(t, find.text('Kontrol et'));
            case StepKind.order:
              for (final word in s.text.split(' ')) {
                await tap(t, find.text(word).last);
              }
              await tap(t, find.text('Kontrol et'));
            default:
              await tap(t, find.widgetWithText(OptionTile, s.opts.first));
          }
          await wait(t, 2600);
        }
        final total = isl.finale ? 10 : isl.steps.length;
        if (find.text('$total / $total').evaluate().isEmpty) {
          problems.add('$where: tam puan alınamadı');
        }
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
      FlutterError.onError = old;
      expect(problems, isEmpty);
      expect(layout, isEmpty);
    });
  }
}
