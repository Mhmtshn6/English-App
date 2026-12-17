import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import 'game_common.dart';

class _Drop {
  final Word w;
  double x;
  double y;
  final double vy;
  final Color color;
  final double tilt;
  _Drop(this.w, this.x, this.y, this.vy, this.color, this.tilt);
}

class _Splash {
  final Offset p;
  final Color c;
  double life = 1;
  final bool good;
  _Splash(this.p, this.c, this.good);
}

/// Kelime yağmuru: gökten düşen kelimelerden doğru olanı sepetle yakala.
class RainGame extends StatefulWidget {
  const RainGame({super.key});
  @override
  State<RainGame> createState() => _RainGameState();
}

class _RainGameState extends State<RainGame>
    with SingleTickerProviderStateMixin {
  static const _colors = [
    Color(0xFF3B6CF0),
    Color(0xFF0E9AA7),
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
  final List<_Drop> _drops = [];
  final List<_Splash> _splashes = [];
  double _bx = 150;
  double _spawn = 0;
  double _t = 0;
  double _slow = 0;
  int _score = 0;
  int _lives = 3;
  bool _over = false;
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
    _drops.clear();
    _splashes.clear();
    _score = 0;
    _lives = 3;
    _over = false;
    _slow = 0;
    _spawn = 0;
    _bx = _size.width / 2;
    _target = _bag.target();
    setState(() {});
  }

  void _tick(Duration d) {
    var dt = frameDt(d, _last);
    _last = d;
    if (_slow > 0) {
      _slow -= dt;
      dt *= .5;
    }
    _t += dt;
    if (!_over && _target != null) {
      _spawn -= dt;
      if (_spawn <= 0) {
        _spawn = math.max(0.6, 1.1 - _score * 0.02);
        final onScreen = {for (final d in _drops) d.w.id};
        final isT = !onScreen.contains(_target!.id) && _rng.nextDouble() < 0.6;
        final w = isT ? _target! : _bag.other(avoid: {...onScreen, _target!.id});
        _drops.add(
          _Drop(
            w,
            50 + _rng.nextDouble() * (_size.width - 100),
            -30,
            120 + math.min(120, _score * 4) + _rng.nextDouble() * 50,
            _colors[_rng.nextInt(_colors.length)],
            (_rng.nextDouble() - .5) * .25,
          ),
        );
      }
      final basketTop = _size.height - 70;
      for (final dr in _drops.toList()) {
        dr.y += dr.vy * dt;
        if (dr.y > basketTop - 6 && dr.y < basketTop + 26 && (dr.x - _bx).abs() < 52) {
          _drops.remove(dr);
          _caught(dr);
        } else if (dr.y > _size.height + 40) {
          _drops.remove(dr);
        }
      }
    }
    for (final s in _splashes) {
      s.life -= dt * 2.2;
    }
    _splashes.removeWhere((s) => s.life <= 0);
    setState(() {});
  }

  Future<void> _caught(_Drop d) async {
    final s = AppScope.read(context);
    final good = d.w.id == _target!.id;
    _splashes.add(_Splash(Offset(d.x, _size.height - 70), d.color, good));
    if (good) {
      _score++;
      s.gameCorrect();
      HapticFeedback.selectionClick();
      Speech.say(d.w.en, online: s.settings.online);
      _drops.clear();
      _target = _bag.target();
    } else {
      _lives--;
      s.gameWrong(_target!);
      HapticFeedback.heavyImpact();
      if (_lives <= 0) {
        _over = true;
        final rec = await s.gameFinished('rain', _score);
        if (!mounted) return;
        await showGameEnd(
          context,
          title: '$_score kelime',
          line: rec ? null : 'Rekorun: ${s.gameBest('rain')}',
          record: rec,
          onAgain: _start,
          onRevive: () {
            _over = false;
            _lives = 1;
            _drops.clear();
            _spawn = 0;
          },
        );
      }
    }
  }

  void _move(Offset p) {
    _bx = p.dx.clamp(46.0, _size.width - 46);
  }

  @override
  Widget build(BuildContext context) {
    final target = _target;
    return GameShell(
      title: 'Kelime yağmuru',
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
                    onPanDown: (d) => _move(d.localPosition),
                    onPanUpdate: (d) => _move(d.localPosition),
                    child: CustomPaint(
                      size: _size,
                      painter: _RainPainter(_drops, _splashes, _bx, _t),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Sepeti sürükle: doğru kelimeyi yakala, yanlışlardan kaç.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _RainPainter extends CustomPainter {
  final List<_Drop> drops;
  final List<_Splash> splashes;
  final double bx;
  final double t;
  _RainPainter(this.drops, this.splashes, this.bx, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0E1B3F), Color(0xFF1C2F66), Color(0xFF2B4A8C)],
        ).createShader(rect),
    );
    // ay
    canvas.drawCircle(Offset(size.width - 54, 52), 24, Paint()..color = const Color(0xFFFFF2C2));
    canvas.drawCircle(Offset(size.width - 44, 46), 22, Paint()..color = const Color(0xFF14224F));
    // yağmur çizgileri
    final line = Paint()
      ..color = Colors.white.withValues(alpha: .14)
      ..strokeWidth = 1.4;
    for (var i = 0; i < 38; i++) {
      final x = (i * 53.7) % size.width;
      final y = ((t * (260 + (i % 5) * 40) + i * 71) % (size.height + 40)) - 20;
      canvas.drawLine(Offset(x, y), Offset(x - 3, y + 14), line);
    }
    // zemin
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 30, size.width, 30),
      Paint()..color = const Color(0xFF1A2A55),
    );
    // damlalar
    for (final d in drops) {
      canvas.save();
      canvas.translate(d.x, d.y);
      canvas.rotate(d.tilt);
      const ts = TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      );
      final pw = (textWidth(d.w.en, ts) + 34).clamp(94.0, 156.0);
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: pw, height: 40),
        const Radius.circular(20),
      );
      canvas.drawRRect(r.shift(const Offset(0, 3)), Paint()..color = Colors.black26);
      canvas.drawRRect(r, Paint()..color = d.color);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: const Offset(0, -10), width: pw - 12, height: 10),
          const Radius.circular(5),
        ),
        Paint()..color = Colors.white.withValues(alpha: .2),
      );
      paintCentered(
        canvas,
        d.w.en,
        Offset.zero,
        ts,
        maxWidth: pw - 16,
      );
      canvas.restore();
    }
    // sepet
    final by = size.height - 70;
    final basket = Path()
      ..moveTo(bx - 50, by)
      ..lineTo(bx + 50, by)
      ..lineTo(bx + 38, by + 44)
      ..lineTo(bx - 38, by + 44)
      ..close();
    canvas.drawPath(basket, Paint()..color = const Color(0xFFC98A3A));
    for (var i = 1; i < 4; i++) {
      canvas.drawLine(
        Offset(bx - 50 + i * 25, by + 2),
        Offset(bx - 38 + i * 19, by + 42),
        Paint()
          ..color = const Color(0xFF8E5E22)
          ..strokeWidth = 2,
      );
    }
    canvas.drawLine(
      Offset(bx - 46, by + 18),
      Offset(bx + 46, by + 18),
      Paint()
        ..color = const Color(0xFF8E5E22)
        ..strokeWidth = 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bx - 54, by - 6, 108, 10),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFE3B261),
    );
    // sıçrama
    for (final s in splashes) {
      if (s.good) {
        final k = Curves.easeOutBack.transform((1 - s.life).clamp(0.0, 1.0));
        paintCentered(
          canvas,
          '+1',
          s.p.translate(0, -30 - 36 * (1 - s.life)),
          TextStyle(
            color: const Color(0xFFFFD36A).withValues(alpha: s.life.clamp(0.0, 1.0)),
            fontSize: 12 + 14 * k,
            fontWeight: FontWeight.w900,
          ),
          maxWidth: 80,
        );
      }
      final r = (1 - s.life) * 34 + 6;
      canvas.drawCircle(
        s.p,
        r,
        Paint()
          ..color = (s.good ? const Color(0xFFFFD36A) : const Color(0xFFE24B4A))
              .withValues(alpha: s.life.clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(_RainPainter old) => true;
}
