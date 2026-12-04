import 'dart:math' as math;

import 'package:flutter/material.dart';

/// "Çini" görsel dünyası: İznik çinisi renkleri, Material 3 bileşenleri.
/// Kobalt kabuk rengi, turkuaz açığa çıkarma, mercan kırmızısı seri ve yanlış,
/// İznik yeşili ustalık. Tek süs: ince çizgili kare çini ve dört yapraklı rozet.
class Cini extends ThemeExtension<Cini> {
  final Color field; // kobalt başlık alanı
  final Color onField;
  final Color onFieldMuted;
  final Color cobalt;
  final Color turquoise;
  final Color bole; // mercan kırmızısı
  final Color green;
  final Color frit; // sırsız çini zemini
  final Color ink; // çini kontur çizgisi
  final Color unsure;
  final Color onFieldBole; // kobalt alan üstünde seri alevi
  final Color onFieldTurquoise;
  final Color onFieldWarn;
  final Color onGrade; // not düğmesi yazısı

  const Cini({
    required this.field,
    required this.onField,
    required this.onFieldMuted,
    required this.cobalt,
    required this.turquoise,
    required this.bole,
    required this.green,
    required this.frit,
    required this.ink,
    required this.unsure,
    required this.onFieldBole,
    required this.onFieldTurquoise,
    required this.onFieldWarn,
    required this.onGrade,
  });

  static const light = Cini(
    field: Color(0xFF17337C),
    onField: Color(0xFFFFFFFF),
    onFieldMuted: Color(0xFFC9D5F5),
    cobalt: Color(0xFF1C3D8F),
    turquoise: Color(0xFF0E7A7B),
    bole: Color(0xFFBF3026),
    green: Color(0xFF26734A),
    frit: Color(0xFFFFFFFF),
    ink: Color(0xFF1A2233),
    unsure: Color(0xFF9A5B00),
    onFieldBole: Color(0xFFFF9C8C),
    onFieldTurquoise: Color(0xFF9EE7E3),
    onFieldWarn: Color(0xFFFFC9C0),
    onGrade: Color(0xFFFFFFFF),
  );

  static const dark = Cini(
    field: Color(0xFF15214A),
    onField: Color(0xFFF1F4FC),
    onFieldMuted: Color(0xFFB5C2E8),
    cobalt: Color(0xFF9DB4FF),
    turquoise: Color(0xFF5CD0CB),
    bole: Color(0xFFFF8A7A),
    green: Color(0xFF6FD69A),
    frit: Color(0xFFEEF2FA),
    ink: Color(0xFF0B1020),
    unsure: Color(0xFFF2B65A),
    onFieldBole: Color(0xFFFF9C8C),
    onFieldTurquoise: Color(0xFF9EE7E3),
    onFieldWarn: Color(0xFFFFC9C0),
    onGrade: Color(0xFF0B1020),
  );

  static Cini of(BuildContext context) => Theme.of(context).extension<Cini>()!;

  @override
  Cini copyWith() => this;

  @override
  Cini lerp(Cini? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Cini(
      field: l(field, other.field),
      onField: l(onField, other.onField),
      onFieldMuted: l(onFieldMuted, other.onFieldMuted),
      cobalt: l(cobalt, other.cobalt),
      turquoise: l(turquoise, other.turquoise),
      bole: l(bole, other.bole),
      green: l(green, other.green),
      frit: l(frit, other.frit),
      ink: l(ink, other.ink),
      unsure: l(unsure, other.unsure),
      onFieldBole: l(onFieldBole, other.onFieldBole),
      onFieldTurquoise: l(onFieldTurquoise, other.onFieldTurquoise),
      onFieldWarn: l(onFieldWarn, other.onFieldWarn),
      onGrade: l(onGrade, other.onGrade),
    );
  }
}

/// Çini pigmentleri: karolar temadan bağımsızdır (gerçek çini gece de aynı renktir).
class Pigment {
  static const cobalt = Color(0xFF1F4AA8);
  static const turquoise = Color(0xFF1497A0);
  static const bole = Color(0xFFC8372D);
  static const green = Color(0xFF2E8552);
  static const ochre = Color(0xFFD08A1E);
}

