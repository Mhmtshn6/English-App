import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../ghost.dart';
import 'game_common.dart';

class _FGate {
  double x;
  final Word top;
  final Word bottom;
  bool judged = false;
  _FGate(this.x, this.top, this.bottom);
}

/// Uçan Bubu: dokununca yüksel. Doğru kelimenin açıklığından geç, duvarlara
/// çarpma.
class FlyGame extends StatefulWidget {
  const FlyGame({super.key});
  @override
  State<FlyGame> createState() => _FlyGameState();
}

class _FlyGameState extends State<FlyGame> with SingleTickerProviderStateMixin {
  static const double gateW = 100;
  static const double gapH = 176;
  static const double birdX = 96;
  static const double r = 15;

  final _rng = math.Random();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Size _size = const Size(300, 500);
  List<Word> _pool = [];
  late WordBag _bag;
  Word? _target;
  _FGate? _gate;
  double _y = 250;
  double _vy = 0;
  double _t = 0;
  double _pop = 0;
  bool _shield = false;
  bool _started = false;
  bool _over = false;
  int _score = 0;
  bool _init = false;

  double get _g1 => _size.height * 0.27;
  double get _g2 => _size.height * 0.73;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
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
    super.dispose();
  }

  void _start() {
    final s = AppScope.read(context);
    _pool = GameWords.pick(s, 22, minLen: 3, maxLen: 8);
    _bag = WordBag(_pool);
    _score = 0;
    _over = false;
    _shield = false;
    _started = false;
    _vy = 0;
    _y = _size.height / 2;
    _newGate(_size.width + 120);
    setState(() {});
  }

  void _newGate(double x) {
    _target = _bag.target();
    final other = _bag.other(avoid: {_target!.id});
    final flip = _rng.nextBool();
    _gate = _FGate(x, flip ? _target! : other, flip ? other : _target!);
  }

  void _flap() {
    if (_over) return;
    _started = true;
    _vy = -390;
    HapticFeedback.selectionClick();
  }

  void _tick(Duration d) {
    final dt = frameDt(d, _last);
    _last = d;
    _t += dt;
    _pop = math.max(0, _pop - dt * 1.6);
    final g = _gate;
    if (_started && !_over && g != null) {
      _vy += 1000 * dt;
      _y += _vy * dt;
      g.x -= (118 + math.min(50, _score * 3)) * dt;
      if (_y < r || _y > _size.height - r) {
        _die();
      } else if (birdX + r > g.x && birdX - r < g.x + gateW) {
        final inG1 = _y > _g1 - gapH / 2 + r * .5 && _y < _g1 + gapH / 2 - r * .5;
        final inG2 = _y > _g2 - gapH / 2 + r * .5 && _y < _g2 + gapH / 2 - r * .5;
        if (!inG1 && !inG2) {
          _die();
        } else if (!g.judged && birdX > g.x + gateW / 2) {
          g.judged = true;
          final chosen = inG1 ? g.top : g.bottom;
          _answer(chosen);
        }
      }
      if (g.x < -gateW - 10 && !_over) _newGate(_size.width + 40);
    } else if (!_started) {
      _y = _size.height / 2 + math.sin(_t * 3) * 10;
    }
    setState(() {});
  }

  void _answer(Word chosen) {
    final s = AppScope.read(context);
    if (chosen.id == _target!.id) {
      _score++;
      _pop = 1;
      s.gameCorrect();
      Speech.say(chosen.en, online: s.settings.online);
    } else {
      s.gameWrong(_target!);
      _die();
    }
  }

  Future<void> _die() async {
    if (_over) return;
    HapticFeedback.heavyImpact();
    if (_shield) {
      _shield = false;
      _vy = 0;
      _y = _size.height / 2;
      final g = _gate;
      if (g != null) g.x = math.max(g.x, birdX + r + 30);
      return;
    }
    _over = true;
    final s = AppScope.read(context);
    final rec = await s.gameFinished('fly', _score);
    if (!mounted) return;
    await showGameEnd(
      context,
      title: '$_score kapı',
      line: rec ? null : 'Rekorun: ${s.gameBest('fly')}',
      record: rec,
      onAgain: _start,
      onRevive: () {
        _over = false;
        _vy = 0;
        _y = _size.height / 2;
        _newGate(_size.width + 120);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = _target;
    return GameShell(
      title: 'Uçan Bubu',
      trailing: '$_score puan',
      child: Column(
        children: [
          ArcadeBar(
            prompt: target == null ? '' : '"${target.tr}" hangisi?',
            lives: _over ? 0 : 3,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: JokerButton(
              kind: 'shield',
              icon: Icons.shield_rounded,
              label: 'Kalkan',
              enabled: !_shield && !_over,
              onUse: () async {
                if (await AppScope.read(context).useJoker('shield')) {
                  setState(() => _shield = true);
                }
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) {
                _size = Size(box.maxWidth, box.maxHeight);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (_) => _flap(),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _FlyPainter(
                              _gate,
                              _t,
                              _g1,
                              _g2,
                              gapH,
                              gateW,
                              _started,
                            ),
                          ),
                        ),
                        Positioned(
                          left: birdX - 30,
                          top: _y - 40,
                          child: Transform.rotate(
                            angle: (_vy / 1000).clamp(-0.3, 0.4),
                            child: Container(
                              decoration: _shield
                                  ? BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF7FD6FF),
                                        width: 3,
                                      ),
                                      color: const Color(0x337FD6FF),
                                    )
                                  : null,
                              child: Ghost.of(
                              context,
                              size: 60,
                              mood: _over ? GhostMood.sad : GhostMood.happy,
                            ),
                            ),
                          ),
                        ),
                        if (_pop > 0)
                          Positioned(
                            left: birdX - 20,
                            top: _y - 60 - 40 * (1 - _pop),
                            child: Opacity(
                              opacity: _pop.clamp(0.0, 1.0),
                              child: Text(
                                '+1',
                                style: TextStyle(
                                  color: const Color(0xFFFFE08A),
                                  fontSize: 14 + 14 * Curves.easeOutBack.transform(1 - _pop),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        if (!_started && !_over)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 28,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Başlamak için dokun',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FlyPainter extends CustomPainter {
  final _FGate? gate;
  final double t;
  final double g1, g2, gapH, gateW;
  final bool started;
  _FlyPainter(this.gate, this.t, this.g1, this.g2, this.gapH, this.gateW, this.started);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1F2F6B), Color(0xFF5B7FD6), Color(0xFFF0B27A)],
        ).createShader(rect),
    );
    // yıldızlar ve bulutlar
    final star = Paint()..color = Colors.white.withValues(alpha: .7);
    for (var i = 0; i < 26; i++) {
      final x = (i * 61.3 + t * 8) % size.width;
      final y = (i * 37.7) % (size.height * .55);
      canvas.drawCircle(Offset(size.width - x, y), 1 + (i % 3) * .5, star);
    }
    final cloud = Paint()..color = Colors.white.withValues(alpha: .35);
    for (var i = 0; i < 3; i++) {
      final cx = ((t * (22 + i * 9) + i * size.width / 2.2) % (size.width + 180)) - 90;
      final cy = size.height * (0.18 + i * 0.28);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 110, height: 34), cloud);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx + 30, cy - 15), width: 66, height: 34), cloud);
    }
    final g = gate;
    if (g == null) return;
    final x = g.x;
    final pieces = [
      Rect.fromLTRB(x, -10, x + gateW, g1 - gapH / 2),
      Rect.fromLTRB(x, g1 + gapH / 2, x + gateW, g2 - gapH / 2),
      Rect.fromLTRB(x, g2 + gapH / 2, x + gateW, size.height + 10),
    ];
    for (final p in pieces) {
      final rr = RRect.fromRectAndRadius(p, const Radius.circular(12));
      canvas.drawRRect(rr, Paint()..color = const Color(0xFF223A7A));
      canvas.drawRRect(
        rr.deflate(4),
        Paint()
          ..color = const Color(0xFF3B6CF0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      // çini motifleri
      canvas.save();
      canvas.clipRRect(rr);
      for (var yy = p.top + 18; yy < p.bottom; yy += 36) {
        canvas.drawCircle(Offset(x + gateW / 2, yy), 6, Paint()..color = const Color(0xFF0E9AA7));
        canvas.drawCircle(Offset(x + gateW / 2, yy), 2.4, Paint()..color = Colors.white);
      }
      canvas.restore();
    }
    // kelime tabelaları
    for (final e in [(g.top, g1), (g.bottom, g2)]) {
      final c = Offset(x + gateW / 2, e.$2);
      final board = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: gateW - 8, height: 38),
        const Radius.circular(11),
      );
      canvas.drawRRect(board, Paint()..color = const Color(0xFFFFE08A));
      paintCentered(
        canvas,
        e.$1.en,
        c,
        const TextStyle(color: Color(0xFF3A2A06), fontSize: 17, fontWeight: FontWeight.w900),
        maxWidth: gateW - 18,
      );
    }
  }

  @override
  bool shouldRepaint(_FlyPainter old) => true;
}
