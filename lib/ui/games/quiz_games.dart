import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../common.dart';
import '../ghost.dart';
import '../lives.dart';
import '../quiz_scene.dart';
import 'game_common.dart';

/// Tek bir test sorusu.
class QuizQ {
  final String prompt;
  final String? sub;
  final List<String> options;
  final int answer;
  final bool english;
  final Word? word;
  const QuizQ(
    this.prompt,
    this.options,
    this.answer, {
    this.sub,
    this.english = true,
    this.word,
  });
}

enum QuizMode { rounds, speed, duel }

/// Ortak test oyunu: Zıtını bul, Boşluk doldur, Resimli tahmin, Hız turu,
/// Düello bunun üstüne kurulur.
class QuizGame extends StatefulWidget {
  final String gameKey;
  final String title;
  final String hint;
  final QuizMode mode;
  final List<QuizQ> Function(AppState s) make;

  /// Dilbilgisi testi: yanlış cevap can götürür.
  final bool livesGame;
  const QuizGame({
    super.key,
    required this.gameKey,
    required this.title,
    required this.hint,
    required this.make,
    this.mode = QuizMode.rounds,
    this.livesGame = false,
  });
  @override
  State<QuizGame> createState() => _QuizGameState();
}

class _QuizGameState extends State<QuizGame> {
  List<QuizQ> _qs = [];
  int _i = 0;
  int _score = 0;
  int? _picked;
  int _left = 60;
  Timer? _timer;
  final _duel = [0, 0];
  String _say = '';
  GhostMood _mood = GhostMood.idle;
  bool _init = false;

