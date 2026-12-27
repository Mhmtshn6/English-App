import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/app_state.dart';
import 'package:kelime_kilidi/logic/word_puzzle.dart';
import 'package:kelime_kilidi/ui/games/puzzle_game.dart';
import 'package:kelime_kilidi/ui/games_screen.dart';
import 'package:kelime_kilidi/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _en = [
  'apple', 'bread', 'chair', 'dream', 'earth', 'flame', //
  'grape', 'house', 'juice', 'knife', 'lemon', 'mouse', //
  'tree', 'book', 'fish', 'garden', 'orange', 'window',
];

Future<AppState> _state(WidgetTester t) async {
  SharedPreferences.setMockInitialValues({});
  final s = AppState();
  final json = jsonEncode([
    for (var i = 0; i < _en.length; i++)
      {'id': 'w$i', 'en': _en[i], 'tr': 'anlam$i', 'lvl': 'A1'},
  ]);
  await t.runAsync(() => s.load(assetJson: json));
  t.view.physicalSize = const Size(375, 700);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  return s;
}

Future<void> _show(WidgetTester t, AppState s, Widget home) async {
  await t.pumpWidget(
    AppScope(
      state: s,
      child: MaterialApp(
        theme: themeFor(s.palette, Brightness.light),
        home: home,
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 600));
}

void main() {
  test('bulmaca: tahmin, süre, kapma ve puan', () {
    expect(evalGuess('allay', 'apple'), [
      LetterState.correct,
      LetterState.present,
      LetterState.absent,
      LetterState.absent,
      LetterState.absent,
    ]);
    final r = PuzzleRound('apple', duel: true);
    expect(r.reject('bread'), isNotNull);
    expect(r.reject('apl'), isNotNull);
    r.guess('amber');
    expect(r.turn, 0);
    r.timeOut();
    expect(r.turn, 1);
    expect(r.open.length, 2);
    r.guess('apple');
    expect((r.winner, r.points), (1, 300));

    final k = PuzzleRound('apple', duel: true, index: 5);
    for (var i = 0; i < puzzleRows; i++) {
      k.guess('amber');
    }
    expect((k.stealing, k.over, k.turn), (true, false, 0));
    k.guess('apple');
    expect((k.winner, k.points), (0, 200));

    final solo = PuzzleRound('tree');
    for (var i = 0; i < puzzleRows; i++) {
      solo.timeOut();
    }
    expect((solo.over, solo.winner), (true, null));
  });

  testWidgets('bulmaca iki kişi: süre işler, sıra geçer, taşma yok', (t) async {
    final s = await _state(t);
    await _show(t, s, const PuzzleGame());
    await t.tap(find.text('İki kişi (bu telefonda)'));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('1 / 6'), findsOneWidget);
    for (var i = 0; i < PuzzleGame.seconds; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await t.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Süre doldu!'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Oyunlar ekranında oda düğmeleri', (t) async {
    final s = await _state(t);
    await _show(t, s, const GamesScreen());
    await t.tap(find.text('Odaya katıl'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(TextField), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