/// İngilizce başlık kelimeleri için yazı (Alegreya); arayüz metni Roboto.
const kHeadwordFont = 'Alegreya';

/// Temalar bir kez kurulur, her durum değişiminde yeniden üretilmez.
final ThemeData lightTheme = buildTheme(Brightness.light);
final ThemeData darkTheme = buildTheme(Brightness.dark);

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final c = dark ? Cini.dark : Cini.light;
  final base = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1C3D8F),
    brightness: b,
  );
  final scheme = base.copyWith(
    primary: c.cobalt,
    onPrimary: dark ? const Color(0xFF0B1638) : Colors.white,
    primaryContainer: dark ? const Color(0xFF233670) : const Color(0xFFDCE4FA),
    onPrimaryContainer: dark
        ? const Color(0xFFDCE4FA)
        : const Color(0xFF0F2360),
    secondary: c.turquoise,
    onSecondary: dark ? const Color(0xFF00312F) : Colors.white,
    secondaryContainer: dark
        ? const Color(0xFF0E4746)
        : const Color(0xFFD3F0EE),
    onSecondaryContainer: dark
        ? const Color(0xFFC8F3F0)
        : const Color(0xFF00403F),
    tertiary: c.bole,
    onTertiary: dark ? const Color(0xFF4A0700) : Colors.white,
    error: c.bole,
    onError: dark ? const Color(0xFF4A0700) : Colors.white,
    surface: dark ? const Color(0xFF0D1324) : const Color(0xFFF3F5F9),
    onSurface: dark ? const Color(0xFFE7ECF7) : const Color(0xFF151C2B),
    onSurfaceVariant: dark ? const Color(0xFFB2BCD3) : const Color(0xFF4A5468),
    surfaceContainerLowest: dark ? const Color(0xFF0A0F1D) : Colors.white,
    surfaceContainerLow: dark
        ? const Color(0xFF121A2E)
        : const Color(0xFFFBFCFE),
    surfaceContainer: dark ? const Color(0xFF162036) : Colors.white,
    surfaceContainerHigh: dark
        ? const Color(0xFF1C2742)
        : const Color(0xFFE9EDF5),
    surfaceContainerHighest: dark
        ? const Color(0xFF243150)
        : const Color(0xFFDDE3EE),
    outline: dark ? const Color(0xFF5B6684) : const Color(0xFF8A94A8),
    outlineVariant: dark ? const Color(0xFF2C3756) : const Color(0xFFD3D9E5),
  );

  final text = Typography.material2021(platform: TargetPlatform.android)
      .englishLike
      .merge(
        dark
            ? Typography.material2021().white
            : Typography.material2021().black,
      )
      .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
    extensions: [c],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: text.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF111A2D) : Colors.white,
      indicatorColor: scheme.primaryContainer,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelMedium?.copyWith(
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: dark ? const Color(0xFF111A2D) : Colors.white,
      indicatorColor: scheme.primaryContainer,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainer,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: scheme.primary,
      selectionColor: c.turquoise.withValues(alpha: .3),
      selectionHandleColor: scheme.primary,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(scheme.outline.withValues(alpha: .5)),
      radius: const Radius.circular(4),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Hareket azaltma tercihi (erişilebilirlik).
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Tek bir çini karosu. [glaze] null ise sırsız (boş) karo.
class Tile extends StatelessWidget {
  final double size;
  final Color? glaze;
  final Color? accent;
  final Color? ground;
  final Color? outline;
  const Tile({
    super.key,
    required this.size,
    this.glaze,
    this.accent,
    this.ground,
    this.outline,
  });

  @override
  Widget build(BuildContext context) {
    final c = Cini.of(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _TilePainter(
        glaze: glaze,
        accent: accent ?? Pigment.bole,
        ground: ground ?? c.frit,
        outline: outline ?? c.ink.withValues(alpha: .55),
      ),
    );
  }
}

class _TilePainter extends CustomPainter {
  final Color? glaze;
  final Color accent, ground, outline;
  _TilePainter({
    required this.glaze,
    required this.accent,
    required this.ground,
    required this.outline,
  });

  @override
  void paint(Canvas canvas, Size s) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & s,
      Radius.circular(s.width * .12),
    );
    final g = glaze;
    if (g == null) {
      canvas.drawRRect(
        r.deflate(.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = outline,
      );
      return;
    }
    canvas.drawRRect(r, Paint()..color = ground);
    final w = s.width;
    final cx = w / 2;
    if (w >= 14) {
      // köşelerde çeyrek daireler: karolar yan yana gelince yeni rozet oluşur
      final corner = Paint()..color = g.withValues(alpha: .55);
      canvas.save();
      canvas.clipRRect(r);
      for (final o in [Offset.zero, Offset(w, 0), Offset(0, w), Offset(w, w)]) {
        canvas.drawCircle(o, w * .2, corner);
      }
      // dört yaprak
      final petal = Paint()..color = g;
      for (var i = 0; i < 4; i++) {
        canvas.save();
        canvas.translate(cx, cx);
        canvas.rotate(i * math.pi / 2);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -w * .2),
            width: w * .2,
            height: w * .3,
          ),
          petal,
        );
        canvas.restore();
      }
      canvas.restore();
      canvas.drawCircle(Offset(cx, cx), w * .085, Paint()..color = accent);
    } else {
      canvas.drawRRect(r.deflate(w * .22), Paint()..color = g);
    }
    canvas.drawRRect(
      r.deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = outline,
    );
  }

  @override
  bool shouldRepaint(_TilePainter o) =>
      o.glaze != glaze ||
      o.accent != accent ||
      o.ground != ground ||
      o.outline != outline;
}

