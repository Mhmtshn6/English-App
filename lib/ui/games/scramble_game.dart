import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../common.dart';
import '../ghost.dart';
import 'game_common.dart';

class _Letter {
  final String c;
  bool used = false;
  _Letter(this.c);
}

/// Harfleri diz: karışık harflere dokunarak anlamı verilen kelimeyi kur.
class ScrambleGame extends StatefulWidget {
  const ScrambleGame({super.key});
  @override
  State<ScrambleGame> createState() => _ScrambleGameState();
}

class _ScrambleGameState extends State<ScrambleGame> {
  static const rounds = 8;
  List<Word> _words = [];
  int _i = 0;
  int _score = 0;
  late List<_Letter> _letters;
  late List<_Letter?> _slots;
  bool _ok = false;
  bool _shake = false;
  String _say = 'Kelimeyi kur!';
  GhostMood _mood = GhostMood.idle;
  bool _init = false;

  Word get _w => _words[_i];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      _start();
    }
  }

  void _start() {
    final s = AppScope.read(context);
    _words = GameWords.pick(s, rounds, minLen: 4, maxLen: 7);
    _i = 0;
    _score = 0;
    _round();
  }

  void _round() {
    var chars = _w.en.split('');
    var tries = 0;
    do {
      chars.shuffle();
      tries++;
    } while (chars.join() == _w.en && tries < 10);
    _letters = [for (final c in chars) _Letter(c)];
    _slots = List.filled(_w.en.length, null);
    _ok = false;
    _say = 'Kelimeyi kur!';
    _mood = GhostMood.idle;
    setState(() {});
  }

  void _put(_Letter l) {
    if (l.used || _ok) return;
    final k = _slots.indexOf(null);
    if (k < 0) return;
    setState(() {
      l.used = true;
      _slots[k] = l;
    });
    if (!_slots.contains(null)) _check();
  }

  void _take(int k) {
    final l = _slots[k];
    if (l == null || _ok) return;
    setState(() {
      l.used = false;
      _slots[k] = null;
    });
  }

  void _clear() {
    for (final l in _letters) {
      l.used = false;
    }
    setState(() => _slots = List.filled(_w.en.length, null));
  }

  Future<void> _check() async {
    final s = AppScope.read(context);
    final guess = _slots.map((e) => e!.c).join();
    if (guess == _w.en) {
      s.gameCorrect();
      Speech.say(_w.en, online: s.settings.online);
      setState(() {
        _ok = true;
        _score++;
        _say = '${praise()} ${_w.en} = ${_w.tr}';
        _mood = GhostMood.happy;
      });
      await Future<void>.delayed(const Duration(milliseconds: 900));
      _next();
    } else {
      setState(() {
        _shake = true;
        _say = 'Olmadı, tekrar dene.';
        _mood = GhostMood.sad;
      });
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (!mounted) return;
      _shake = false;
      _clear();
    }
  }

  Future<void> _skip() async {
    final s = AppScope.read(context);
    s.gameWrong(_w);
    setState(() {
      _ok = true;
      _slots = [for (final c in _w.en.split('')) _Letter(c)];
      _say = 'Doğrusu: ${_w.en}';
      _mood = GhostMood.sad;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    _next();
  }

  void _hint() {
    _clear();
    final l = _letters.firstWhere((x) => x.c == _w.en[0] && !x.used);
    _put(l);
  }

  Future<void> _next() async {
    if (!mounted) return;
    if (_i + 1 >= _words.length) {
      final s = AppScope.read(context);
      final rec = await s.gameFinished('scramble', _score);
      if (!mounted) return;
      await showGameEnd(
        context,
        title: '$_score / ${_words.length} kelime',
        line: rec ? null : 'Rekorun: ${s.gameBest('scramble')}',
        record: rec,
        onAgain: _start,
      );
      return;
    }
    _i++;
    _round();
  }

  @override
  Widget build(BuildContext context) {
    if (_words.isEmpty) return const SizedBox.shrink();
    final t = Theme.of(context);
    final c = Cini.of(context);
    return GameShell(
      title: 'Harfleri diz',
      trailing: '${_i + 1} / ${_words.length}',
      progress: _i / _words.length,
      say: _say,
      mood: _mood,
      child: ListView(
        children: [
          Text(
            'Anlamı verilen kelimeyi harflere dokunarak kur.',
            textAlign: TextAlign.center,
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _w.tr,
            textAlign: TextAlign.center,
            style: t.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          AnimatedSlide(
            duration: const Duration(milliseconds: 140),
            offset: _shake ? const Offset(0.03, 0) : Offset.zero,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var k = 0; k < _slots.length; k++)
                  GestureDetector(
                    onTap: () => _take(k),
                    child: Container(
                      width: 46,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _ok ? c.green.withValues(alpha: .3) : null,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _ok ? c.green : t.colorScheme.outline,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        (_slots[k]?.c ?? '').toUpperCase(),
                        style: t.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final l in _letters)
                Opacity(
                  opacity: l.used ? 0.2 : 1,
                  child: SizedBox(
                    width: 46,
                    height: 54,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: l.used ? null : () => _put(l),
                      child: Text(
                        l.c.toUpperCase(),
                        style: t.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: t.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(onPressed: _clear, child: const Text('Temizle')),
              const SizedBox(width: 10),
              OutlinedButton(onPressed: _hint, child: const Text('İlk harf')),
              const SizedBox(width: 10),
              TextButton(onPressed: _ok ? null : _skip, child: const Text('Geç')),
            ],
          ),
        ],
      ),
    );
  }
}
