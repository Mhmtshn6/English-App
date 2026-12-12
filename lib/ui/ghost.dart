import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/journey.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import '../logic/special_days.dart';
import 'theme.dart';

enum GhostMood { idle, happy, party, sad, sleepy }

/// Bubu: kodla çizilen, süzülen ve göz kırpan hayalet.
///
/// [vitality] 1 = canlı, 0.2 = solmuş (saydamlaşır, uyuklar).
class Ghost extends StatefulWidget {
  final double size;
  final GhostMood mood;
  final double vitality;
  final int stage;
  final Set<Accessory> accessories;

  /// Özel gün kıyafeti (yılbaşı şapkası, bayrak...). Şapkanın yerine geçer.
  final Outfit? special;

  const Ghost({
    super.key,
    this.size = 96,
    this.mood = GhostMood.idle,
    this.vitality = 1,
    this.stage = 1,
    this.accessories = const {},
    this.special,
  });

  /// Uygulama durumundan Bubu'yu kurar (canlılık, evre, aksesuarlar).
  factory Ghost.of(
    BuildContext context, {
    Key? key,
    double size = 96,
    GhostMood? mood,
  }) {
    final s = AppScope.of(context);
    final v = s.ghostVitality;
    return Ghost(
      key: key,
      size: size,
      vitality: v,
      stage: s.ghostStage,
      accessories: s.accessories,
      special: s.specialDay?.outfit,
      mood:
          mood ??
          (v < 0.5
              ? GhostMood.sleepy
              : (v < 0.8 ? GhostMood.sad : GhostMood.idle)),
    );
  }

  @override
  State<Ghost> createState() => _GhostState();
}

class _GhostState extends State<Ghost> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
      _c.value = 0.25;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.size;
    return Semantics(
      label: '$ghostName, ${_moodLabel(widget.mood)}',
      image: true,
      child: SizedBox(
        width: w,
        height: w * 1.4,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(
            painter: _GhostPainter(
              t: _c.value,
              mood: widget.mood,
              vitality: widget.vitality.clamp(0.2, 1.0),
              stage: widget.stage,
              acc: widget.accessories,
              special: widget.special,
            ),
          ),
        ),
      ),
    );
  }

  static String _moodLabel(GhostMood m) => switch (m) {
    GhostMood.idle => 'sana bakıyor',
    GhostMood.happy => 'seviniyor',
    GhostMood.party => 'kutluyor',
    GhostMood.sad => 'üzgün',
    GhostMood.sleepy => 'soluyor ve uyukluyor',
  };
}

class _GhostPainter extends CustomPainter {
  final double t; // 0..1 döngü
  final GhostMood mood;
  final double vitality;
  final int stage;
  final Set<Accessory> acc;
  final Outfit? special;

  _GhostPainter({
    required this.t,
    required this.mood,
    required this.vitality,
    required this.stage,
    required this.acc,
    this.special,
  });

  static const _ink = Color(0xFF2D3142);
  static const _bodyLive = Color(0xFFC9CCD6);
  static const _bodyFaded = Color(0xFFE6E7EC);
  static const _line = Color(0xFF8C90A0);

