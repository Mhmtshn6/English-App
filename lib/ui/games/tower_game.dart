import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../common.dart';
import '../ghost.dart';
import 'game_common.dart';

/// Kule yap: bildikçe çini bloklar üst üste biner, 10 blokluk kuleyi bitir.
/// Yanlışta üstteki blok devrilir.
class TowerGame extends StatefulWidget {
  const TowerGame({super.key});
  @override
  State<TowerGame> createState() => _TowerGameState();
}

class _TowerGameState extends State<TowerGame>
    with SingleTickerProviderStateMixin {
  static const goal = 10;
  static const _cols = [
    Color(0xFF3B6CF0),
    Color(0xFF0E9AA7),
    Color(0xFFC0392B),
    Color(0xFF3B6D11),
    Color(0xFF7F77DD),
    Color(0xFFE59A1A),
  ];
  late final Ticker _ticker;
  double _t = 0;
  Duration _last = Duration.zero;
  List<Word> _pool = [];
  late WordBag _bag;
  Word? _cur;
  List<Word> _opts = [];
  int _h = 0;
  int _mistakes = 0;
  String? _picked;
  bool _locked = false;
  final Set<String> _gone = {};
  int? _falling; // devrilen bloğun rengi indeksi
  double _fallT = 0;
  final _sw = Stopwatch();
  Timer? _clock;
  String _say = 'Bildikçe kule yükselir!';
  GhostMood _mood = GhostMood.idle;
  bool _init = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) {
      final dt = frameDt(d, _last);
      _last = d;
      _t += dt;
      if (_falling != null) {
        _fallT += dt * 1.8;
        if (_fallT >= 1) _falling = null;
      }
      setState(() {});
    })..start();
  }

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
    _ticker.dispose();
    _clock?.cancel();
    super.dispose();
  }

  void _start() {
    final s = AppScope.read(context);
    _pool = GameWords.pick(s, 22, minLen: 3, maxLen: 9);
    _bag = WordBag(_pool);
    _h = 0;
    _mistakes = 0;
    _falling = null;
    _sw
      ..reset()
      ..stop();
    _clock?.cancel();
    _say = 'Bildikçe kule yükselir!';
    _mood = GhostMood.idle;
    _next();
  }

  void _next() {
    final s = AppScope.read(context);
    _cur = _bag.target();
    _opts = [_cur!, ...GameWords.distractors(s, _cur!, 3)]..shuffle();
    _picked = null;
    _locked = false;
    _gone.clear();
    setState(() {});
  }

  Future<void> _answer(Word o) async {
    if (_locked) return;
    final s = AppScope.read(context);
    if (!_sw.isRunning) {
      _sw.start();
      _clock = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
    _locked = true;
    setState(() => _picked = o.id);
    if (o.id == _cur!.id) {
      s.gameCorrect();
      HapticFeedback.selectionClick();
      Speech.say(o.en, online: s.settings.online);
      setState(() {
        _h++;
        _say = praise();
        _mood = GhostMood.happy;
      });
      if (_h >= goal) {
        _clock?.cancel();
        _sw.stop();
        final secs = _sw.elapsed.inSeconds;
        final rec = await s.gameFinished('tower', secs, higherBetter: false);
        if (!mounted) return;
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;
        await showGameEnd(
          context,
          title: 'Kule tamam! $secs sn',
          line: rec
              ? 'Hata: $_mistakes'
              : 'Hata: $_mistakes · Rekorun: ${s.gameBest('tower')} sn',
          record: rec,
          onAgain: _start,
        );
        return;
      }
    } else {
      s.gameWrong(_cur!);
      HapticFeedback.heavyImpact();
      _mistakes++;
      setState(() {
        if (_h > 0) {
          _falling = (_h - 1) % _cols.length;
          _fallT = 0;
          _h--;
        }
        _say = 'Olsun, doğrusu ${_cur!.en}.';
        _mood = GhostMood.sad;
      });
    }
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (mounted) _next();
  }

  Widget _block(int i, {double w = 150}) {
    final c = _cols[i % _cols.length];
    return Container(
      width: w - (i % 2) * 6,
      height: 26,
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Colors.white.withValues(alpha: .35), width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var k = 0; k < 4; k++)
            Icon(Icons.star_rounded, size: 14, color: Colors.white.withValues(alpha: .7)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final cur = _cur;
    final sway = math.sin(_t * 1.4) * 0.012 * (_h / goal);
    return GameShell(
      title: 'Kule yap',
      trailing: '$_h / $goal · ${_sw.elapsed.inSeconds} sn',
      progress: _h / goal,
      say: _say,
      mood: _mood,
      child: Column(
        children: [
          Expanded(
            flex: 5,
            child: LayoutBuilder(
              builder: (_, box) => Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF86C1F5), Color(0xFFD8ECFF)],
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(height: 16, color: const Color(0xFF4F9A4F)),
                    ),
                    Positioned(
                      bottom: 16,
                      child: Transform.rotate(
                        angle: sway,
                        alignment: Alignment.bottomCenter,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Ghost.of(
                              context,
                              size: 46,
                              mood: _mood == GhostMood.sad
                                  ? GhostMood.sad
                                  : GhostMood.happy,
                            ),
                            for (var i = _h - 1; i >= 0; i--) _block(i),
                          ],
                        ),
                      ),
                    ),
                    if (_falling != null)
                      Positioned(
                        bottom: 16 + 28.0 * _h + 40 - 120 * _fallT,
                        right: 40 + 90 * _fallT,
                        child: Opacity(
                          opacity: (1 - _fallT).clamp(0.0, 1.0),
                          child: Transform.rotate(
                            angle: _fallT * 2.2,
                            child: _block(_falling!),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (cur != null) ...[
            Align(
              alignment: Alignment.centerRight,
              child: JokerButton(
                kind: 'half',
                icon: Icons.filter_2_rounded,
                label: '2 şık sil',
                enabled: _picked == null && _gone.isEmpty,
                onUse: () async {
                  if (!await AppScope.read(context).useJoker('half')) return;
                  final wrong = _opts.where((o) => o.id != cur.id).toList()..shuffle();
                  setState(() => _gone.addAll(wrong.take(2).map((o) => o.id)));
                },
              ),
            ),
            Text(
              cur.tr,
              style: t.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              flex: 4,
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.2,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final o in _opts)
                    OptionTile(
                      text: _gone.contains(o.id) ? '—' : o.en,
                      english: true,
                      color: _picked == null
                          ? null
                          : (o.id == cur.id
                                ? c.green
                                : (o.id == _picked ? c.bole : null)),
                      onTap: _picked == null && !_gone.contains(o.id)
                          ? () => _answer(o)
                          : null,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
