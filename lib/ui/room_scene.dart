import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import 'ghost.dart';
import 'house_view.dart' show tileGlaze;
import 'word_details.dart';

/// Çini rengi seçenekleri: 0 karışık (her kelimenin kendi rengi), diğerleri
/// tek renk. İkinci renk motifin ortasında kullanılır.
const tileColorNames = [
  'Karışık',
  'Kobalt',
  'Turkuaz',
  'Lale',
  'Yeşil',
  'Mor',
  'Altın',
];
const _tilePairs = <(Color, Color)>[
  (Color(0xFF1D4ED8), Color(0xFF0E9AA7)),
  (Color(0xFF0E9AA7), Color(0xFF1D4ED8)),
  (Color(0xFFC0392B), Color(0xFFF2A71B)),
  (Color(0xFF3B6D11), Color(0xFFF2A71B)),
  (Color(0xFF7F77DD), Color(0xFFF2A71B)),
  (Color(0xFFF2A71B), Color(0xFF1D4ED8)),
];

/// Önizleme için bir çini renk çifti (renk seçiciler kullanır).
Color tileColorSwatch(int i) =>
    i <= 0 ? const Color(0xFF1D4ED8) : _tilePairs[(i - 1) % _tilePairs.length].$1;

(Color, Color) _pairFor(String wordId, int colorIdx) {
  if (colorIdx <= 0) return (tileGlaze(wordId), const Color(0xFFF2F6FF));
  return _tilePairs[(colorIdx - 1) % _tilePairs.length];
}

/// Bir odanın canlı çizimi: duvarda çini panosu (5 x 3), odaya özgü eşyalar,
/// hareketli ışık, perde ve buhar. Yeni çini yukarıdan düşüp yerine oturur.
/// Dolu çiniye dokununca kelimesi açılır.
class RoomScene extends StatefulWidget {
  final int room;
  final List<String> tiles;
  final bool current;

  /// Çini olmayan bir yere dokununca (ör. kartı açmak için).
  final VoidCallback? onBackgroundTap;
  const RoomScene({
    super.key,
    required this.room,
    required this.tiles,
    this.current = false,
    this.onBackgroundTap,
  });

  @override
  State<RoomScene> createState() => _RoomSceneState();
}

class _RoomSceneState extends State<RoomScene> with TickerProviderStateMixin {
  late final AnimationController _amb = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  int? _dropIndex;

