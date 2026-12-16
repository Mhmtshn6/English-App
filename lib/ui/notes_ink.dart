import 'package:flutter/material.dart';

import 'ink_images.dart';

import '../services/notes_store.dart';

/// Çizim kâğıdı türleri ve çizgilerin boyanması (not içi önizleme ve tam ekran
/// çizim aynı kodu kullanır). Sayfa genişliği her zaman 400 birimdir.
const paperNames = ['Beyaz', 'Krem', 'Kareli', 'Çizgili', 'Koyu'];

Color paperColor(int p) => switch (p) {
  1 || 2 || 3 => const Color(0xFFFBF6E9),
  4 => const Color(0xFF1E1F26),
  _ => Colors.white,
};

void paintPaper(Canvas canvas, Size size, double scale, int paper) {
  canvas.drawRect(Offset.zero & size, Paint()..color = paperColor(paper));
  final line = Paint()
    ..color = const Color(0xFF9AA3B5).withValues(alpha: .35)
    ..strokeWidth = 1;
  if (paper == 2) {
    for (var x = 24.0; x < 400; x += 24) {
      canvas.drawLine(Offset(x * scale, 0), Offset(x * scale, size.height), line);
    }
    for (var y = 24.0; y * scale < size.height; y += 24) {
      canvas.drawLine(Offset(0, y * scale), Offset(size.width, y * scale), line);
    }
  } else if (paper == 3) {
    for (var y = 32.0; y * scale < size.height; y += 32) {
      canvas.drawLine(Offset(0, y * scale), Offset(size.width, y * scale), line);
    }
  }
}

void paintStrokes(Canvas canvas, List<NoteStroke> strokes, double scale) {
  for (final s in strokes) {
    final n = s.count;
    if (n == 0) continue;
    final base = s.width * scale * (s.highlighter ? 2.8 : 1);
    final color = switch (s.kind) {
      1 => Color(s.color).withValues(alpha: .38),
      2 => Color(s.color).withValues(alpha: .72),
      _ => Color(s.color),
    };
    if (n == 1) {
      canvas.drawCircle(
        Offset(s.pts[0] * scale, s.pts[1] * scale),
        base / 2,
        Paint()..color = color,
      );
      continue;
    }
    final paint = Paint()
      ..color = color
      ..strokeCap = s.highlighter ? StrokeCap.square : StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    if (s.kind == 3 || s.variable) {
      // Fırça ve basınca duyarlı kalem: parça parça, kalınlık hıza ve basınca
      // göre değişir (hızlı çizgi ince, yavaş çizgi kalın).
      var speedW = 1.0;
      for (var i = 1; i < n; i++) {
        final a = i - 1;
        var w =
            base * (0.35 + 0.9 * (s.pts[a * 3 + 2] + s.pts[i * 3 + 2]) / 2);
        if (s.kind == 3) {
          final dx = s.pts[i * 3] - s.pts[a * 3];
          final dy = s.pts[i * 3 + 1] - s.pts[a * 3 + 1];
          final d = (dx * dx + dy * dy);
          final target = 1.35 - (d > 64 ? 0.9 : d / 64 * 0.9);
          speedW = speedW * 0.8 + target * 0.2;
          w = base * speedW;
        }
        canvas.drawLine(
          Offset(s.pts[a * 3] * scale, s.pts[a * 3 + 1] * scale),
          Offset(s.pts[i * 3] * scale, s.pts[i * 3 + 1] * scale),
          paint..strokeWidth = w,
        );
      }
      continue;
    }
    paint.strokeWidth = s.kind == 2 ? base * 0.85 : base;
    final path = Path()..moveTo(s.pts[0] * scale, s.pts[1] * scale);
    // Orta noktalardan yumuşatma: elle çizilen çizgi pürüzsüz görünür.
    for (var i = 1; i < n - 1; i++) {
      final x = s.pts[i * 3] * scale, y = s.pts[i * 3 + 1] * scale;
      final nx = s.pts[(i + 1) * 3] * scale;
      final ny = s.pts[(i + 1) * 3 + 1] * scale;
      path.quadraticBezierTo(x, y, (x + nx) / 2, (y + ny) / 2);
    }
    path.lineTo(s.pts[(n - 1) * 3] * scale, s.pts[(n - 1) * 3 + 1] * scale);
    canvas.drawPath(path, paint);
    if (s.kind == 2) {
      // Kurşun kalem dokusu: ince, hafif kaymış ikinci çizgi.
      canvas.drawPath(
        path.shift(Offset(0.5 * scale, 0.4 * scale)),
        paint
          ..strokeWidth = base * 0.45
          ..color = color.withValues(alpha: .35),
      );
    }
  }
}

