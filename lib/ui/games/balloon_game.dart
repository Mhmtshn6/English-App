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

class _Balloon {
  final Word w;
  final Color color;
  double x;
  double y;
  final double speed;
  final double phase;
  double pop = -1; // >=0: patlama animasyonu
  _Balloon(this.w, this.color, this.x, this.y, this.speed, this.phase);
}

class _Spark {
  Offset p;
  Offset v;
  double life;
  final Color c;
  _Spark(this.p, this.v, this.life, this.c);
}

/// Balon patlat: soruda istenen anlamın İngilizcesini taşıyan balonu patlat.
class BalloonGame extends StatefulWidget {
  const BalloonGame({super.key});
  @override
  State<BalloonGame> createState() => _BalloonGameState();
}

class _BalloonGameState extends State<BalloonGame>
    with SingleTickerProviderStateMixin {
  static const _colors = [
    Color(0xFFE0503C),
    Color(0xFF3B6CF0),
    Color(0xFF1F9A6A),
    Color(0xFF9A4FD8),
    Color(0xFFE59A1A),
    Color(0xFFE5508F),
  ];
  final _rng = math.Random();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Size _size = const Size(300, 500);
  List<Word> _pool = [];
  late WordBag _bag;
  Word? _target;
  final List<_Balloon> _bs = [];
  final List<_Spark> _sparks = [];
  double _spawn = 0;
  double _t = 0;
  double _slow = 0;
  int _score = 0;
  int _lives = 3;
  bool _over = false;
  double _shake = 0;
  bool _init = false;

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
    _bs.clear();
    _sparks.clear();
    _score = 0;
    _lives = 3;
    _over = false;
    _slow = 0;
    _spawn = 0;
    _newTarget();
    setState(() {});
  }

  void _newTarget() {
    _target = _bag.target();
  }

  void _tick(Duration d) {
    var dt = frameDt(d, _last);
    _last = d;
    if (_slow > 0) {
      _slow -= dt;
      dt *= .5;
    }
    _t += dt;
    if (_over) {
      setState(() {});
      return;
    }
    _shake = math.max(0, _shake - dt * 3);
    _spawn -= dt;
    if (_spawn <= 0 && _target != null) {
      _spawn = math.max(0.55, 1.05 - _score * 0.02);
      final onScreen = {
        for (final b in _bs)
          if (b.pop < 0) b.w.id,
      };
      final isT = !onScreen.contains(_target!.id) && _rng.nextDouble() < 0.6;
      final w = isT ? _target! : _bag.other(avoid: {...onScreen, _target!.id});
      _bs.add(
        _Balloon(
          w,
          _colors[_rng.nextInt(_colors.length)],
          44 + _rng.nextDouble() * (_size.width - 88),
          _size.height + 70,
          70 + math.min(80, _score * 2.5) + _rng.nextDouble() * 25,
          _rng.nextDouble() * 6,
        ),
      );
    }
    for (final b in _bs) {
      if (b.pop >= 0) {
        b.pop += dt * 3.2;
      } else {
        b.y -= b.speed * dt;
      }
    }
    _bs.removeWhere((b) => b.pop > 1 || b.y < -90);
    for (final p in _sparks) {
      p.p += p.v * dt;
      p.v = p.v.translate(0, 260 * dt);
      p.life -= dt * 1.6;
    }
    _sparks.removeWhere((p) => p.life <= 0);
    setState(() {});
  }

  void _burst(_Balloon b, {int n = 14}) {
    for (var i = 0; i < n; i++) {
      final a = _rng.nextDouble() * 2 * math.pi;
      final sp = 80 + _rng.nextDouble() * 160;
      _sparks.add(
        _Spark(Offset(b.x, b.y), Offset(math.cos(a), math.sin(a)) * sp, 1, b.color),
      );
    }
  }

  Offset _pos(_Balloon b) =>
      Offset(b.x + math.sin(_t * 1.6 + b.phase) * 12, b.y);

  Future<void> _tap(Offset p) async {
    if (_over) return;
    final s = AppScope.read(context);
    for (final b in _bs.reversed) {
      if (b.pop >= 0) continue;
      final c = _pos(b);
      final dx = (p.dx - c.dx) / 40, dy = (p.dy - c.dy) / 52;
      if (dx * dx + dy * dy > 1) continue;
      b.pop = 0;
      _burst(b);
      if (b.w.id == _target!.id) {
        _score++;
        s.gameCorrect();
        HapticFeedback.selectionClick();
        Speech.say(b.w.en, online: s.settings.online);
        for (final o in _bs) {
          if (o.pop < 0 && o != b) {
            o.pop = 0;
            _burst(o, n: 6);
          }
        }
        _newTarget();
      } else {
        _lives--;
        _shake = 1;
        s.gameWrong(_target!);
        HapticFeedback.heavyImpact();
        if (_lives <= 0) await _finish();
      }
      return;
    }
  }

  Future<void> _finish() async {
    _over = true;
    final s = AppScope.read(context);
    final rec = await s.gameFinished('balloon', _score);
    if (!mounted) return;
    await showGameEnd(
      context,
      title: '$_score balon',
      line: rec ? null : 'Rekorun: ${s.gameBest('balloon')}',
      record: rec,
      onAgain: _start,
      onRevive: () {
        _over = false;
        _lives = 1;
        _bs.clear();
        _spawn = 0;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final target = _target;
    return GameShell(
      title: 'Balon patlat',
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
                _size = Size(box.maxWidth, box.maxHeight);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: GestureDetector(
                    onTapDown: (d) => _tap(d.localPosition),
                    child: Transform.translate(
                      offset: Offset(math.sin(_shake * 40) * 9 * _shake * _shake, 0),
                      child: CustomPaint(
                        size: _size,
                        painter: _BalloonPainter(
                          _bs,
                          _sparks,
                          _t,
                          _pos,
                          t.brightness == Brightness.dark,
                        ),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Ghost.of(
                              context,
                              size: 44,
                              mood: _lives <= 1
                                  ? GhostMood.sad
                                  : GhostMood.happy,
                            ),
                          ),
                        ),
                      ),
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

class _BalloonPainter extends CustomPainter {
  final List<_Balloon> bs;
  final List<_Spark> sparks;
  final double t;
  final Offset Function(_Balloon) pos;
  final bool dark;
  _BalloonPainter(this.bs, this.sparks, this.t, this.pos, this.dark);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF1B2A5C), Color(0xFF3B5BA8), Color(0xFF8FB4E8)]
              : const [Color(0xFF6FB1F2), Color(0xFFA9D4FA), Color(0xFFE6F3FF)],
        ).createShader(rect),
    );
    // Bulutlar
    final cloud = Paint()..color = Colors.white.withValues(alpha: dark ? .16 : .75);
    for (var i = 0; i < 4; i++) {
      final cx = ((t * (8 + i * 3) + i * size.width / 3.2) % (size.width + 160)) - 80;
      final cy = 50 + i * 95.0;
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 90, height: 30), cloud);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx + 26, cy - 14), width: 56, height: 32), cloud);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx - 24, cy - 8), width: 48, height: 26), cloud);
    }
    // Balonlar
    for (final b in bs) {
      final c = pos(b);
      final k = b.pop >= 0 ? 1 + b.pop * 0.5 : 1.0;
      final a = b.pop >= 0 ? (1 - b.pop).clamp(0.0, 1.0) : 1.0;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(k);
      // ip
      if (b.pop < 0) {
        final ip = Path()
          ..moveTo(0, 50)
          ..quadraticBezierTo(8, 66, 0, 82)
          ..quadraticBezierTo(-8, 96, 0, 108);
        canvas.drawPath(
          ip,
          Paint()
            ..color = Colors.white.withValues(alpha: .7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      final body = Rect.fromCenter(center: Offset.zero, width: 80, height: 100);
      canvas.drawOval(body, Paint()..color = b.color.withValues(alpha: a));
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(-16, -24), width: 20, height: 30),
        Paint()..color = Colors.white.withValues(alpha: .32 * a),
      );
      final knot = Path()
        ..moveTo(0, 49)
        ..lineTo(-6, 58)
        ..lineTo(6, 58)
        ..close();
      canvas.drawPath(knot, Paint()..color = b.color.withValues(alpha: a));
      paintCentered(
        canvas,
        b.w.en,
        const Offset(0, -2),
        TextStyle(
          color: Colors.white.withValues(alpha: a),
          fontSize: 17,
          fontWeight: FontWeight.w800,
          shadows: const [Shadow(color: Colors.black38, blurRadius: 3)],
        ),
        maxWidth: 70,
      );
      canvas.restore();
    }
    for (final p in sparks) {
      canvas.drawCircle(
        p.p,
        4 * p.life + 1,
        Paint()..color = p.c.withValues(alpha: p.life.clamp(0.0, 1.0)),
      );
    }
  }

  @override
  bool shouldRepaint(_BalloonPainter old) => true;
}