  @override
  void didUpdateWidget(RoomScene old) {
    super.didUpdateWidget(old);
    if (old.room == widget.room && widget.tiles.length > old.tiles.length) {
      _dropIndex = widget.tiles.length - 1;
      _drop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _amb.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _tapAt(Offset p, double width) {
    final k = width / _sceneW;
    final x = p.dx / k, y = p.dy / k;
    final col = ((x - _mx) / _ts).floor();
    final row = ((y - _my) / _ts).floor();
    final i = (2 - row) * 5 + col;
    if (col < 0 || col > 4 || row < 0 || row > 2 || i >= widget.tiles.length) {
      widget.onBackgroundTap?.call();
      return;
    }
    final s = AppScope.read(context);
    final w = s.wordById(widget.tiles[i]);
    if (w == null) return;
    if (s.isSentence(w.id)) {
      showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(w.en),
          content: Text(w.tr),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Tamam'),
            ),
          ],
        ),
      );
    } else {
      showWordDetails(context, w);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final ci = s.settings.tileColor;
    final slots = <(Color, Color)?>[
      for (var i = 0; i < HouseRules.tilesPerRoom; i++)
        i < widget.tiles.length ? _pairFor(widget.tiles[i], ci) : null,
    ];
    return AspectRatio(
      aspectRatio: _sceneW / _sceneH,
      child: LayoutBuilder(
        builder: (_, box) {
          final w = box.maxWidth;
          return ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: GestureDetector(
              onTapUp: (d) => _tapAt(d.localPosition, w),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_amb, _drop]),
                      builder: (_, _) => CustomPaint(
                        painter: _ScenePainter(
                          room: widget.room,
                          amb: _amb.value,
                          slots: slots,
                          dropIndex: _drop.isAnimating ? _dropIndex : null,
                          dropT: _drop.value,
                          nextSlot: widget.current &&
                                  widget.tiles.length < HouseRules.tilesPerRoom
                              ? widget.tiles.length
                              : null,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: w * 0.03,
                    bottom: w * 0.012,
                    child: AnimatedBuilder(
                      animation: _amb,
                      builder: (_, child) => Transform.translate(
                        offset: Offset(
                          0,
                          -3 * (math.sin(_amb.value * 2 * math.pi * 4)).abs(),
                        ),
                        child: child,
                      ),
                      child: Ghost.of(
                        context,
                        size: w * 0.13,
                        mood: GhostMood.happy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// Sahne ölçüleri (mantıksal birim).
const double _sceneW = 340;
const double _sceneH = 230;
const double _floorY = 170;
const double _mx = 85; // pano sol
const double _my = 24; // pano üst
const double _ts = 34; // çini boyu

class _ScenePainter extends CustomPainter {
  final int room;
  final double amb; // 0..1 döngü
  final List<(Color, Color)?> slots;
  final int? dropIndex;
  final double dropT;
  final int? nextSlot;
  _ScenePainter({
    required this.room,
    required this.amb,
    required this.slots,
    required this.dropIndex,
    required this.dropT,
    required this.nextSlot,
  });

  static const _wallColors = [
    Color(0xFFF3EAD6),
    Color(0xFFE6F0E3),
    Color(0xFFF3E3DC),
    Color(0xFFF1E6D0),
    Color(0xFFDFE9F5),
    Color(0xFFEBD9C3),
  ];

  double get _a => amb * 2 * math.pi;
  Paint _p(Color c) => Paint()..color = c;

  void _rect(Canvas c, double x, double y, double w, double h, Color col,
      [double r = 0]) {
    final rect = Rect.fromLTWH(x, y, w, h);
    if (r > 0) {
      c.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)), _p(col));
    } else {
      c.drawRect(rect, _p(col));
    }
  }

  void _glow(Canvas c, Offset o, double r, Color col, double phase) {
    final k = 0.5 + 0.5 * math.sin(_a * 2 + phase);
    c.drawCircle(o, r * (0.8 + 0.3 * k), _p(col.withValues(alpha: 0.16 + 0.1 * k)));
  }

  void _steam(Canvas c, double x, double y, {double h = 20}) {
    for (var i = 0; i < 3; i++) {
      final t = (amb * 3 + i / 3) % 1;
      final path = Path()
        ..moveTo(x + i * 6 - 6, y - t * h)
        ..quadraticBezierTo(
          x + i * 6 - 6 + 4 * math.sin(t * 6),
          y - t * h - 6,
          x + i * 6 - 6,
          y - t * h - 12,
        );
      c.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7 * (1 - t))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _plant(Canvas c, double x, double baseY) {
    _rect(c, x - 12, baseY - 22, 24, 22, const Color(0xFFC2603A), 3);
    c.save();
    c.translate(x, baseY - 22);
    c.rotate(math.sin(_a * 2) * 0.05);
    final g = [const Color(0xFF3B6D11), const Color(0xFF639922), const Color(0xFF97C459)];
    for (var i = 0; i < 3; i++) {
      c.save();
      c.rotate((i - 1) * 0.55);
      c.drawOval(Rect.fromCenter(center: const Offset(0, -16), width: 10, height: 26), _p(g[i]));
      c.restore();
    }
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / _sceneW;
    canvas.scale(k);
    // Duvar kâğıdı + zemin
    final wall = _wallColors[room % _wallColors.length];
    _rect(canvas, 0, 0, _sceneW, _floorY, wall);
    for (var x = 0.0; x < _sceneW; x += 24) {
      _rect(canvas, x, 0, 12, _floorY, Colors.black.withValues(alpha: 0.035));
    }
    _rect(canvas, 0, _floorY, _sceneW, _sceneH - _floorY,
        room == 5 ? const Color(0xFFA9835B) : const Color(0xFFB8895B));
    for (var y = _floorY + 14; y < _sceneH; y += 14) {
      _rect(canvas, 0, y, _sceneW, 1, Colors.black.withValues(alpha: 0.12));
    }
    _rect(canvas, 0, _floorY - 3, _sceneW, 5, const Color(0xFF7A4B2A));

    _behind(canvas);
    _mural(canvas);
    _front(canvas);
  }

  // ---- Çini panosu ----
  void _mural(Canvas c) {
    final frame = Rect.fromLTWH(_mx - 6, _my - 6, 5 * _ts + 12, 3 * _ts + 12);
    c.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(6)),
      _p(const Color(0xFFC99A3B)),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(frame.deflate(3), const Radius.circular(4)),
      _p(const Color(0xFFFFF8E7)),
    );
    for (var i = 0; i < 15; i++) {
      final col = i % 5, row = 2 - i ~/ 5;
      final r = Rect.fromLTWH(_mx + col * _ts, _my + row * _ts, _ts, _ts);
      final s = slots[i];
      if (s != null && i != dropIndex) {
        _tile(c, r, s);
      } else if (s == null) {
        final pulse = nextSlot == i ? 0.5 + 0.5 * math.sin(_a * 4) : 0.0;
        c.drawRRect(
          RRect.fromRectAndRadius(r.deflate(2), const Radius.circular(3)),
          _p(Colors.white.withValues(alpha: 0.35)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(r.deflate(2), const Radius.circular(3)),
          Paint()
            ..color = (nextSlot == i ? const Color(0xFFF2A71B) : const Color(0xFFB8A27A))
                .withValues(alpha: nextSlot == i ? 0.5 + 0.5 * pulse : 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = nextSlot == i ? 2 : 1,
        );
      }
    }
    // Düşen çini
    final di = dropIndex;
    if (di != null && slots[di] != null) {
      final col = di % 5, row = 2 - di ~/ 5;
      var r = Rect.fromLTWH(_mx + col * _ts, _my + row * _ts, _ts, _ts);
      final e = Curves.bounceOut.transform(dropT.clamp(0.0, 1.0));
      r = r.shift(Offset(0, -150 * (1 - e)));
      c.saveLayer(null, Paint()..color = Colors.white.withValues(alpha: math.min(1, dropT * 5)));
      _tile(c, r, slots[di]!);
      c.restore();
      if (dropT > 0.7) {
        final t = (dropT - 0.7) / 0.3;
        final ctr = Rect.fromLTWH(_mx + col * _ts, _my + row * _ts, _ts, _ts).center;
        final star = Path();
        for (var i = 0; i < 8; i++) {
          final rr = (i.isEven ? 16.0 : 5.0) * (0.6 + t);
          final ang = i * math.pi / 4;
          final pt = ctr + Offset(math.cos(ang) * rr, math.sin(ang) * rr);
          if (i == 0) {
            star.moveTo(pt.dx, pt.dy);
          } else {
            star.lineTo(pt.dx, pt.dy);
          }
        }
        star.close();
        c.drawPath(star, _p(const Color(0xFFF2A71B).withValues(alpha: 1 - t)));
      }
    }
  }

  void _tile(Canvas c, Rect r, (Color, Color) cc) {
    final rr = RRect.fromRectAndRadius(r.deflate(1.2), const Radius.circular(3));
    c.drawRRect(rr, _p(const Color(0xFFF4F7FF)));
    c.drawRRect(
      rr,
      Paint()
        ..color = cc.$1
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    final ctr = r.center;
    final star = Path();
    for (var i = 0; i < 8; i++) {
      final rad = i.isEven ? r.width * 0.34 : r.width * 0.15;
      final ang = i * math.pi / 4 - math.pi / 2;
      final pt = ctr + Offset(math.cos(ang) * rad, math.sin(ang) * rad);
      if (i == 0) {
        star.moveTo(pt.dx, pt.dy);
      } else {
        star.lineTo(pt.dx, pt.dy);
      }
    }
    star.close();
    c.drawPath(star, _p(cc.$1));
    c.drawCircle(ctr, r.width * 0.11, _p(cc.$2));
    for (final q in [
      Offset(r.left + 6, r.top + 6),
      Offset(r.right - 6, r.top + 6),
      Offset(r.left + 6, r.bottom - 6),
      Offset(r.right - 6, r.bottom - 6),
    ]) {
      c.drawCircle(q, 1.8, _p(cc.$1));
    }
  }

  // ---- Panonun arkasındaki ve yanındaki parçalar ----
  void _behind(Canvas c) {
    switch (room) {
      case 0: // Giriş
        _rect(c, 14, 28, 52, 142, const Color(0xFF8B5A2B), 3);
        _rect(c, 22, 38, 36, 52, const Color(0xFF6F4521), 2);
        _rect(c, 22, 98, 36, 60, const Color(0xFF6F4521), 2);
        c.drawCircle(const Offset(58, 104), 3, _p(const Color(0xFFF2A71B)));
        _rect(c, 272, 52, 58, 5, const Color(0xFF7A4B2A), 2);
        for (final x in [282.0, 300.0, 318.0]) {
          c.drawCircle(Offset(x, 60), 2.5, _p(const Color(0xFFF2A71B)));
        }
        c.save();
        c.translate(300, 60);
        c.rotate(math.sin(_a * 2) * 0.05);
        final coat = Path()
          ..moveTo(-10, 0)
          ..lineTo(10, 0)
          ..lineTo(13, 44)
          ..lineTo(-13, 44)
          ..close();
        c.drawPath(coat, _p(const Color(0xFFC0392B)));
        c.restore();
      case 1: // Mutfak
        _rect(c, 12, 30, 66, 44, const Color(0xFF8B5A2B), 3);
        _rect(c, 262, 30, 66, 44, const Color(0xFF8B5A2B), 3);
        for (final x in [45.0, 295.0]) {
          _rect(c, x, 32, 1.5, 40, const Color(0xFF6F4521));
        }
        for (final x in [38.0, 52.0, 288.0, 302.0]) {
          c.drawCircle(Offset(x, 70), 2, _p(const Color(0xFFF2A71B)));
        }
        for (var i = 0; i < 3; i++) {
          final x = 100.0 + i * 0;
          if (i == 0) c.drawCircle(Offset(x, 0), 0, _p(Colors.white));
        }
      case 2: // Oturma odası
        _window(c, const Rect.fromLTWH(262, 40, 56, 62), const Color(0xFF378ADD));
        _glowLamp(c, const Offset(46, 18), 0);
      case 3: // Yatak odası
        _window(c, const Rect.fromLTWH(14, 34, 56, 62), const Color(0xFF7F77DD));
      case 4: // Salon
        _chandelier(c);
        _curtain(c, const Rect.fromLTWH(8, 8, 36, 160), const Color(0xFFC0392B), 1);
        _curtain(c, const Rect.fromLTWH(296, 8, 36, 160), const Color(0xFFC0392B), -1);
      case 5: // Balkon
        _lights(c);
        _hanging(c, 36);
        _hanging(c, 304);
    }
  }

  void _window(Canvas c, Rect r, Color curtain) {
    c.drawRect(r.inflate(3), _p(const Color(0xFF8A6B3E)));
    c.drawRect(r, _p(const Color(0xFFCDE6F5)));
    c.drawCircle(r.topRight + const Offset(-14, 14), 6, _p(const Color(0xFFF9D56E)));
    c.drawRect(Rect.fromLTWH(r.left + r.width / 2 - 1, r.top, 2, r.height), _p(const Color(0xFF8A6B3E)));
    c.drawRect(Rect.fromLTWH(r.left, r.top + r.height / 2 - 1, r.width, 2), _p(const Color(0xFF8A6B3E)));
    _curtain(c, Rect.fromLTWH(r.left - 2, r.top - 2, 14, r.height + 8), curtain, 1);
    _curtain(c, Rect.fromLTWH(r.right - 12, r.top - 2, 14, r.height + 8), curtain, -1);
  }

  void _curtain(Canvas c, Rect r, Color col, int dir) {
    c.save();
    c.translate(dir > 0 ? r.left : r.right, r.top);
    c.rotate(math.sin(_a * 2 + dir) * 0.03 * dir);
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(dir * r.width, 0)
      ..lineTo(dir * (r.width - 3), r.height)
      ..lineTo(0, r.height)
      ..close();
    c.drawPath(p, _p(col));
    c.drawPath(
      p,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.1)
        ..style = PaintingStyle.stroke,
    );
    c.restore();
  }

  void _glowLamp(Canvas c, Offset top, double phase) {
    c.drawLine(Offset(top.dx, 0), top, Paint()..color = const Color(0xFF7A4B2A)..strokeWidth = 2);
    final shade = Path()
      ..moveTo(top.dx - 12, top.dy + 12)
      ..quadraticBezierTo(top.dx, top.dy - 6, top.dx + 12, top.dy + 12)
      ..close();
    c.drawPath(shade, _p(const Color(0xFFF2A71B)));
    _glow(c, top + const Offset(0, 14), 22, const Color(0xFFF2A71B), phase);
  }

  void _chandelier(Canvas c) {
    c.drawLine(const Offset(170, 0), const Offset(170, 6), Paint()..color = const Color(0xFF7A4B2A)..strokeWidth = 2);
    c.save();
    c.translate(170, 6);
    c.rotate(math.sin(_a) * 0.03);
    final arm = Paint()
      ..color = const Color(0xFFC99A3B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    c.drawPath(
      Path()
        ..moveTo(-26, 12)
        ..quadraticBezierTo(0, 24, 26, 12),
      arm,
    );
    c.drawLine(Offset.zero, const Offset(0, 14), arm);
    for (final x in [-26.0, 0.0, 26.0]) {
      final y = x == 0 ? 14.0 : 12.0;
      c.drawCircle(Offset(x, y - 2), 4, _p(const Color(0xFFFFE9A8)));
      _glow(c, Offset(x, y - 2), 14, const Color(0xFFF2A71B), x);
    }
    c.restore();
  }

  void _lights(Canvas c) {
    final path = Path()
      ..moveTo(0, 6)
      ..quadraticBezierTo(85, 30, 170, 8)
      ..quadraticBezierTo(255, 30, 340, 6);
    c.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF5F5E5A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final colors = [const Color(0xFFF2A71B), const Color(0xFFC0392B), const Color(0xFF0E9AA7), const Color(0xFFFFE9A8)];
    for (var i = 0; i < 12; i++) {
      final t = (i + 0.5) / 12;
      final x = t * 340;
      final y = 8 + 20 * math.sin(t * math.pi * 2 - math.pi / 2).abs() * 0.8 + 4;
      final on = 0.5 + 0.5 * math.sin(_a * 3 + i * 1.7);
      c.drawCircle(Offset(x, y), 3.2, _p(colors[i % 4].withValues(alpha: 0.5 + 0.5 * on)));
    }
  }

  void _hanging(Canvas c, double x) {
    c.drawLine(Offset(x, 0), Offset(x, 40), Paint()..color = const Color(0xFF7A4B2A)..strokeWidth = 1.5);
    c.save();
    c.translate(x, 40);
    c.rotate(math.sin(_a * 2 + x) * 0.06);
    _rect(c, -11, 0, 22, 16, const Color(0xFFC2603A), 3);
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(-8.0 + i * 4, 16), Offset(-12.0 + i * 6, 34 + (i % 2) * 8),
          Paint()..color = const Color(0xFF3B6D11)..strokeWidth = 2);
      c.drawCircle(Offset(-12.0 + i * 6, 34 + (i % 2) * 8), 3, _p(const Color(0xFF639922)));
    }
    c.restore();
  }

  // ---- Önde duran eşyalar ----
  void _front(Canvas c) {
    switch (room) {
      case 0: // Giriş
        _rect(c, 272, 142, 56, 6, const Color(0xFF7A4B2A), 2);
        _rect(c, 276, 148, 4, 22, const Color(0xFF7A4B2A));
        _rect(c, 320, 148, 4, 22, const Color(0xFF7A4B2A));
        c.drawOval(Rect.fromCenter(center: const Offset(290, 138), width: 20, height: 9), _p(const Color(0xFF5A3A1E)));
        c.drawOval(Rect.fromCenter(center: const Offset(314, 138), width: 20, height: 9), _p(const Color(0xFFC0392B)));
        c.drawOval(Rect.fromCenter(center: const Offset(120, 202), width: 90, height: 14), _p(const Color(0xFFD85A30)));
        c.drawOval(Rect.fromCenter(center: const Offset(120, 202), width: 64, height: 8), Paint()
          ..color = const Color(0xFFF2A71B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
      case 1: // Mutfak
        _rect(c, 12, 124, 66, 46, const Color(0xFFA0703E), 3);
        _rect(c, 10, 120, 70, 8, const Color(0xFFD2B48C), 2);
        c.drawLine(const Offset(36, 120), const Offset(36, 108), Paint()..color = const Color(0xFF888780)..strokeWidth = 3);
        c.drawLine(const Offset(36, 108), const Offset(48, 108), Paint()..color = const Color(0xFF888780)..strokeWidth = 3);
        _rect(c, 262, 124, 66, 46, const Color(0xFF888780), 3);
        _rect(c, 260, 120, 70, 8, const Color(0xFF444441), 2);
        _rect(c, 276, 104, 30, 16, const Color(0xFF5F5E5A), 3);
        _rect(c, 270, 108, 8, 3, const Color(0xFF444441));
        _steam(c, 291, 100, h: 22);
        _rect(c, 108, 150, 60, 6, const Color(0xFF7A4B2A), 2);
        _rect(c, 112, 156, 4, 14, const Color(0xFF7A4B2A));
        _rect(c, 160, 156, 4, 14, const Color(0xFF7A4B2A));
        c.drawCircle(const Offset(124, 144), 8, _p(const Color(0xFFE24B4A)));
        c.drawCircle(const Offset(142, 146), 6, _p(const Color(0xFFF2A71B)));
      case 2: // Oturma odası
        _rect(c, 20, 122, 104, 48, const Color(0xFF185FA5), 10);
        _rect(c, 26, 134, 92, 36, const Color(0xFF378ADD), 8);
        _rect(c, 34, 138, 38, 24, const Color(0xFF85B7EB), 6);
        _rect(c, 76, 138, 38, 24, const Color(0xFF85B7EB), 6);
        _rect(c, 14, 130, 14, 40, const Color(0xFF185FA5), 6);
        _rect(c, 116, 130, 14, 40, const Color(0xFF185FA5), 6);
        _rect(c, 146, 134, 4, 36, const Color(0xFF7A4B2A));
        final sh = Path()
          ..moveTo(136, 138)
          ..lineTo(160, 138)
          ..lineTo(155, 122)
          ..lineTo(141, 122)
          ..close();
        c.drawPath(sh, _p(const Color(0xFFF2A71B)));
        _glow(c, const Offset(148, 134), 24, const Color(0xFFF2A71B), 1);
        _plant(c, 300, 170);
        c.drawOval(Rect.fromCenter(center: const Offset(170, 200), width: 130, height: 16), _p(const Color(0xFFD85A30)));
      case 3: // Yatak odası
        _rect(c, 90, 128, 120, 42, const Color(0xFF7A4B2A), 4);
        _rect(c, 96, 140, 108, 26, const Color(0xFFFFFFFF), 6);
        _rect(c, 134, 140, 70, 26, const Color(0xFF378ADD), 6);
        for (var i = 0; i < 4; i++) {
          _rect(c, 146 + i * 14.0, 140, 3, 26, const Color(0xFF85B7EB));
        }
        c.drawOval(Rect.fromLTWH(100, 132, 32, 12), _p(const Color(0xFFFFFFFF)));
        c.drawOval(Rect.fromLTWH(100, 132, 32, 12), Paint()
          ..color = const Color(0xFFD3D1C7)
          ..style = PaintingStyle.stroke);
        _rect(c, 214, 140, 24, 30, const Color(0xFF7A4B2A), 3);
        final sh2 = Path()
          ..moveTo(218, 126)
          ..lineTo(234, 126)
          ..lineTo(238, 140)
          ..lineTo(214, 140)
          ..close();
        c.drawPath(sh2, _p(const Color(0xFFF2A71B)));
        _glow(c, const Offset(226, 134), 22, const Color(0xFFF2A71B), 2);
        _rect(c, 268, 36, 58, 134, const Color(0xFF8B5A2B), 4);
        _rect(c, 296, 36, 2, 134, const Color(0xFF6F4521));
        c.drawCircle(const Offset(292, 104), 2.5, _p(const Color(0xFFF2A71B)));
        c.drawCircle(const Offset(302, 104), 2.5, _p(const Color(0xFFF2A71B)));
      case 4: // Salon
        _rect(c, 80, 134, 180, 40, const Color(0xFF791F1F), 12);
        _rect(c, 88, 144, 164, 26, const Color(0xFF993C1D), 8);
        for (var i = 0; i < 3; i++) {
          _rect(c, 94 + i * 54.0, 148, 48, 20, const Color(0xFFD85A30), 6);
        }
        _rect(c, 46, 140, 30, 34, const Color(0xFF27500A), 8);
        _rect(c, 264, 140, 30, 34, const Color(0xFF27500A), 8);
        c.drawOval(Rect.fromCenter(center: const Offset(170, 204), width: 150, height: 16), _p(const Color(0xFF1D4ED8)));
        c.drawOval(Rect.fromCenter(center: const Offset(170, 204), width: 110, height: 9), Paint()
          ..color = const Color(0xFFE8F0FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
        _rect(c, 142, 178, 56, 7, const Color(0xFF7A4B2A), 2);
      case 5: // Balkon
        _rect(c, 128, 150, 84, 6, const Color(0xFF7A4B2A), 3);
        _rect(c, 168, 156, 4, 16, const Color(0xFF7A4B2A));
        for (final x in [112.0, 220.0]) {
          _rect(c, x, 138, 12, 34, const Color(0xFF5F5E5A), 3);
          _rect(c, x - 2, 160, 16, 4, const Color(0xFF444441), 2);
        }
        _rect(c, 150, 138, 9, 12, const Color(0xFFE6A27C), 2);
        _rect(c, 176, 138, 9, 12, const Color(0xFFE6A27C), 2);
        _steam(c, 154, 136, h: 14);
        _steam(c, 180, 136, h: 14);
        _plant(c, 40, 172);
        _plant(c, 300, 172);
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => true;
}
