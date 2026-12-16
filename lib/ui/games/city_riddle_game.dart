import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../logic/journey.dart';
import '../../services/speech.dart';
import '../common.dart';
import '../ghost.dart';
import 'game_common.dart';

class _Q {
  final String clue;
  final String answer;
  final List<String> options;
  _Q(this.clue, this.answer, this.options);
}

/// Şehir bilmecesi: İngilizce ipucundan hangi şehir olduğunu bil. Önce
/// Türkiye yolculuğunda geçtiğin şehirler sorulur (yetmezse tüm iller).
class CityRiddleGame extends StatefulWidget {
  const CityRiddleGame({super.key});
  @override
  State<CityRiddleGame> createState() => _CityRiddleGameState();
}

class _CityRiddleGameState extends State<CityRiddleGame> {
  static const rounds = 8;
  List<_Q> _qs = [];
  int _i = 0;
  int _score = 0;
  String? _picked;
  String _say = 'Hangi şehir?';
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

  Future<void> _start() async {
    final s = AppScope.read(context);
    final data = await JourneyData.load();
    if (!mounted) return;
    final rng = math.Random();
    var plates = [for (var p = 1; p <= s.journeyPassed; p++) p];
    if (plates.length < rounds) plates = [for (var p = 1; p <= journeyTotal; p++) p];
    plates.shuffle(rng);
    final names = [for (var p = 1; p <= journeyTotal; p++) cityName(p)];
    final qs = <_Q>[];
    for (final p in plates) {
      final en = data.en[p];
      if (en == null) continue;
      final name = cityName(p);
      final others = [...names]..remove(name);
      others.shuffle(rng);
      qs.add(
        _Q(
          GameWords.maskCity(en, name),
          name,
          ([name, ...others.take(3)])..shuffle(rng),
        ),
      );
      if (qs.length == rounds) break;
    }
    setState(() {
      _qs = qs;
      _i = 0;
      _score = 0;
      _picked = null;
    });
  }

  Future<void> _answer(String o) async {
    if (_picked != null) return;
    final s = AppScope.read(context);
    final q = _qs[_i];
    setState(() => _picked = o);
    if (o == q.answer) {
      _score++;
      s.gameCorrect();
      setState(() {
        _say = praise();
        _mood = GhostMood.happy;
      });
    } else {
      s.quickAnswer(false);
      setState(() {
        _say = 'Olsun, doğrusu ${q.answer}.';
        _mood = GhostMood.sad;
      });
    }
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    if (_i + 1 >= _qs.length) {
      final rec = await s.gameFinished('city', _score);
      if (!mounted) return;
      await showGameEnd(
        context,
        title: '$_score / ${_qs.length}',
        line: rec ? null : 'Rekorun: ${s.gameBest('city')}',
        record: rec,
        onAgain: _start,
      );
      return;
    }
    setState(() {
      _i++;
      _picked = null;
      _say = 'Hangi şehir?';
      _mood = GhostMood.idle;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    if (_qs.isEmpty) {
      return const GameShell(
        title: 'Şehir bilmecesi',
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final q = _qs[_i];
    final s = AppScope.read(context);
    return GameShell(
      title: 'Şehir bilmecesi',
      trailing: '${_i + 1} / ${_qs.length}',
      progress: _i / _qs.length,
      say: _say,
      mood: _mood,
      child: ListView(
        children: [
          Text(
            'İngilizce ipucunu oku, hangi şehir olduğunu bil.',
            textAlign: TextAlign.center,
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          TileFrame(
            onTap: () => Speech.sayTts(q.clue),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                q.clue,
                textAlign: TextAlign.center,
                style: t.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () => Speech.sayTts(q.clue),
              icon: const Icon(Icons.volume_up_rounded, size: 18),
              label: const Text('Dinle'),
            ),
          ),
          const SizedBox(height: 4),
          for (final o in q.options) ...[
            OptionTile(
              text: o,
              color: _picked == null
                  ? null
                  : (o == q.answer ? c.green : (o == _picked ? c.bole : null)),
              onTap: _picked == null ? () => _answer(o) : null,
            ),
            const SizedBox(height: 10),
          ],
          if (_picked != null && _picked != q.answer)
            Text(
              'Doğrusu: ${q.answer}',
              textAlign: TextAlign.center,
              style: t.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          Opacity(opacity: 0, child: Text('${s.journeyPassed}')),
        ],
      ),
    );
  }
}
