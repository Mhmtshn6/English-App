import 'package:flutter/material.dart';

import '../services/usage.dart';
import 'city_quiz_screen.dart';
import 'draw_screen.dart';
import 'games/balloon_game.dart';
import 'games/city_riddle_game.dart';
import 'games/daily_word_game.dart';
import 'games/fly_game.dart';
import 'games/hunt_game.dart';
import 'games/listen_game.dart';
import 'games/match_game.dart';
import 'games/memory_game.dart';
import 'games/puzzle_game.dart';
import 'games/quiz_games.dart';
import 'games/rain_game.dart';
import 'games/room_screen.dart';
import 'games/run_game.dart';
import 'games/scramble_game.dart';
import 'games/sentence_game.dart';
import 'games/tower_game.dart';
import 'grammar_screen.dart';
import 'house_view.dart';
import 'island_game.dart';
import 'island_screen.dart';
import 'journey_screen.dart';
import 'lesson_screen.dart';
import 'notes_screen.dart';
import 'packs_screen.dart';
import 'placement_screen.dart';
import 'quick_screen.dart';
import 'route_screen.dart';
import 'speak_screen.dart';
import 'study_screen.dart';
import 'task_screen.dart';
import 'words_screen.dart';
import 'world_screen.dart';

/// Ekranın rapordaki adı. Tip kontrolüyle bulunur: web derlemesi sınıf
/// adlarını kısalttığı için `runtimeType` kullanılamaz.
String screenName(Widget w) => switch (w) {
  IslandGame() => 'island:${w.world.id}_${w.index + 1}',
  IslandScreen() => 'islandinfo:${w.world.id}_${w.index + 1}',
  LessonScreen() => 'lesson:${w.world.id}_${w.index + 1}',
  WorldScreen() => 'world',
  GrammarScreen() => 'grammar',
  StudyScreen() => 'study',
  TaskScreen() => 'task',
  QuickRoundScreen() => 'quick',
  SpeakScreen() => 'speak',
  WordsScreen() => 'words',
  PacksScreen() => 'packs',
  PlacementScreen() => 'placement',
  HouseScreen() => 'house',
  JourneyScreen() => 'journey',
  RouteScreen() => 'route',
  CityQuizScreen() => 'cityquiz',
  NoteEditor() => 'noteeditor',
  DrawScreen() => 'draw',
  RoomScreen() => 'room',
  PuzzleGame() => w.room != null ? 'game:room' : 'game:puzzle',
  DailyWordGame() => 'game:daily',
  BalloonGame() => 'game:balloon',
  CityRiddleGame() => 'game:city',
  FlyGame() => 'game:fly',
  HuntGame() => 'game:hunt',
  ListenGame() => 'game:listen',
  MatchGame() => 'game:match',
  MemoryGame() => 'game:memory',
  QuizGame() => 'game:${w.gameKey}',
  RainGame() => 'game:rain',
  RunGame() => 'game:run',
  ScrambleGame() => 'game:scramble',
  SentenceGame() => 'game:sentence',
  TowerGame() => 'game:tower',
  _ => 'other',
};

/// Sayfa geçişlerini izler. İlk rota (ana kabuk) adını [root]'tan alır.
class UsageObserver extends NavigatorObserver {
  static String _root = 'root';
  static UsageObserver? _current;
  final List<(Route<dynamic>, String)> _stack = [];

  /// Alt sekme ya da karşılama ekranı değişti.
  static set root(String name) {
    _root = name;
    _current?._report();
  }

  String? _name(Route<dynamic> r) {
    // Pencere ve alt sayfalar ekran sayılmaz.
    if (r is! PageRoute) return null;
    if (_stack.isEmpty) return '';
    if (r is! MaterialPageRoute || navigator == null) return 'other';
    try {
      return screenName(r.builder(navigator!.context));
    } catch (_) {
      return 'other';
    }
  }

  void _report() {
    if (!Usage.active || _stack.isEmpty) return;
    final name = _stack.last.$2;
    Usage.screen(name.isEmpty ? _root : name);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _current = this;
    final n = _name(route);
    if (n == null) return;
    _stack.add((route, n));
    _report();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _drop(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _drop(route);

  void _drop(Route<dynamic> route) {
    final before = _stack.length;
    _stack.removeWhere((e) => e.$1 == route);
    if (_stack.length != before) _report();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = _stack.indexWhere((e) => e.$1 == oldRoute);
    if (i < 0 || newRoute == null) return;
    final n = i == 0 ? '' : _name(newRoute);
    if (n == null) return;
    _stack[i] = (newRoute, n);
    _report();
  }
}
