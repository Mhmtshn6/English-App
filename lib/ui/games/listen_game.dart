import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../common.dart';
import '../ghost.dart';
import 'game_common.dart';

/// Dinle ve yakala: kelimeyi duy, doğru yazılışı dört şık arasından seç.
class ListenGame extends StatefulWidget {
  const ListenGame({super.key});
  @override
  State<ListenGame> createState() => _ListenGameState();
}

class _ListenGameState extends State<ListenGame> {
  static const rounds = 10;
  List<Word> _words = [];
  List<Word> _opts = [];
  int _i = 0;
  int _score = 0;
  String? _picked;
  String _say = 'Kulak ver!';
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
    _words = GameWords.pick(s, rounds, minLen: 3, maxLen: 9);
    _i = 0;
    _score = 0;
    _round();
  }

  void _round() {
    final s = AppScope.read(context);
    _picked = null;
    _say = 'Kulak ver!';
    _mood = GhostMood.idle;
    _opts = [_w, ...GameWords.distractors(s, _w, 3)]..shuffle();
    setState(() {});
    Future<void>.delayed(const Duration(milliseconds: 300), _speak);
  }

  void _speak() {
    if (!mounted) return;
    final s = AppScope.read(context);
    Speech.say(_w.en, online: s.settings.online);
  }

  Future<void> _answer(Word o) async {
    if (_picked != null) return;
    final s = AppScope.read(context);
    setState(() => _picked = o.id);
    if (o.id == _w.id) {
      _score++;
      s.gameCorrect();
      setState(() {
        _say = praise();
        _mood = GhostMood.happy;
      });
    } else {
      s.gameWrong(_w);
      setState(() {
        _say = 'Olsun, doğrusu ${_w.en}.';
        _mood = GhostMood.sad;
      });
    }
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    if (_i + 1 >= _words.length) {
      final rec = await s.gameFinished('listen', _score);
      if (!mounted) return;
      await showGameEnd(
        context,
        title: '$_score / ${_words.length}',
        line: rec ? null : 'Rekorun: ${s.gameBest('listen')}',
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
      title: 'Dinle ve yakala',
      trailing: '${_i + 1} / ${_words.length}',
      progress: _i / _words.length,
      say: _say,
      mood: _mood,
      child: ListView(
        children: [
          Text(
            'Kelimeyi dinle, doğru yazılışına dokun. Sesi açık tut.',
            textAlign: TextAlign.center,
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
              ),
              onPressed: _speak,
              icon: const Icon(Icons.volume_up_rounded, size: 28),
              label: const Text('Dinle', style: TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(height: 22),
          for (final o in _opts) ...[
            OptionTile(
              text: o.en,
              english: true,
              color: _picked == null
                  ? null
                  : (o.id == _w.id ? c.green : (o.id == _picked ? c.bole : null)),
              onTap: _picked == null ? () => _answer(o) : null,
            ),
            const SizedBox(height: 10),
          ],
          if (_picked != null)
            Text(
              '${_w.en} = ${_w.tr}',
              textAlign: TextAlign.center,
              style: t.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }
}