/// Günlük hedef panosu: her cevap bir karoyu sırlar.
class TilePanel extends StatelessWidget {
  final int total;
  final int filled;
  final bool onField;
  const TilePanel({
    super.key,
    required this.total,
    required this.filled,
    this.onField = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = Cini.of(context);
    final cols = total <= 20 ? 10 : 12;
    return Semantics(
      label: 'Günlük hedef: $total cevaptan $filled tamam',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            const gap = 4.0;
            final size = math.min(
              34.0,
              (box.maxWidth - gap * (cols - 1)) / cols,
            );
            final animate = !reduceMotion(context);
            return SizedBox(
              width: cols * size + (cols - 1) * gap,
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < total; i++)
                    _GlazeIn(
                      key: ValueKey('t$i${i < filled}'),
                      animate: animate && i == filled - 1,
                      child: Tile(
                        size: size,
                        glaze: i < filled
                            ? (((i ~/ cols) + i) % 2 == 0
                                  ? Pigment.cobalt
                                  : Pigment.turquoise)
                            : null,
                        outline: onField
                            ? (i < filled
                                  ? c.ink.withValues(alpha: .4)
                                  : c.onFieldMuted.withValues(alpha: .55))
                            : null,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Yeni sırlanan karonun tek seferlik "fırından çıkış" hareketi.
class _GlazeIn extends StatelessWidget {
  final bool animate;
  final Widget child;
  const _GlazeIn({super.key, required this.animate, required this.child});
  @override
  Widget build(BuildContext context) {
    if (!animate) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutExpo,
      builder: (_, v, ch) => Transform.scale(
        scale: .6 + .4 * v,
        child: Opacity(opacity: .3 + .7 * v, child: ch),
      ),
      child: child,
    );
  }
}

/// Seviyeye göre karo rengi (renk tek başına bilgi taşımaz, yanında hep etiket var).
Color levelColor(BuildContext context, String lvl) {
  final c = Cini.of(context);
  return switch (lvl) {
    'A1' || 'A2' => c.green,
    'B1' || 'B2' => c.cobalt,
    'C1' => c.bole,
    'YDS' || 'IELTS' => c.turquoise,
    _ => Theme.of(context).colorScheme.onSurfaceVariant,
  };
}
