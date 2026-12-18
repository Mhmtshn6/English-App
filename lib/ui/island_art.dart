import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Kodla çizilen yüzen ada. Her adanın kendine göre bir manzarası var
/// (ağaç, ev, çam, mantar, kristal, yel değirmeni, palmiye, kamp ateşi,
/// çiçek bahçesi, final için kale). Bitince bayrak, sıradaysa parlama gösterir.
class IslandArt extends StatelessWidget {
  final bool done;
  final bool glow;
  final double width;
  final int variant;
  final bool finale;
  const IslandArt({
    super.key,
    this.done = false,
    this.glow = false,
    this.width = 130,
    this.variant = 0,
    this.finale = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 115 / 130,
      child: CustomPaint(painter: _IslandPainter(done, glow, variant, finale)),
    );
  }
}

class _IslandPainter extends CustomPainter {
  final bool done;
  final bool glow;
  final int variant;
  final bool finale;
  _IslandPainter(this.done, this.glow, this.variant, this.finale);

  static Paint _p(int c) => Paint()..color = Color(c);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 130;
    canvas.scale(k);
    if (glow) {
      canvas.drawCircle(
        const Offset(65, 46),
        66,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0x99FFF3A3), Color(0x00FFF3A3)],
          ).createShader(Rect.fromCircle(center: const Offset(65, 46), radius: 66)),
      );
    }
    // Altta süzülme gölgesi
    canvas.drawOval(const Rect.fromLTWH(32, 106, 66, 8), _p(0x30000000));

    // Kaya gövdesi
    final rock = Path()
      ..moveTo(12, 50)
      ..cubicTo(18, 80, 44, 98, 58, 100)
      ..lineTo(65, 111)
      ..lineTo(72, 100)
      ..cubicTo(88, 98, 112, 80, 118, 50)
      ..close();
    canvas.drawPath(
      rock,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA68260), Color(0xFF6B5039), Color(0xFF4A3828)],
        ).createShader(const Rect.fromLTWH(12, 50, 106, 62)),
    );
    // Kaya katmanları ve çatlaklar
    final strata = Paint()
      ..color = const Color(0x33FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(const Rect.fromLTWH(24, 56, 82, 30), 0.25, 2.7, false, strata);
    canvas.drawArc(const Rect.fromLTWH(36, 64, 58, 26), 0.35, 2.4, false, strata);
    final crack = Paint()
      ..color = const Color(0x554A3828)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(46, 68), const Offset(52, 86), crack);
    canvas.drawLine(const Offset(82, 70), const Offset(76, 90), crack);
    // Aşağı sarkan kökler
    final root = Paint()
      ..color = const Color(0xFF3F7A3A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(30, 74)
        ..quadraticBezierTo(27, 84, 31, 90),
      root,
    );
    canvas.drawPath(
      Path()
        ..moveTo(98, 72)
        ..quadraticBezierTo(102, 82, 98, 88),
      root,
    );

    // Çimen: koyu taban, açık üst, ince parlak kenar
    canvas.drawOval(const Rect.fromLTWH(6, 26, 118, 52), _p(0xFF3E9B47));
    canvas.drawOval(const Rect.fromLTWH(12, 27, 106, 40), _p(0xFF72CF68));
    canvas.drawOval(
      const Rect.fromLTWH(22, 29, 70, 14),
      _p(0x40FFFFFF),
    );

    // Manzara
    if (finale) {
      _castle(canvas);
    } else {
      switch (variant % 9) {
        case 0:
          _roundTree(canvas, 96, 44);
          _flowers(canvas, const [Offset(34, 52), Offset(58, 62), Offset(76, 52)]);
        case 1:
          _cottage(canvas);
          _flowers(canvas, const [Offset(30, 54), Offset(50, 62)]);
        case 2:
          _pine(canvas, 92, 48, 1);
          _pine(canvas, 106, 52, .8);
          _flowers(canvas, const [Offset(34, 54), Offset(56, 62)]);
        case 3:
          _mushroom(canvas, 86, 56, 1);
          _mushroom(canvas, 100, 50, .7);
          _flowers(canvas, const [Offset(36, 52), Offset(60, 60)]);
        case 4:
          _crystals(canvas);
        case 5:
          _windmill(canvas);
          _flowers(canvas, const [Offset(32, 56), Offset(54, 62)]);
        case 6:
          _palm(canvas);
          _flowers(canvas, const [Offset(36, 54), Offset(58, 62)]);
        case 7:
          _camp(canvas);
          _roundTree(canvas, 100, 46);
        default:
          _bigFlowers(canvas);
      }
    }

    // Bayrak
    if (done) {
      canvas.drawRect(const Rect.fromLTWH(24, 6, 2.4, 36), _p(0xFFEFEFEF));
      final flag = Path()
        ..moveTo(26.4, 7)
        ..lineTo(46, 13.5)
        ..lineTo(26.4, 21)
        ..close();
      canvas.drawPath(flag, _p(0xFFFFC107));
      canvas.drawPath(
        flag,
        Paint()
          ..color = const Color(0x66B26A00)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  void _flowers(Canvas c, List<Offset> pts) {
    for (final p in pts) {
      c.drawCircle(p, 2.6, _p(0xFFFFFFFF));
      c.drawCircle(p.translate(-2.4, 0), 1.6, _p(0xFFFFFFFF));
      c.drawCircle(p.translate(2.4, 0), 1.6, _p(0xFFFFFFFF));
      c.drawCircle(p, 1.1, _p(0xFFFFC94D));
    }
  }

  void _roundTree(Canvas c, double x, double y) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 2.5, y - 14, 5, 18),
        const Radius.circular(2),
      ),
      _p(0xFF7A5230),
    );
    c.drawCircle(Offset(x, y - 20), 13, _p(0xFF2E7D32));
    c.drawCircle(Offset(x - 5, y - 24), 7, _p(0xFF4CAF50));
    c.drawCircle(Offset(x + 6, y - 18), 5, _p(0xFF388E3C));
  }

  void _pine(Canvas c, double x, double y, double s) {
    c.drawRect(Rect.fromLTWH(x - 2 * s, y - 8 * s, 4 * s, 10 * s), _p(0xFF6B4A2B));
    for (var i = 0; i < 3; i++) {
      final top = y - (34 - i * 9) * s;
      final w = (8 + i * 4) * s;
      c.drawPath(
        Path()
          ..moveTo(x, top)
          ..lineTo(x - w, top + 13 * s)
          ..lineTo(x + w, top + 13 * s)
          ..close(),
        _p(i.isEven ? 0xFF2F7D4F : 0xFF3D9460),
      );
    }
  }

  void _mushroom(Canvas c, double x, double y, double s) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: 7 * s, height: 11 * s),
        Radius.circular(3 * s),
      ),
      _p(0xFFF3E6CF),
    );
    c.drawArc(
      Rect.fromCenter(center: Offset(x, y - 4 * s), width: 22 * s, height: 20 * s),
      math.pi,
      math.pi,
      true,
      _p(0xFFD94B3F),
    );
    for (final d in [Offset(-5, -8), Offset(2, -10), Offset(6, -6)]) {
      c.drawCircle(Offset(x + d.dx * s, y + d.dy * s), 1.5 * s, _p(0xFFFFFFFF));
    }
  }

  void _crystals(Canvas c) {
    void gem(double x, double y, double w, double h, int col) {
      final path = Path()
        ..moveTo(x, y - h)
        ..lineTo(x + w, y - h * .55)
        ..lineTo(x + w * .7, y)
        ..lineTo(x - w * .7, y)
        ..lineTo(x - w, y - h * .55)
        ..close();
      c.drawPath(path, _p(col));
      c.drawPath(
        Path()
          ..moveTo(x, y - h)
          ..lineTo(x - w, y - h * .55)
          ..lineTo(x - w * .7, y)
          ..lineTo(x, y - h * .4)
          ..close(),
        _p(0x55FFFFFF),
      );
    }

    gem(82, 56, 9, 26, 0xFF4FC3F7);
    gem(98, 52, 7, 18, 0xFF81D4FA);
    gem(68, 60, 6, 14, 0xFF29B6F6);
    c.drawCircle(const Offset(82, 34), 2, _p(0xCCFFFFFF));
    c.drawCircle(const Offset(40, 50), 1.6, _p(0xCCFFFFFF));
    _flowers(c, const [Offset(34, 54), Offset(52, 62)]);
  }

  void _cottage(Canvas c) {
    c.drawRect(const Rect.fromLTWH(78, 40, 28, 20), _p(0xFFF5E8CF));
    c.drawPath(
      Path()
        ..moveTo(74, 41)
        ..lineTo(92, 24)
        ..lineTo(110, 41)
        ..close(),
      _p(0xFFC9473B),
    );
    c.drawRect(const Rect.fromLTWH(88, 47, 8, 13), _p(0xFF7A5230));
    c.drawRect(const Rect.fromLTWH(80, 44, 6, 6), _p(0xFF8FD3F4));
    c.drawRect(const Rect.fromLTWH(100, 28, 4, 8), _p(0xFF8A7A6A));
  }

  void _windmill(Canvas c) {
    c.drawPath(
      Path()
        ..moveTo(88, 62)
        ..lineTo(92, 34)
        ..lineTo(100, 34)
        ..lineTo(104, 62)
        ..close(),
      _p(0xFFF2E4C9),
    );
    c.drawPath(
      Path()
        ..moveTo(90, 34)
        ..lineTo(96, 24)
        ..lineTo(102, 34)
        ..close(),
      _p(0xFFB5503F),
    );
    final blade = Paint()
      ..color = const Color(0xFF8A6A48)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    const o = Offset(96, 36);
    for (final a in [.5, 2.07, 3.64, 5.21]) {
      c.drawLine(o, o + Offset(math.cos(a), math.sin(a)) * 14, blade);
    }
    c.drawCircle(o, 2.2, _p(0xFF5A4330));
  }

  void _palm(Canvas c) {
    c.drawPath(
      Path()
        ..moveTo(96, 58)
        ..quadraticBezierTo(100, 40, 94, 22),
      Paint()
        ..color = const Color(0xFF8A6A48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    final leaf = Paint()
      ..color = const Color(0xFF2E9E4F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    const top = Offset(94, 22);
    for (final d in const [
      Offset(-16, 4),
      Offset(-12, -6),
      Offset(0, -12),
      Offset(12, -6),
      Offset(16, 4),
    ]) {
      c.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(top.dx + d.dx * .5, top.dy + d.dy - 6, top.dx + d.dx, top.dy + d.dy + 4),
        leaf,
      );
    }
    c.drawCircle(const Offset(92, 25), 2.2, _p(0xFF7A5230));
    c.drawCircle(const Offset(97, 25), 2.2, _p(0xFF7A5230));
  }

  void _camp(Canvas c) {
    final log = Paint()
      ..color = const Color(0xFF6B4A2B)
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    c.drawLine(const Offset(46, 62), const Offset(62, 56), log);
    c.drawLine(const Offset(46, 56), const Offset(62, 62), log);
    c.drawPath(
      Path()
        ..moveTo(54, 40)
        ..quadraticBezierTo(60, 50, 56, 58)
        ..quadraticBezierTo(54, 60, 50, 58)
        ..quadraticBezierTo(46, 50, 54, 40),
      _p(0xFFFF8A3D),
    );
    c.drawPath(
      Path()
        ..moveTo(54, 48)
        ..quadraticBezierTo(57, 53, 55, 57)
        ..quadraticBezierTo(52, 57, 52, 54)
        ..close(),
      _p(0xFFFFD166),
    );
  }

  void _bigFlowers(Canvas c) {
    void flower(double x, double y, int col, double s) {
      c.drawLine(
        Offset(x, y),
        Offset(x, y + 12 * s),
        Paint()
          ..color = const Color(0xFF2F7D32)
          ..strokeWidth = 1.6 * s,
      );
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5;
        c.drawCircle(Offset(x + math.cos(a) * 4 * s, y + math.sin(a) * 4 * s), 3 * s, _p(col));
      }
      c.drawCircle(Offset(x, y), 2.4 * s, _p(0xFFFFC94D));
    }

    flower(36, 46, 0xFFFF8FB1, 1);
    flower(58, 52, 0xFFFFFFFF, 1.1);
    flower(82, 44, 0xFFFFB74D, 1);
    flower(100, 52, 0xFFE1A8FF, .9);
  }

  void _castle(Canvas c) {
    c.drawRect(const Rect.fromLTWH(66, 36, 38, 26), _p(0xFFE9E1D3));
    for (final x in [62.0, 96.0]) {
      c.drawRect(Rect.fromLTWH(x, 26, 14, 36), _p(0xFFF3ECDF));
      c.drawPath(
        Path()
          ..moveTo(x - 2, 26)
          ..lineTo(x + 7, 12)
          ..lineTo(x + 16, 26)
          ..close(),
        _p(0xFF5B6FD6),
      );
    }
    c.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(79, 46, 12, 16),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      ),
      _p(0xFF5A4330),
    );
    c.drawRect(const Rect.fromLTWH(81, 6, 1.6, 8), _p(0xFFEFEFEF));
    c.drawPath(
      Path()
        ..moveTo(82.6, 6)
        ..lineTo(92, 9.5)
        ..lineTo(82.6, 13)
        ..close(),
      _p(0xFFFFC107),
    );
    _flowers(c, const [Offset(34, 54), Offset(50, 62)]);
  }

  @override
  bool shouldRepaint(_IslandPainter o) =>
      o.done != done || o.glow != glow || o.variant != variant || o.finale != finale;
}

