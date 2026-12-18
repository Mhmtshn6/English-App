import 'package:flutter/material.dart';

/// Kodla çizilen yüzen ada: altta kaya, üstte çimen, bir ağaç. Bitince bayrak,
/// sıradaysa parlama gösterir.
class IslandArt extends StatelessWidget {
  final bool done;
  final bool glow;
  final double width;
  const IslandArt({
    super.key,
    this.done = false,
    this.glow = false,
    this.width = 130,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 115 / 130,
      child: CustomPaint(painter: _IslandPainter(done, glow)),
    );
  }
}

class _IslandPainter extends CustomPainter {
  final bool done;
  final bool glow;
  _IslandPainter(this.done, this.glow);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 130;
    canvas.scale(k);
    if (glow) {
      canvas.drawCircle(
        const Offset(65, 46),
        62,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0x88FFF3A3), Color(0x00FFF3A3)],
          ).createShader(Rect.fromCircle(center: const Offset(65, 46), radius: 62)),
      );
    }
    // Altta süzülme gölgesi
    canvas.drawOval(
      const Rect.fromLTWH(30, 104, 70, 9),
      Paint()..color = const Color(0x33000000),
    );
    // Kaya
    final rock = Path()
      ..moveTo(14, 50)
      ..cubicTo(22, 82, 50, 100, 65, 98)
      ..cubicTo(82, 100, 108, 82, 116, 50)
      ..close();
    canvas.drawPath(
      rock,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9C7A52), Color(0xFF5A4330)],
        ).createShader(const Rect.fromLTWH(14, 50, 102, 50)),
    );
    // Kaya çatlakları
    final crack = Paint()
      ..color = const Color(0x445A4330)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(48, 66), const Offset(54, 84), crack);
    canvas.drawLine(const Offset(80, 68), const Offset(74, 88), crack);
    // Çimen
    canvas.drawOval(
      const Rect.fromLTWH(8, 26, 114, 50),
      Paint()..color = const Color(0xFF4CAF50),
    );
    canvas.drawOval(
      const Rect.fromLTWH(14, 28, 102, 38),
      Paint()..color = const Color(0xFF7BD36F),
    );
    // Çiçekler
    final fl = Paint()..color = Colors.white;
    for (final p in const [Offset(34, 52), Offset(60, 62), Offset(78, 50)]) {
      canvas.drawCircle(p, 2.4, fl);
      canvas.drawCircle(p, 1, Paint()..color = const Color(0xFFFFC94D));
    }
    // Ağaç
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(95, 30, 5, 18),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF7A5230),
    );
    canvas.drawCircle(const Offset(97, 26), 13, Paint()..color = const Color(0xFF2E7D32));
    canvas.drawCircle(const Offset(92, 22), 7, Paint()..color = const Color(0xFF43A047));
    // Bayrak
    if (done) {
      canvas.drawRect(
        const Rect.fromLTWH(26, 8, 2.4, 34),
        Paint()..color = const Color(0xFFEFEFEF),
      );
      final flag = Path()
        ..moveTo(28.4, 9)
        ..lineTo(46, 15)
        ..lineTo(28.4, 22)
        ..close();
      canvas.drawPath(flag, Paint()..color = const Color(0xFFFFC107));
    }
  }

  @override
  bool shouldRepaint(_IslandPainter o) => o.done != done || o.glow != glow;
}

/// Gökyüzü arka planı: bulutlar ve yıldızlar.
class SkyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final star = Paint()..color = Colors.white.withValues(alpha: .7);
    var s = 7;
    double r() {
      s = (s * 1103515245 + 12345) & 0x7fffffff;
      return s / 0x7fffffff;
    }

    for (var i = 0; i < 50; i++) {
      canvas.drawCircle(
        Offset(r() * size.width, r() * size.height * .45),
        0.6 + r() * 1.2,
        star,
      );
    }
    final cloud = Paint()..color = Colors.white.withValues(alpha: .16);
    for (var i = 0; i < 14; i++) {
      final x = r() * size.width;
      final y = 60 + r() * (size.height - 120);
      final w = 34 + r() * 40;
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: w * 2, height: w * .55), cloud);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + w * .5, y - w * .18), width: w * 1.2, height: w * .6),
        cloud,
      );
    }
  }

  @override
  bool shouldRepaint(SkyPainter o) => false;
}