/// Çizim sayfasındaki resimler (çizgilerin ve yazıların altında kalır).
void paintImages(Canvas canvas, List<InkImage> images, double scale) {
  for (final im in images) {
    final src = InkImageCache.instance.peek(im.imageId);
    final dst = Rect.fromLTWH(im.x * scale, im.y * scale, im.w * scale, im.h * scale);
    if (src == null) {
      canvas.drawRect(dst, Paint()..color = const Color(0xFFE5E7EB));
      continue;
    }
    canvas.drawImageRect(
      src,
      Rect.fromLTWH(0, 0, src.width.toDouble(), src.height.toDouble()),
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }
}

/// Çizime yerleştirilen yazıların boyanması.
TextPainter inkTextPainter(InkText t, double scale) => TextPainter(
  text: TextSpan(
    text: t.text,
    style: TextStyle(
      color: Color(t.color),
      fontSize: t.size * scale,
      height: 1.2,
      fontWeight: FontWeight.w600,
    ),
  ),
  textDirection: TextDirection.ltr,
)..layout(maxWidth: (400 - t.x - 8).clamp(40, 400) * scale);

void paintTexts(Canvas canvas, List<InkText> texts, double scale) {
  for (final t in texts) {
    inkTextPainter(t, scale).paint(canvas, Offset(t.x * scale, t.y * scale));
  }
}

class InkPainter extends CustomPainter {
  final List<NoteStroke> strokes;
  final List<InkText> texts;
  final List<InkImage> images;
  final double scale;
  final int paper;

  /// Verilirse sayfa sınırlarına soluk çizgi çekilir.
  final double? pageH;

  // Seçim (taşıma/kopyalama): seçili öğeler (dx, dy) kadar kaydırılı çizilir.
  final Set<NoteStroke> selStrokes;
  final Set<InkText> selTexts;
  final Set<InkImage> selImages;
  final Offset selDelta;
  final Rect? selRect;
  final List<Offset>? lasso;

  /// Silgi imleci (sayfa birimlerinde merkez ve yarıçap).
  final Offset? cursor;
  final double cursorR;

  InkPainter(
    this.strokes,
    this.texts,
    this.scale,
    this.paper, {
    this.images = const [],
    this.pageH,
    this.selStrokes = const {},
    this.selTexts = const {},
    this.selImages = const {},
    this.selDelta = Offset.zero,
    this.selRect,
    this.lasso,
    this.cursor,
    this.cursorR = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    paintPaper(canvas, size, scale, paper);
    final ph = pageH;
    if (ph != null) {
      final sep = Paint()
        ..color = const Color(0xFF9AA3B5).withValues(alpha: .55)
        ..strokeWidth = 1.5;
      for (var y = ph; y * scale < size.height - 1; y += ph) {
        for (var x = 0.0; x < size.width; x += 14) {
          canvas.drawLine(Offset(x, y * scale), Offset(x + 7, y * scale), sep);
        }
      }
    }
    final hasSel =
        selStrokes.isNotEmpty || selTexts.isNotEmpty || selImages.isNotEmpty;
    if (!hasSel) {
      paintImages(canvas, images, scale);
      paintStrokes(canvas, strokes, scale);
      paintTexts(canvas, texts, scale);
    } else {
      paintImages(canvas, [
        for (final i in images)
          if (!selImages.contains(i)) i,
      ], scale);
      paintStrokes(canvas, [
        for (final s in strokes)
          if (!selStrokes.contains(s)) s,
      ], scale);
      paintTexts(canvas, [
        for (final t in texts)
          if (!selTexts.contains(t)) t,
      ], scale);
      canvas.save();
      canvas.translate(selDelta.dx * scale, selDelta.dy * scale);
      paintImages(canvas, [
        for (final i in images)
          if (selImages.contains(i)) i,
      ], scale);
      paintStrokes(canvas, [
        for (final s in strokes)
          if (selStrokes.contains(s)) s,
      ], scale);
      paintTexts(canvas, [
        for (final t in texts)
          if (selTexts.contains(t)) t,
      ], scale);
      final r = selRect;
      if (r != null) {
        final box = Rect.fromLTRB(
          r.left * scale,
          r.top * scale,
          r.right * scale,
          r.bottom * scale,
        );
        canvas.drawRect(
          box,
          Paint()..color = const Color(0xFF3B82F6).withValues(alpha: .08),
        );
        _dashedRect(canvas, box, const Color(0xFF3B82F6));
        if (selImages.length == 1 && selStrokes.isEmpty && selTexts.isEmpty) {
          canvas.drawCircle(box.bottomRight, 9, Paint()..color = Colors.white);
          canvas.drawCircle(
            box.bottomRight,
            9,
            Paint()
              ..color = const Color(0xFF3B82F6)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5,
          );
        }
      }
      canvas.restore();
    }
    final l = lasso;
    if (l != null && l.length > 1) {
      final path = Path()..moveTo(l.first.dx * scale, l.first.dy * scale);
      for (final p in l.skip(1)) {
        path.lineTo(p.dx * scale, p.dy * scale);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF3B82F6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawLine(
        Offset(l.last.dx * scale, l.last.dy * scale),
        Offset(l.first.dx * scale, l.first.dy * scale),
        Paint()
          ..color = const Color(0xFF3B82F6).withValues(alpha: .5)
          ..strokeWidth = 1.2,
      );
    }
    final c = cursor;
    if (c != null) {
      canvas.drawCircle(
        Offset(c.dx * scale, c.dy * scale),
        cursorR * scale,
        Paint()
          ..color = const Color(0xFF64748B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  void _dashedRect(Canvas canvas, Rect r, Color color) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    void dash(Offset a, Offset b) {
      final d = (b - a);
      final len = d.distance;
      if (len == 0) return;
      final dir = d / len;
      for (var t = 0.0; t < len; t += 12) {
        final e = (t + 6) < len ? t + 6 : len;
        canvas.drawLine(a + dir * t, a + dir * e, p);
      }
    }

    dash(r.topLeft, r.topRight);
    dash(r.topRight, r.bottomRight);
    dash(r.bottomRight, r.bottomLeft);
    dash(r.bottomLeft, r.topLeft);
  }

  @override
  bool shouldRepaint(InkPainter old) => true;
}

/// Not içinde çizimin ilk sayfasının küçük, dokunulamaz görünümü.
class DrawPreview extends StatefulWidget {
  final NoteBlock block;
  const DrawPreview(this.block, {super.key});

  @override
  State<DrawPreview> createState() => _DrawPreviewState();
}

class _DrawPreviewState extends State<DrawPreview> {
  @override
  void initState() {
    super.initState();
    InkImageCache.instance.addListener(_changed);
  }

  @override
  void dispose() {
    InkImageCache.instance.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: LayoutBuilder(
      builder: (_, box) => CustomPaint(
        painter: InkPainter(
          widget.block.strokes,
          widget.block.texts,
          box.maxWidth / 400,
          widget.block.paper,
          images: widget.block.images,
        ),
      ),
    ),
  );
}