/// Gökyüzü: yıldızlar, ay ve [t] (0..1) ile yavaşça kayan bulutlar.
class SkyPainter extends CustomPainter {
  final double t;
  SkyPainter([this.t = 0]);

  @override
  void paint(Canvas canvas, Size size) {
    var s = 7;
    double r() {
      s = (s * 1103515245 + 12345) & 0x7fffffff;
      return s / 0x7fffffff;
    }

    // Yıldızlar (üst kısımda, bazıları büyük ve parlak)
    for (var i = 0; i < 60; i++) {
      final big = r() > .85;
      canvas.drawCircle(
        Offset(r() * size.width, r() * size.height * .5),
        big ? 1.8 : 0.6 + r() * 1.0,
        Paint()..color = Colors.white.withValues(alpha: big ? .95 : .55),
      );
    }
    // Ay
    final moon = Offset(size.width * .82, 56);
    canvas.drawCircle(
      moon,
      34,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x33FFF6D0), Color(0x00FFF6D0)],
        ).createShader(Rect.fromCircle(center: moon, radius: 34)),
    );
    canvas.drawCircle(moon, 13, Paint()..color = const Color(0xFFFFF3C4));
    canvas.drawCircle(
      moon.translate(5, -3),
      11,
      Paint()..color = const Color(0xFF14285F),
    );
    // Bulutlar (yavaşça sağa kayar)
    final cloud = Paint()..color = Colors.white.withValues(alpha: .15);
    for (var i = 0; i < 14; i++) {
      final base = r() * size.width;
      final y = 80 + r() * (size.height - 140);
      final w = 34 + r() * 40;
      final speed = .5 + r();
      final span = size.width + w * 3;
      final x = ((base + t * span * speed) % span) - w * 1.5;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: w * 2, height: w * .55),
        cloud,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + w * .5, y - w * .18),
          width: w * 1.2,
          height: w * .6,
        ),
        cloud,
      );
    }
  }

  @override
  bool shouldRepaint(SkyPainter o) => o.t != t;
}
