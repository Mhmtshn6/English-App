import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kelime_kilidi/app_state.dart';
import 'package:kelime_kilidi/logic/room_match.dart';
import 'package:kelime_kilidi/logic/word_puzzle.dart';
import 'package:kelime_kilidi/services/room_client.dart';
import 'package:kelime_kilidi/ui/games/puzzle_game.dart';
import 'package:kelime_kilidi/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _words = ['tree', 'book', 'apple', 'bread', 'garden', 'window'];

void main() {
  test('iki telefon aynı hamlelerle aynı tahtaya varır', () {
    final a = RoomMatch(_words, 42), b = RoomMatch(_words, 42);
    const moves = [
      (0, 'g:that'), // yanlış tahmin
      (1, 'g:tree'), // sırası değil, yok sayılır
      (0, 't'), // süre doldu, sıra karşıya
      (1, 'g:tree'),
      (0, 'n'),
      (1, 'n'), // ikinci "sonraki" yok sayılır
      (1, 'g:book'),
    ];
    for (final (p, m) in moves) {
      a.apply(p, m);
      b.apply(p, m);
    }
    expect(a.score, [0, 800]);
    expect(b.score, a.score);
    expect(a.round.index, 1);
    expect(a.round.open, b.round.open);
  });

  testWidgets('sözlükte olmayan kelime reddedilir', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() => AppState().load(assetJson: '[]'));
    final r = PuzzleRound('apple');
    expect(r.reject('asdfg'), 'Sözlükte böyle bir kelime yok');
    expect(r.reject('about'), isNull);
    r.guess('asdfg');
    expect(r.rows, isEmpty);
  });

  testWidgets('oda ekranı: rakibin hamlesi ve yazdığı görünür', (t) async {
    SharedPreferences.setMockInitialValues({});
    final s = AppState();
    await t.runAsync(() => s.load(assetJson: '[]'));
    t.view.physicalSize = const Size(375, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);

    var moves = <Map<String, Object>>[];
    var closed = false;
    Map<String, Object> state() => {
      'joined': true,
      'closed': closed,
      'seed': 5,
      'words': _words,
      'moves': moves,
      'typing': 'tr',
    };
    final client = MockClient(
      (r) async => http.Response(jsonEncode(state()), 200),
    );
    final room = RoomClient('1234', 'x', 1, client: client, base: 'http://t');
    await t.pumpWidget(
      AppScope(
        state: s,
        child: MaterialApp(
          theme: themeFor(s.palette, Brightness.light),
          home: PuzzleGame(room: room, roomState: RoomState.fromJson(state())),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Arkadaşın başlıyor.'), findsOneWidget);
    moves = [
      {'p': 0, 'm': 'g:tree'},
    ];
    await t.pump(const Duration(milliseconds: 1300));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Arkadaşın bildi! +500'), findsOneWidget);
    closed = true;
    await t.pump(const Duration(milliseconds: 1300));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Arkadaşın odadan çıktı'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