  @override
  void paint(Canvas canvas, Size size) {
    // Mantıksal kutu 100 x 140 (üstte 14 birim şapka payı).
    final k = size.width / 100;
    canvas.scale(k);
    final wave = math.sin(t * 2 * math.pi);

    // Gölge
    final shadowW = 30 - wave * 3;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(50, 136),
        width: shadowW * 2,
        height: 6,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.12 * vitality),
    );

    double dy;
    double rot = 0;
    switch (mood) {
      case GhostMood.happy:
        dy = -(math.sin(t * 6 * math.pi).abs()) * 12;
      case GhostMood.party:
        dy = -(math.sin(t * 4 * math.pi).abs()) * 6;
        rot = math.sin(t * 8 * math.pi) * 0.07;
      case GhostMood.sad || GhostMood.sleepy:
        dy = wave * 3 + 4;
      case GhostMood.idle:
        dy = wave * 5;
    }

    final scale = switch (stage) {
      0 => 0.8,
      1 => 0.9,
      _ => 1.0,
    };

    canvas.save();
    canvas.translate(50, 14 + 118 + dy);
    canvas.rotate(rot);
    canvas.scale(scale);
    canvas.translate(-50, -118);

    final alpha = vitality;
    final body = Color.lerp(
      _bodyFaded,
      _bodyLive,
      vitality,
    )!.withValues(alpha: 0.35 + 0.65 * alpha);

    final bodyPath = Path()
      ..moveTo(0, 60)
      ..cubicTo(0, 4, 100, 4, 100, 60)
      ..lineTo(100, 118)
      ..quadraticBezierTo(91, 106, 81, 118)
      ..quadraticBezierTo(71, 130, 61, 118)
      ..quadraticBezierTo(50, 106, 39, 118)
      ..quadraticBezierTo(29, 130, 19, 118)
      ..quadraticBezierTo(9, 106, 0, 118)
      ..close();
    canvas.drawPath(bodyPath, Paint()..color = body);

    // Atkı gövdeye kırpılır.
    if (acc.contains(Accessory.scarf)) {
      canvas.save();
      canvas.clipPath(bodyPath);
      final p = Paint()
        ..color = Pigment.turquoise.withValues(alpha: 0.4 + 0.6 * alpha);
      canvas.drawRect(const Rect.fromLTWH(-2, 86, 104, 11), p);
      canvas.restore();
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(68, 92, 10, 24),
          const Radius.circular(3),
        ),
        Paint()..color = Pigment.turquoise.withValues(alpha: 0.4 + 0.6 * alpha),
      );
    }

    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = _line.withValues(alpha: 0.3 + 0.7 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Parlama
    canvas.drawPath(
      Path()
        ..moveTo(16, 36)
        ..cubicTo(22, 20, 36, 14, 48, 14),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    final ink = _ink.withValues(alpha: 0.4 + 0.6 * alpha);
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    // Gözler
    final blink = (t % 0.5) > 0.47; // her ~1.6 sn'de bir kırpar
    switch (mood) {
      case GhostMood.happy || GhostMood.party:
        canvas.drawPath(_arc(26, 60, -12), stroke);
        canvas.drawPath(_arc(60, 60, -12), stroke);
      case GhostMood.sleepy:
        canvas.drawPath(_arc(26, 60, 6), stroke);
        canvas.drawPath(_arc(60, 60, 6), stroke);
      case GhostMood.idle || GhostMood.sad:
        if (blink) {
          canvas.drawLine(const Offset(27, 60), const Offset(41, 60), stroke);
          canvas.drawLine(const Offset(61, 60), const Offset(75, 60), stroke);
        } else {
          final eyeY = mood == GhostMood.sad ? 62.0 : 58.0;
          for (final x in [34.0, 68.0]) {
            canvas.drawOval(
              Rect.fromCenter(center: Offset(x, eyeY), width: 14, height: 20),
              Paint()..color = ink,
            );
            canvas.drawCircle(
              Offset(x + 2, eyeY - 4),
              2.6,
              Paint()..color = Colors.white.withValues(alpha: alpha),
            );
          }
          if (mood == GhostMood.sad) {
            // Üzgün kaşlar
            canvas.drawLine(
              const Offset(26, 46),
              const Offset(40, 50),
              stroke..strokeWidth = 2.5,
            );
            canvas.drawLine(const Offset(76, 46), const Offset(62, 50), stroke);
            stroke.strokeWidth = 3.5;
          }
        }
    }

    // Gözlük
    if (acc.contains(Accessory.glasses)) {
      final g = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;
      canvas.drawCircle(const Offset(34, 59), 12, g);
      canvas.drawCircle(const Offset(68, 59), 12, g);
      canvas.drawLine(const Offset(46, 58), const Offset(56, 58), g);
    }

    // Yanaklar
    final cheek = Paint()
      ..color = const Color(0xFFF2A7B8).withValues(alpha: 0.7 * alpha);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(22, 76), width: 14, height: 8),
      cheek,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(80, 76), width: 14, height: 8),
      cheek,
    );

    // Ağız
    switch (mood) {
      case GhostMood.happy || GhostMood.party:
        canvas.drawPath(
          Path()
            ..moveTo(40, 73)
            ..quadraticBezierTo(51, 92, 62, 73)
            ..close(),
          Paint()..color = ink,
        );
      case GhostMood.sad || GhostMood.sleepy:
        canvas.drawPath(
          Path()
            ..moveTo(44, 84)
            ..quadraticBezierTo(51, 77, 58, 84),
          stroke..strokeWidth = 3,
        );
      case GhostMood.idle:
        canvas.drawPath(
          Path()
            ..moveTo(44, 77)
            ..quadraticBezierTo(51, 83, 58, 77),
          stroke..strokeWidth = 3,
        );
    }

    // Gözyaşı
    if (mood == GhostMood.sad) {
      final p = (t * 2) % 1;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(30, 72 + p * 22), width: 6, height: 10),
        Paint()
          ..color = const Color(0xFF7FB3E8).withValues(alpha: (1 - p) * alpha),
      );
    }

    // Nazar boncuğu
    if (acc.contains(Accessory.nazar)) {
      const c = Offset(90, 96);
      canvas.drawCircle(c, 7.5, Paint()..color = Pigment.cobalt);
      canvas.drawCircle(c, 5.2, Paint()..color = Colors.white);
      canvas.drawCircle(c, 3.6, Paint()..color = const Color(0xFF7FB3E8));
      canvas.drawCircle(c, 1.8, Paint()..color = _ink);
    }

    // Türkiye turu bölge rozetleri: gövdenin alt kenarında sıralı.
    for (final (i, r) in trRegions.indexed) {
      final a = regionPins[r.id]!;
      if (acc.contains(a)) _pin(canvas, Offset(13 + 12.5 * i, 104), r.id);
    }

    // Şapka: kep fesin yerine geçer.
    if (special == Outfit.partyHat) {
      _partyHat(canvas);
    } else if (acc.contains(Accessory.cap) || special == Outfit.exam) {
      canvas.drawRect(
        const Rect.fromLTWH(37, 8, 26, 10),
        Paint()..color = _ink,
      );
      canvas.drawPath(
        Path()
          ..moveTo(18, 6)
          ..lineTo(50, -6)
          ..lineTo(82, 6)
          ..lineTo(50, 16)
          ..close(),
        Paint()..color = _ink,
      );
      final tassel = Paint()
        ..color = Pigment.ochre
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawPath(
        Path()
          ..moveTo(50, 5)
          ..lineTo(76, 8)
          ..lineTo(76, 22),
        tassel,
      );
    } else if (acc.contains(Accessory.fez)) {
      canvas.drawPath(
        Path()
          ..moveTo(35, 18)
          ..lineTo(65, 18)
          ..lineTo(61, -2)
          ..lineTo(39, -2)
          ..close(),
        Paint()..color = Pigment.bole,
      );
      final tassel = Paint()
        ..color = _ink
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawPath(
        Path()
          ..moveTo(50, -2)
          ..quadraticBezierTo(62, -2, 64, 10),
        tassel,
      );
      canvas.drawCircle(const Offset(64, 11), 2.5, Paint()..color = _ink);
    }

    // Özel gün: elinde tuttuğu şey (sol alt).
    _sideItem(canvas);

    canvas.restore();

    // Uyku "z"leri
    if (mood == GhostMood.sleepy) {
      for (var i = 0; i < 2; i++) {
        final p = (t + i * 0.5) % 1;
        final tp = TextPainter(
          text: TextSpan(
            text: 'z',
            style: TextStyle(
              color: _line.withValues(alpha: (1 - p) * 0.9),
              fontSize: 14 + i * 3,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(84 + p * 10, 30 - p * 26 - i * 6));
      }
    }

    // Kutlama yıldızları
    if (mood == GhostMood.party) {
      for (final (i, o) in [
        const Offset(6, 24),
        const Offset(92, 14),
        const Offset(96, 70),
      ].indexed) {
        final p = (t * 2 + i / 3) % 1;
        final s = math.sin(p * math.pi);
        _star(canvas, o, 3 + s * 4, Pigment.ochre.withValues(alpha: s));
      }
    }
  }

  /// Bölge rozeti: beyaz zemin üzerinde bölgenin küçük simgesi.
  void _pin(Canvas canvas, Offset o, String region) {
    canvas.drawCircle(o, 6.2, Paint()..color = Colors.white.withValues(alpha: .92));
    canvas.drawCircle(
      o,
      6.2,
      Paint()
        ..color = _line.withValues(alpha: .6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8,
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..style = PaintingStyle.fill;
    switch (region) {
      case 'marmara': // köprü
        line.color = const Color(0xFF3B6FD8);
        canvas.drawLine(o + const Offset(-4, 2), o + const Offset(4, 2), line);
        canvas.drawLine(o + const Offset(-2.2, -3.5), o + const Offset(-2.2, 2), line);
        canvas.drawLine(o + const Offset(2.2, -3.5), o + const Offset(2.2, 2), line);
        canvas.drawPath(
          Path()
            ..moveTo(o.dx - 4, o.dy + 2)
            ..quadraticBezierTo(o.dx, o.dy - 3.5, o.dx + 4, o.dy + 2),
          line..strokeWidth = .8,
        );
      case 'ege': // zeytin
        fill.color = const Color(0xFF6B8E23);
        canvas.drawOval(Rect.fromCenter(center: o, width: 5.2, height: 7.5), fill);
        line
          ..color = const Color(0xFF4F6B1A)
          ..strokeWidth = .9;
        canvas.drawLine(o + const Offset(0, -3.6), o + const Offset(1.6, -5), line);
      case 'akdeniz': // portakal
        fill.color = const Color(0xFFF08A24);
        canvas.drawCircle(o + const Offset(0, .6), 3.8, fill);
        fill.color = const Color(0xFF4F8A3A);
        canvas.drawOval(
          Rect.fromCenter(center: o + const Offset(1.8, -3.2), width: 3.2, height: 1.8),
          fill,
        );
      case 'ic': // buğday
        line
          ..color = const Color(0xFFC9972A)
          ..strokeWidth = .9;
        canvas.drawLine(o + const Offset(0, 4.5), o + const Offset(0, -4), line);
        fill.color = const Color(0xFFD4A12E);
        for (final dy in [-3.0, -0.6, 1.8]) {
          canvas.drawOval(Rect.fromCenter(center: o + Offset(-1.8, dy), width: 2.6, height: 1.6), fill);
          canvas.drawOval(Rect.fromCenter(center: o + Offset(1.8, dy + 0.6), width: 2.6, height: 1.6), fill);
        }
      case 'karadeniz': // çay yaprağı
        fill.color = const Color(0xFF2E8B57);
        canvas.drawPath(
          Path()
            ..moveTo(o.dx - 3.5, o.dy + 3.5)
            ..quadraticBezierTo(o.dx - 4.5, o.dy - 3.5, o.dx + 3.5, o.dy - 4)
            ..quadraticBezierTo(o.dx + 4.5, o.dy + 3.5, o.dx - 3.5, o.dy + 3.5)
            ..close(),
          fill,
        );
      case 'dogu': // dağ
        fill.color = const Color(0xFF6C7A99);
        canvas.drawPath(
          Path()
            ..moveTo(o.dx - 5, o.dy + 3.5)
            ..lineTo(o.dx - .5, o.dy - 4)
            ..lineTo(o.dx + 5, o.dy + 3.5)
            ..close(),
          fill,
        );
        fill.color = Colors.white;
        canvas.drawPath(
          Path()
            ..moveTo(o.dx - 2, o.dy - .4)
            ..lineTo(o.dx - .5, o.dy - 4)
            ..lineTo(o.dx + 1.2, o.dy - 1.2)
            ..close(),
          fill,
        );
      case 'gdogu': // antep fıstığı
        fill.color = const Color(0xFFA3C45A);
        canvas.drawOval(Rect.fromCenter(center: o, width: 5.5, height: 7.5), fill);
        line
          ..color = const Color(0xFF5F7A2A)
          ..strokeWidth = .8;
        canvas.drawLine(o + const Offset(0, -3.4), o + const Offset(0, 0), line);
    }
  }

  void _partyHat(Canvas canvas) {
    final cone = Path()
      ..moveTo(34, 18)
      ..lineTo(66, 18)
      ..lineTo(52, -16)
      ..close();
    canvas.drawPath(cone, Paint()..color = Pigment.cobalt);
    canvas.save();
    canvas.clipPath(cone);
    final stripe = Paint()
      ..color = Pigment.ochre
      ..strokeWidth = 3;
    for (var y = -10.0; y < 20; y += 9) {
      canvas.drawLine(Offset(30, y + 6), Offset(70, y - 4), stripe);
    }
    canvas.restore();
    canvas.drawCircle(const Offset(52, -16), 4, Paint()..color = Pigment.bole);
  }

  void _sideItem(Canvas canvas) {
    switch (special) {
      case Outfit.flag:
        canvas.drawLine(
          const Offset(8, 66),
          const Offset(8, 112),
          Paint()
            ..color = _ink
            ..strokeWidth = 2,
        );
        canvas.drawRect(
          const Rect.fromLTWH(8, 66, 26, 17),
          Paint()..color = const Color(0xFFE30A17),
        );
        canvas.drawCircle(
          const Offset(18, 74.5),
          5,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          const Offset(19.4, 74.5),
          4,
          Paint()..color = const Color(0xFFE30A17),
        );
        _star(canvas, const Offset(25, 74.5), 2.6, Colors.white);
      case Outfit.pumpkin:
        const c = Offset(12, 106);
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 22, height: 17),
          Paint()..color = const Color(0xFFE8862A),
        );
        final rib = Paint()
          ..color = const Color(0xFFB8611A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
        canvas.drawOval(Rect.fromCenter(center: c, width: 9, height: 17), rib);
        canvas.drawRect(
          const Rect.fromLTWH(10.5, 94, 3, 5),
          Paint()..color = Pigment.green,
        );
      case Outfit.heart:
        final h = Path()
          ..moveTo(12, 112)
          ..cubicTo(-4, 100, 2, 88, 12, 96)
          ..cubicTo(22, 88, 28, 100, 12, 112)
          ..close();
        canvas.drawPath(h, Paint()..color = Pigment.bole);
      case Outfit.candy:
        const c = Offset(12, 104);
        final wrap = Paint()..color = Pigment.ochre;
        canvas.drawPath(
          Path()
            ..moveTo(4, 104)
            ..lineTo(-3, 98)
            ..lineTo(-3, 110)
            ..close(),
          wrap,
        );
        canvas.drawPath(
          Path()
            ..moveTo(20, 104)
            ..lineTo(27, 98)
            ..lineTo(27, 110)
            ..close(),
          wrap,
        );
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 18, height: 12),
          Paint()..color = Pigment.turquoise,
        );
      case Outfit.apple:
        canvas.drawCircle(
          const Offset(12, 104),
          8,
          Paint()..color = Pigment.bole,
        );
        canvas.drawLine(
          const Offset(12, 96),
          const Offset(13, 91),
          Paint()
            ..color = _ink
            ..strokeWidth = 1.5,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(17, 93), width: 7, height: 4),
          Paint()..color = Pigment.green,
        );
      case Outfit.partyHat || Outfit.exam || null:
        break;
    }
  }

  Path _arc(double x, double y, double h) => Path()
    ..moveTo(x, y)
    ..quadraticBezierTo(x + 8, y + h, x + 16, y);

  void _star(Canvas canvas, Offset c, double r, Color color) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final rr = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(p..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_GhostPainter o) =>
      o.t != t ||
      o.mood != mood ||
      o.vitality != vitality ||
      o.stage != stage ||
      o.acc != acc ||
      o.special != special;
}