  bool get _speed => widget.mode == QuizMode.speed;
  bool get _isDuel => widget.mode == QuizMode.duel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      _start();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    final s = AppScope.read(context);
    _qs = widget.make(s);
    _i = 0;
    _score = 0;
    _picked = null;
    _duel[0] = _duel[1] = 0;
    _left = 60;
    _say = widget.hint;
    _mood = GhostMood.idle;
    _timer?.cancel();
    if (_speed) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _left--);
        if (_left <= 0) {
          _timer?.cancel();
          _finish();
        }
      });
    }
    setState(() {});
  }

  QuizQ get _q => _qs[_i];

  Future<void> _answer(int k) async {
    if (_picked != null || _left <= 0) return;
    final s = AppScope.read(context);
    final q = _q;
    setState(() => _picked = k);
    final ok = k == q.answer;
    if (ok) {
      _score++;
      if (_isDuel) _duel[_i % 2]++;
      if (q.word != null) s.gameCorrect();
      HapticFeedback.selectionClick();
      if (q.word != null && !_speed) {
        Speech.say(q.word!.en, online: s.settings.online);
      }
      _say = praise();
      _mood = GhostMood.happy;
    } else {
      if (q.word != null) s.gameWrong(q.word!);
      HapticFeedback.heavyImpact();
      _say = 'Olsun, doğrusu ${q.options[q.answer]}.';
      _mood = GhostMood.sad;
      if (widget.livesGame) await s.loseLife();
      if (!mounted) return;
    }
    setState(() {});
    await Future<void>.delayed(Duration(milliseconds: _speed ? 380 : 1200));
    if (!mounted) return;
    if (widget.livesGame && s.grammarLives == 0) {
      await showOutOfLives(context);
      return;
    }
    if (_i + 1 >= _qs.length) {
      _timer?.cancel();
      await _finish();
      return;
    }
    setState(() {
      _i++;
      _picked = null;
      if (!_speed) {
        _say = widget.hint;
        _mood = GhostMood.idle;
      }
    });
  }

  Future<void> _finish() async {
    if (!mounted) return;
    final s = AppScope.read(context);
    if (_isDuel) {
      final a = _duel[0], b = _duel[1];
      await showGameEnd(
        context,
        title: a == b
            ? 'Berabere!'
            : (a > b ? '1. oyuncu kazandı!' : '2. oyuncu kazandı!'),
        line: '1. oyuncu: $a · 2. oyuncu: $b',
        onAgain: _start,
      );
      return;
    }
    final rec = await s.gameFinished(widget.gameKey, _score);
    if (!mounted) return;
    await showGameEnd(
      context,
      title: _speed ? '$_score kelime' : '$_score / ${_qs.length}',
      line: rec ? null : 'Rekorun: ${s.gameBest(widget.gameKey)}',
      record: rec,
      backLabel: widget.livesGame ? 'Haritaya dön' : 'Oyunlar',
      onAgain: () => widget.livesGame && s.grammarLives == 0
          ? showOutOfLives(context)
          : _start(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_qs.isEmpty) {
      return GameShell(
        title: widget.title,
        child: const Center(child: Text('Bu oyun için yeterli kelime yok.')),
      );
    }
    final t = Theme.of(context);
    final c = Cini.of(context);
    final q = _q;
    final items = <Widget>[
      if (_isDuel)
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: _i % 2 == 0
                  ? t.colorScheme.primaryContainer
                  : t.colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Sıra: ${_i % 2 + 1}. oyuncu   (${_duel[0]} - ${_duel[1]})',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: t.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Text(
              q.prompt,
              textAlign: TextAlign.center,
              style: t.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (q.sub != null) ...[
              const SizedBox(height: 8),
              Text(
                q.sub!,
                textAlign: TextAlign.center,
                style: t.textTheme.bodyMedium?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      for (var k = 0; k < q.options.length; k++) ...[
        OptionTile(
          letter: widget.livesGame ? 'ABCD'[k] : null,
          text: q.options[k],
          english: q.english,
          color: _picked == null
              ? null
              : (k == q.answer ? c.green : (k == _picked ? c.bole : null)),
          onTap: _picked == null ? () => _answer(k) : null,
        ),
        const SizedBox(height: 10),
      ],
    ];
    if (widget.livesGame) {
      return QuizScene(
        title: widget.title,
        counter: '${_i + 1} / ${_qs.length}',
        current: _i,
        total: _qs.length,
        say: _say,
        mood: _mood,
        variant: _qs.length,
        children: items,
      );
    }
    return GameShell(
      title: widget.title,
      trailing: _speed ? '$_left sn · $_score' : '${_i + 1} / ${_qs.length}',
      progress: _speed ? _left / 60 : _i / _qs.length,
      say: _say,
      mood: _mood,
      child: ListView(children: items),
    );
  }
}

// ---------------------------------------------------------------------
// Soru üreticiler
// ---------------------------------------------------------------------

final _rng = math.Random();

List<String> _shuffled(String right, Iterable<String> wrong, int n) {
  final w = wrong.where((e) => e != right).toSet().toList()..shuffle(_rng);
  return [right, ...w.take(n)]..shuffle(_rng);
}

/// Anlam testi: İngilizce kelime, Türkçe şıklar (Hız turu ve Düello).
List<QuizQ> meaningQuiz(AppState s, int n) {
  final ws = GameWords.pick(s, n, minLen: 3, maxLen: 10);
  final pool = GameWords.pool(s);
  return [
    for (final w in ws)
      () {
        final opts = _shuffled(w.tr, pool.map((e) => e.tr), 3);
        return QuizQ(w.en, opts, opts.indexOf(w.tr), english: false, word: w);
      }(),
  ];
}

/// Boşluk doldur: örnek cümlede kelime eksik.
List<QuizQ> fillQuiz(AppState s) {
  final ws = [
    for (final w in GameWords.pool(s, minLen: 3, maxLen: 10))
      if (w.ex.isNotEmpty &&
          RegExp(
            '\\b${RegExp.escape(w.en)}',
            caseSensitive: false,
          ).hasMatch(w.ex))
        w,
  ]..shuffle(_rng);
  final pool = GameWords.pool(s);
  return [
    for (final w in ws.take(10))
      () {
        final blank = w.ex.replaceFirst(
          RegExp('\\b${RegExp.escape(w.en)}\\w*', caseSensitive: false),
          '_____',
        );
        final opts = _shuffled(w.en, pool.map((e) => e.en), 3);
        return QuizQ(
          blank,
          opts,
          opts.indexOf(w.en),
          sub: w.exTr.isEmpty ? null : w.exTr,
          word: w,
        );
      }(),
  ];
}

const _opp = {
  'hot': 'cold',
  'big': 'small',
  'happy': 'sad',
  'fast': 'slow',
  'old': 'young',
  'good': 'bad',
  'up': 'down',
  'open': 'close',
  'day': 'night',
  'full': 'empty',
  'easy': 'difficult',
  'heavy': 'light',
  'rich': 'poor',
  'clean': 'dirty',
  'early': 'late',
  'strong': 'weak',
  'tall': 'short',
  'long': 'short',
  'new': 'old',
  'near': 'far',
  'wet': 'dry',
  'dark': 'light',
  'loud': 'quiet',
  'true': 'false',
  'win': 'lose',
  'buy': 'sell',
  'love': 'hate',
  'start': 'finish',
  'push': 'pull',
  'laugh': 'cry',
  'come': 'go',
  'in': 'out',
  'always': 'never',
  'sweet': 'sour',
  'thick': 'thin',
  'safe': 'dangerous',
  'hard': 'soft',
};

/// Zıtını bul.
List<QuizQ> oppositeQuiz(AppState s) {
  final keys = _opp.keys.toList()..shuffle(_rng);
  final all = {..._opp.keys, ..._opp.values}.toList();
  return [
    for (final k in keys.take(10))
      () {
        final a = _opp[k]!;
        final opts = _shuffled(a, all.where((e) => e != k), 3);
        return QuizQ(k, opts, opts.indexOf(a), sub: 'Zıt anlamlısı hangisi?');
      }(),
  ];
}

const _emoji = {
  '🍎': 'apple',
  '🐶': 'dog',
  '🐱': 'cat',
  '🚗': 'car',
  '🏠': 'house',
  '☀️': 'sun',
  '🌙': 'moon',
  '⭐': 'star',
  '🌳': 'tree',
  '🌸': 'flower',
  '📖': 'book',
  '✏️': 'pencil',
  '⚽': 'ball',
  '🎂': 'cake',
  '🍞': 'bread',
  '🥛': 'milk',
  '🐟': 'fish',
  '🐦': 'bird',
  '🚌': 'bus',
  '✈️': 'plane',
  '🚲': 'bicycle',
  '⏰': 'clock',
  '🔑': 'key',
  '👑': 'crown',
  '🍌': 'banana',
  '🍕': 'pizza',
  '☔': 'umbrella',
  '🎸': 'guitar',
  '📞': 'phone',
  '👓': 'glasses',
  '🌧️': 'rain',
  '❄️': 'snow',
  '🔥': 'fire',
  '🐴': 'horse',
  '🐘': 'elephant',
  '🦁': 'lion',
  '🐝': 'bee',
  '🍇': 'grape',
  '🥕': 'carrot',
  '🚪': 'door',
};

/// Resimli tahmin.
List<QuizQ> emojiQuiz(AppState s) {
  final keys = _emoji.keys.toList()..shuffle(_rng);
  final all = _emoji.values.toList();
  return [
    for (final k in keys.take(10))
      () {
        final a = _emoji[k]!;
        final opts = _shuffled(a, all, 3);
        return QuizQ(k, opts, opts.indexOf(a), sub: 'İngilizcesi hangisi?');
      }(),
  ];
}
