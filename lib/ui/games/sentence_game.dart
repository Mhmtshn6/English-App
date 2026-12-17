import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../common.dart';
import '../ghost.dart';
import 'game_common.dart';

/// Cümle kur: karışık kelimelerden İngilizce cümleyi sırala.
class SentenceGame extends StatefulWidget {
  const SentenceGame({super.key});
  @override
  State<SentenceGame> createState() => _SentenceGameState();
}

class _SentenceGameState extends State<SentenceGame> {
  static const rounds = 6;
  List<Word> _ws = [];
  int _i = 0;
  int _score = 0;
  List<String> _target = [];
  List<(int, String)> _bank = [];
  final List<(int, String)> _put = [];
  bool _checked = false;
  bool _right = false;
  bool _failedOnce = false;
  String _say = 'Kelimelere dokunarak cümleyi kur.';
  GhostMood _mood = GhostMood.idle;
  bool _init = false;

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
    final all = [
      for (final w in GameWords.pool(s, minLen: 2, maxLen: 12))
        if (w.ex.isNotEmpty &&
            w.ex.split(' ').length >= 4 &&
            w.ex.split(' ').length <= 8)
          w,
    ]..shuffle(math.Random());
    _ws = all.take(rounds).toList();
    _i = 0;
    _score = 0;
    _round();
  }

  void _round() {
    if (_ws.isEmpty) {
      setState(() {});
      return;
    }
    _target = _ws[_i].ex.split(' ');
    _bank = [for (var k = 0; k < _target.length; k++) (k, _target[k])]
      ..shuffle(math.Random());
    _put.clear();
    _checked = false;
    _right = false;
    _failedOnce = false;
    _say = 'Kelimelere dokunarak cümleyi kur.';
    _mood = GhostMood.idle;
    setState(() {});
  }

  Future<void> _check() async {
    final s = AppScope.read(context);
    final w = _ws[_i];
    final ok = [for (final p in _put) p.$2].join(' ') == _target.join(' ');
    setState(() {
      _checked = true;
      _right = ok;
    });
    if (ok) {
      if (!_failedOnce) _score++;
      s.gameCorrect();
      HapticFeedback.selectionClick();
      Speech.say(w.ex, online: s.settings.online);
      setState(() {
        _say = praise();
        _mood = GhostMood.happy;
      });
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      if (!mounted) return;
      if (_i + 1 >= _ws.length) {
        final rec = await s.gameFinished('sentence', _score);
        if (!mounted) return;
        await showGameEnd(
          context,
          title: '$_score / ${_ws.length}',
          line: rec ? null : 'Rekorun: ${s.gameBest('sentence')}',
          record: rec,
          onAgain: _start,
        );
        return;
      }
      _i++;
      _round();
    } else {
      _failedOnce = true;
      s.gameWrong(w);
      HapticFeedback.heavyImpact();
      setState(() {
        _say = 'Sıra yanlış, tekrar dene.';
        _mood = GhostMood.sad;
      });
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() => _checked = false);
    }
  }

  Widget _chip(String text, VoidCallback? f, ThemeData t, {bool placed = false}) {
    return Material(
      color: placed
          ? t.colorScheme.primaryContainer
          : t.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: f,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            text,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    if (_ws.isEmpty) {
      return const GameShell(
        title: 'Cümle kur',
        child: Center(child: Text('Bu oyun için yeterli örnek cümle yok.')),
      );
    }
    final w = _ws[_i];
    final full = _put.length == _target.length;
    return GameShell(
      title: 'Cümle kur',
      trailing: '${_i + 1} / ${_ws.length}',
      progress: _i / _ws.length,
      say: _say,
      mood: _mood,
      child: ListView(
        children: [
          if (w.exTr.isNotEmpty)
            Text(
              w.exTr,
              textAlign: TextAlign.center,
              style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          const SizedBox(height: 14),
          Container(
            constraints: const BoxConstraints(minHeight: 96),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _checked
                  ? (_right ? c.green.withValues(alpha: .25) : c.bole.withValues(alpha: .25))
                  : t.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.colorScheme.outlineVariant, width: 2),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in _put)
                  _chip(
                    p.$2,
                    _checked && _right
                        ? null
                        : () => setState(() {
                            _put.remove(p);
                            _bank.add(p);
                          }),
                    t,
                    placed: true,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final p in _bank)
                _chip(
                  p.$2,
                  _checked
                      ? null
                      : () => setState(() {
                          _bank.remove(p);
                          _put.add(p);
                        }),
                  t,
                ),
            ],
          ),
          const SizedBox(height: 22),
          Center(
            child: FilledButton(
              onPressed: full && !_checked ? _check : null,
              child: const Text('Kontrol et'),
            ),
          ),
        ],
      ),
    );
  }
}