/// Bubu + konuşma balonu.
class GhostSays extends StatelessWidget {
  final String text;
  final double size;
  final GhostMood? mood;

  /// Kobalt zemin üzerinde mi (balon rengi buna göre).
  final bool onField;
  const GhostSays(
    this.text, {
    super.key,
    this.size = 72,
    this.mood,
    this.onField = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final bg = onField
        ? Colors.white.withValues(alpha: 0.12)
        : t.colorScheme.surfaceContainerHighest;
    final fg = onField ? c.onField : t.colorScheme.onSurface;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Ghost.of(context, size: size, mood: mood),
        const SizedBox(width: 10),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Container(
              key: ValueKey(text),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Text(
                text,
                style: t.textTheme.bodyMedium?.copyWith(
                  color: fg,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bubu'nun gardırobu: kazanılan ve kilitli aksesuarlar, büyüme evresi.
Future<void> showWardrobe(BuildContext context) {
  final s = AppScope.read(context);
  final earned = s.accessories;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final t = Theme.of(ctx);
      final stageName = switch (s.ghostStage) {
        0 => 'Minik $ghostName',
        1 => ghostName,
        2 => 'Bilgin $ghostName',
        _ => 'Mezun $ghostName',
      };
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            children: [
              Ghost.of(ctx, size: 120, mood: GhostMood.happy),
              const SizedBox(height: 8),
              Text(
                stageName,
                style: t.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Kelime gördükçe büyürüm. Rozet kazandıkça yeni şeyler giyerim.',
                textAlign: TextAlign.center,
                style: t.textTheme.bodyMedium?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              for (final a in Accessory.values)
                ListTile(
                  leading: Icon(
                    earned.contains(a)
                        ? Icons.check_circle_rounded
                        : Icons.lock_outline_rounded,
                    color: earned.contains(a)
                        ? Cini.of(ctx).green
                        : t.colorScheme.onSurfaceVariant,
                  ),
                  title: Text(a.title),
                  subtitle: Text(earned.contains(a) ? 'Takıyor' : a.how),
                ),
            ],
          ),
        ),
      );
    },
  );
}
