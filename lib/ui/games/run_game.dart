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

class _Gate {
  final List<Word> words; // 3 şerit
  double p = 0; // 0 ufuk, 1 oyuncu
  bool judged = false;
  _Gate(this.words);
}

/// Kelime koşusu: yol sana doğru akar, her kapıda doğru kelimenin şeridine geç.
class RunGame extends StatefulWidget {
  const RunGame({super.key});
  @override
  State<RunGame> createState() => _RunGameState();
}

class _RunGameState extends State<RunGame> with SingleTickerProviderStateMixin {
  final _rng = math.Random();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  List<Word> _pool = [];
  late WordBag _bag;
  double _pop = 0;
  bool _popGood = true;
  Word? _target;
  _Gate? _gate;
  int _lane = 1;
  double _speed = 0.32;
  double _t = 0;
  double _slow = 0;
  double _feedback = 0; // >0 doğru, <0 yanlış
  int _score = 0;
  int _lives = 3;
  bool _over = false;
  bool _init = false;

  // Ufuk ve yol ölçüleri (oran).
  static const double _horizon = 0.30;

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
    _pool = GameWords.pick(s, 22, minLen: 3, maxLen: 9);
    _bag = WordBag(_pool);
    _score = 0;
    _lives = 3;
    _over = false;
    _slow = 0;
    _speed = 0.32;
    _lane = 1;
    _newGate();
    setState(() {});
  }

  void _newGate() {
    _target = _bag.target();
    final o1 = _bag.other(avoid: {_target!.id});
    final o2 = _bag.other(avoid: {_target!.id, o1.id});
    final ws = [_target!, o1, o2]..shuffle(_rng);
    _gate = _Gate(ws);
  }

  void _tick(Duration d) {
    var dt = frameDt(d, _last);
    _last = d;
    if (_slow > 0) {
      _slow -= dt;
      dt *= .5;
    }
    _t += dt * (_over ? 0.2 : 1);
    _feedback *= math.pow(0.02, dt).toDouble();
    _pop = math.max(0, _pop - dt * 1.4);
    final g = _gate;
    if (!_over && g != null) {
      g.p += _speed * dt;
      if (!g.judged && g.p >= 0.92) {
        g.judged = true;
        _judge(g);
      }
      if (g.p >= 1.06) _newGate();
    }
    setState(() {});
  }

  Future<void> _judge(_Gate g) async {
    final s = AppScope.read(context);
    final w = g.words[_lane];
    if (w.id == _target!.id) {
      _score++;
      _feedback = 1;
      _pop = 1;
      _popGood = true;
      _speed = math.min(0.75, _speed + 0.018);
      s.gameCorrect();
      HapticFeedback.selectionClick();
      Speech.say(w.en, online: s.settings.online);
    } else {
      _lives--;
      _feedback = -1;
      _pop = 1;
      _popGood = false;
      s.gameWrong(_target!);
      HapticFeedback.heavyImpact();
      if (_lives <= 0) {
        _over = true;
        final rec = await s.gameFinished('run', _score);
        if (!mounted) return;
        await showGameEnd(
          context,
          title: '$_score kapı',
          line: rec ? null : 'Rekorun: ${s.gameBest('run')}',
          record: rec,
          onAgain: _start,
          onRevive: () {
            _over = false;
            _lives = 1;
            _newGate();
          },
        );
      }
    }
  }

  void _go(int d) {
    if (_over) return;
    setState(() => _lane = (_lane + d).clamp(0, 2));
  }

  @override
  Widget build(BuildContext context) {
    final target = _target;
    return GameShell(
      title: 'Kelime koşusu',
      trailing: '$_score puan',
      child: Column(
        children: [
          ArcadeBar(
            prompt: target == null ? '' : '"${target.tr}" hangisi?',
            lives: _lives,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: JokerButton(
              kind: 'slow',
              icon: Icons.slow_motion_video_rounded,
              label: 'Yavaşlat',
              enabled: _slow <= 0 && !_over,
              onUse: () async {
                if (await AppScope.read(context).useJoker('slow')) {
                  setState(() => _slow = 8);
                }
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) {
                final w = box.maxWidth, h = box.maxHeight;
                final laneX = _laneX(_lane, 0.93, w);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => _go(d.localPosition.dx < w / 2 ? -1 : 1),
                    onHorizontalDragEnd: (d) {
                      final v = d.primaryVelocity ?? 0;
                      if (v.abs() > 120) _go(v > 0 ? 1 : -1);
                    },
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _RunPainter(_gate, _t, _feedback, _lane, _pop, _popGood, _speed),
                          ),
                        ),
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeOut,
                          left: laneX - 30,
                          top: h * 0.93 - 82,
                          child: Ghost.of(
                            context,
                            size: 60,
                            mood: _feedback < -0.2
                                ? GhostMood.sad
                                : GhostMood.happy,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _go(-1),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Sol'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _go(1),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Sağ'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Şeridin ekrandaki yatay merkezi; yol ufka doğru daralır.
  static double _laneX(int lane, double p, double w) {
    final spread = 0.15 + (0.34 - 0.15) * p;
    return w / 2 + (lane - 1) * spread * w;
  }

  static double _laneXSpread(double p) => 0.15 + (0.34 - 0.15) * p;

  static double _yAt(double p, double h) {
    final y0 = h * _horizon, y1 = h * 0.93;
    return y0 + (y1 - y0) * math.pow(p, 1.7);
  }
}

class _RunPainter extends CustomPainter {
  final _Gate? gate;
  final double t;
  final double feedback;
  final int lane;
  final double pop;
  final bool popGood;
  final double speed;
  _RunPainter(
    this.gate,
    this.t,
    this.feedback,
    this.lane,
    this.pop,
    this.popGood,
    this.speed,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    // gökyüzü
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * _RunGameState._horizon + 2),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5FA8F0), Color(0xFFBFE0FF)],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.32)),
    );
    canvas.drawCircle(Offset(w * 0.78, h * 0.12), 22, Paint()..color = const Color(0xFFFFE08A));
    final cl = Paint()..color = Colors.white.withValues(alpha: .85);
    for (var i = 0; i < 3; i++) {
      final cx = ((t * (9 + i * 4) + i * w / 2.4) % (w + 140)) - 70;
      final cy = h * (0.05 + 0.055 * i);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 78, height: 22), cl);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx + 18, cy - 9), width: 46, height: 22), cl);
    }
    // tepeler
    final hills = Path()
      ..moveTo(0, h * 0.30)
      ..quadraticBezierTo(w * 0.2, h * 0.20, w * 0.42, h * 0.30)
      ..quadraticBezierTo(w * 0.65, h * 0.18, w, h * 0.30)
      ..close();
    canvas.drawPath(hills, Paint()..color = const Color(0xFF5BA05B));
    // çimen
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.30, w, h * 0.70),
      Paint()..color = const Color(0xFF4F9A4F),
    );
    // yol
    final y0 = h * 0.30;
    final road = Path()
      ..moveTo(w / 2 - w * 0.21, y0)
      ..lineTo(w / 2 + w * 0.21, y0)
      ..lineTo(w / 2 + w * 0.52, h)
      ..lineTo(w / 2 - w * 0.52, h)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF414A66));
    // şerit çizgileri (akan)
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: .75)
      ..strokeCap = StrokeCap.round;
    for (var k = 0; k < 14; k++) {
      final p = ((k / 14) + t * 0.55) % 1.0;
      final p2 = math.min(1.0, p + 0.035);
      for (final edge in [-0.5, 0.5]) {
        final x1 = w / 2 + edge * 2 * _RunGameState._laneXSpread(p) * w * 0.5;
        final x2 = w / 2 + edge * 2 * _RunGameState._laneXSpread(p2) * w * 0.5;
        dash.strokeWidth = 1.5 + 4 * p;
        canvas.drawLine(
          Offset(x1, _RunGameState._yAt(p, h)),
          Offset(x2, _RunGameState._yAt(p2, h)),
          dash,
        );
      }
    }
    // yan direkler
    for (var k = 0; k < 6; k++) {
      final p = ((k / 6) + t * 0.55) % 1.0;
      final y = _RunGameState._yAt(p, h);
      final off = w * (0.16 + 0.46 * p);
      final sc = 0.3 + 0.9 * p;
      for (final side in [-1.0, 1.0]) {
        final x = w / 2 + side * off;
        canvas.drawRect(
          Rect.fromLTWH(x - 3 * sc, y - 38 * sc, 6 * sc, 38 * sc),
          Paint()..color = const Color(0xFF7A4B2A),
        );
        canvas.drawCircle(Offset(x, y - 46 * sc), 16 * sc, Paint()..color = const Color(0xFF2F7F3A));
      }
    }
    // oyuncunun şeridi hafifçe parlar
    final lp = Path()
      ..moveTo(_RunGameState._laneX(lane, 0, w) - 0.07 * w, h * 0.30)
      ..lineTo(_RunGameState._laneX(lane, 0, w) + 0.07 * w, h * 0.30)
      ..lineTo(_RunGameState._laneX(lane, 1, w) + 0.15 * w, h)
      ..lineTo(_RunGameState._laneX(lane, 1, w) - 0.15 * w, h)
      ..close();
    canvas.drawPath(lp, Paint()..color = Colors.white.withValues(alpha: .07));
    // kapı: yolu kaplayan bir çerçeve, kelime levhaları asılı
    final g = gate;
    if (g != null) {
      final p = g.p.clamp(0.0, 1.06);
      final y = _RunGameState._yAt(p, h);
      final sc = 0.5 + 0.5 * p;
      const laneColors = [Color(0xFF3B6CF0), Color(0xFF0E9AA7), Color(0xFF9A4FD8)];
      final xl = _RunGameState._laneX(0, p, w), xr = _RunGameState._laneX(2, p, w);
      final beamY = y - 52 * sc;
      final post = Paint()..color = const Color(0xFF6B4423);
      final half = (_RunGameState._laneX(1, p, w) - _RunGameState._laneX(0, p, w)).abs() * 0.5 + 6 * sc;
      canvas.drawRect(Rect.fromLTRB(xl - half - 10 * sc, beamY, xl - half, y + 30 * sc), post);
      canvas.drawRect(Rect.fromLTRB(xr + half, beamY, xr + half + 10 * sc, y + 30 * sc), post);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(xl - half - 16 * sc, beamY - 8 * sc, xr + half + 16 * sc, beamY + 6 * sc),
          Radius.circular(6 * sc),
        ),
        Paint()..color = const Color(0xFF8B5A2B),
      );
      for (var ln = 0; ln < 3; ln++) {
        final x = _RunGameState._laneX(ln, p, w);
        final gap = (_RunGameState._laneX(1, p, w) - _RunGameState._laneX(0, p, w)).abs();
        final cw = math.min(138 * sc, gap * 0.94), ch = 64 * sc;
        final r = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: cw, height: ch),
          Radius.circular(18 * sc),
        );
        final rope = Paint()
          ..color = const Color(0xFF3A2A12)
          ..strokeWidth = 2 * sc;
        canvas.drawLine(Offset(x - cw * .3, beamY + 6 * sc), Offset(x - cw * .3, y - ch / 2), rope);
        canvas.drawLine(Offset(x + cw * .3, beamY + 6 * sc), Offset(x + cw * .3, y - ch / 2), rope);
        canvas.drawRRect(r.shift(Offset(0, 5 * sc)), Paint()..color = Colors.black26);
        canvas.drawRRect(r, Paint()..color = laneColors[ln]);
        canvas.drawRRect(
          r.deflate(3 * sc),
          Paint()
            ..color = Colors.white.withValues(alpha: .35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2 * sc,
        );
        paintCentered(
          canvas,
          g.words[ln].en,
          Offset(x, y),
          TextStyle(color: Colors.white, fontSize: 24 * sc, fontWeight: FontWeight.w800),
          maxWidth: cw - 16 * sc,
        );
      }
    }
    // hız çizgileri
    if (speed > 0.45) {
      final sl = Paint()
        ..color = Colors.white.withValues(alpha: .25 * ((speed - 0.45) / 0.3).clamp(0.0, 1.0))
        ..strokeWidth = 2;
      for (var k = 0; k < 8; k++) {
        final yy = h * 0.35 + ((t * 700 + k * 90) % (h * 0.6));
        canvas.drawLine(Offset(w * 0.04, yy), Offset(w * 0.04, yy + 26), sl);
        canvas.drawLine(Offset(w * 0.96, yy), Offset(w * 0.96, yy + 26), sl);
      }
    }
    // +1 / ✗ yükselen yazı
    if (pop > 0.02) {
      paintCentered(
        canvas,
        popGood ? '+1' : '✗',
        Offset(_RunGameState._laneX(lane, 0.93, w), h * 0.93 - 96 - (1 - pop) * 60),
        TextStyle(
          color: (popGood ? const Color(0xFFFFE08A) : const Color(0xFFFF8A80))
              .withValues(alpha: pop.clamp(0.0, 1.0)),
          fontSize: 34,
          fontWeight: FontWeight.w900,
          shadows: const [Shadow(color: Colors.black54, blurRadius: 6)],
        ),
        maxWidth: 80,
      );
    }
    // geri bildirim: kenar parlaması
    if (feedback.abs() > 0.05) {
      final c = (feedback > 0 ? const Color(0xFF1F9A6A) : const Color(0xFFE24B4A))
          .withValues(alpha: .35 * feedback.abs().clamp(0.0, 1.0));
      canvas.drawRect(
        rect,
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14,
      );
    }
  }

  @override
  bool shouldRepaint(_RunPainter old) => true;
}

