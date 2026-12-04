import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/themes.dart';

export '../logic/themes.dart' show AppPalette;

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

  /// Seçili renk temasına göre (bkz. [AppPalette]) ve açık/koyu moda göre.
  /// Doğru / yanlış / emin değilim renkleri her temada aynıdır.
  factory Cini.forPalette(AppPalette p, Brightness b) {
    final t = _tones[p]!;
    final dark = b == Brightness.dark;
    return Cini(
      field: dark ? t.fieldDark : t.field,
      onField: dark ? const Color(0xFFF1F4FC) : const Color(0xFFFFFFFF),
      onFieldMuted: dark ? t.onFieldMutedDark : t.onFieldMuted,
      cobalt: dark ? t.primaryDark : t.primary,
      turquoise: dark ? t.secondaryDark : t.secondary,
      bole: dark ? const Color(0xFFFF8A7A) : const Color(0xFFBF3026),
      green: dark ? const Color(0xFF6FD69A) : const Color(0xFF26734A),
      frit: dark ? const Color(0xFFEEF2FA) : const Color(0xFFFFFFFF),
      ink: dark ? const Color(0xFF0B1020) : const Color(0xFF1A2233),
      unsure: dark ? const Color(0xFFF2B65A) : const Color(0xFF9A5B00),
      onFieldBole: const Color(0xFFFF9C8C),
      onFieldTurquoise: const Color(0xFF9EE7E3),
      onFieldWarn: const Color(0xFFFFC9C0),
      onGrade: dark ? const Color(0xFF0B1020) : const Color(0xFFFFFFFF),
    );
  }

  static final light = Cini.forPalette(AppPalette.lacivert, Brightness.light);
  static final dark = Cini.forPalette(AppPalette.lacivert, Brightness.dark);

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

/// Bir temanın renk tonları (açık ve koyu mod).
class _Tones {
  final Color field, fieldDark, onFieldMuted, onFieldMutedDark;
  final Color primary, primaryDark, onPrimaryDark;
  final Color pContainer, pContainerDark, onPContainer, onPContainerDark;
  final Color secondary, secondaryDark;
  const _Tones({
    required this.field,
    required this.fieldDark,
    required this.onFieldMuted,
    required this.onFieldMutedDark,
    required this.primary,
    required this.primaryDark,
    required this.onPrimaryDark,
    required this.pContainer,
    required this.pContainerDark,
    required this.onPContainer,
    required this.onPContainerDark,
    required this.secondary,
    required this.secondaryDark,
  });
}

const _tones = <AppPalette, _Tones>{
  AppPalette.lacivert: _Tones(
    field: Color(0xFF17337C),
    fieldDark: Color(0xFF15214A),
    onFieldMuted: Color(0xFFC9D5F5),
    onFieldMutedDark: Color(0xFFB5C2E8),
    primary: Color(0xFF1C3D8F),
    primaryDark: Color(0xFF9DB4FF),
    onPrimaryDark: Color(0xFF0B1638),
    pContainer: Color(0xFFDCE4FA),
    pContainerDark: Color(0xFF233670),
    onPContainer: Color(0xFF0F2360),
    onPContainerDark: Color(0xFFDCE4FA),
    secondary: Color(0xFF0E7A7B),
    secondaryDark: Color(0xFF5CD0CB),
  ),
  AppPalette.turkuaz: _Tones(
    field: Color(0xFF0B5257),
    fieldDark: Color(0xFF0E3236),
    onFieldMuted: Color(0xFFBFE6E4),
    onFieldMutedDark: Color(0xFFA9D6D3),
    primary: Color(0xFF0E6F73),
    primaryDark: Color(0xFF6FD3CF),
    onPrimaryDark: Color(0xFF00302F),
    pContainer: Color(0xFFD2EFEE),
    pContainerDark: Color(0xFF15474A),
    onPContainer: Color(0xFF003A3D),
    onPContainerDark: Color(0xFFCDEFED),
    secondary: Color(0xFF1C3D8F),
    secondaryDark: Color(0xFF9DB4FF),
  ),
  AppPalette.zumrut: _Tones(
    field: Color(0xFF1D5A3A),
    fieldDark: Color(0xFF143323),
    onFieldMuted: Color(0xFFC5E3D0),
    onFieldMutedDark: Color(0xFFB2D4BE),
    primary: Color(0xFF23683F),
    primaryDark: Color(0xFF7FD3A0),
    onPrimaryDark: Color(0xFF06301A),
    pContainer: Color(0xFFD5EEDD),
    pContainerDark: Color(0xFF1C4A31),
    onPContainer: Color(0xFF0B3A20),
    onPContainerDark: Color(0xFFD3EEDC),
    secondary: Color(0xFF8A5E0E),
    secondaryDark: Color(0xFFE6B45C),
  ),
  AppPalette.nar: _Tones(
    field: Color(0xFF7A1A33),
    fieldDark: Color(0xFF3E1220),
    onFieldMuted: Color(0xFFF2C4CF),
    onFieldMutedDark: Color(0xFFE3B3BF),
    primary: Color(0xFF9C2442),
    primaryDark: Color(0xFFFF9AB0),
    onPrimaryDark: Color(0xFF4A0A1C),
    pContainer: Color(0xFFF8DCE3),
    pContainerDark: Color(0xFF5A1C2E),
    onPContainer: Color(0xFF5A0F24),
    onPContainerDark: Color(0xFFF8DCE3),
    secondary: Color(0xFF1C3D8F),
    secondaryDark: Color(0xFF9DB4FF),
  ),
  AppPalette.lale: _Tones(
    field: Color(0xFF4A2A6E),
    fieldDark: Color(0xFF2A1A40),
    onFieldMuted: Color(0xFFDACCF0),
    onFieldMutedDark: Color(0xFFC9B8E2),
    primary: Color(0xFF5E3A8A),
    primaryDark: Color(0xFFC9AEF2),
    onPrimaryDark: Color(0xFF241040),
    pContainer: Color(0xFFE8DEF8),
    pContainerDark: Color(0xFF3E2A5E),
    onPContainer: Color(0xFF2E1452),
    onPContainerDark: Color(0xFFE8DEF8),
    secondary: Color(0xFFA83F68),
    secondaryDark: Color(0xFFF29CBC),
  ),
  AppPalette.gece: _Tones(
    field: Color(0xFF1A1A20),
    fieldDark: Color(0xFF16161C),
    onFieldMuted: Color(0xFFD9CFB4),
    onFieldMutedDark: Color(0xFFCFC4A6),
    primary: Color(0xFF7A5A12),
    primaryDark: Color(0xFFE3C06A),
    onPrimaryDark: Color(0xFF2A1E00),
    pContainer: Color(0xFFF1E7CC),
    pContainerDark: Color(0xFF3A321C),
    onPContainer: Color(0xFF3A2A05),
    onPContainerDark: Color(0xFFF1E7CC),
    secondary: Color(0xFF0E7A7B),
    secondaryDark: Color(0xFF5CD0CB),
  ),
};

/// Temalar bir kez kurulur, her durum değişiminde yeniden üretilmez.
final _themes = <(AppPalette, Brightness), ThemeData>{};
ThemeData themeFor(AppPalette p, Brightness b) =>
    _themes.putIfAbsent((p, b), () => buildTheme(b, p));

ThemeData buildTheme(Brightness b, [AppPalette p = AppPalette.lacivert]) {
  final dark = b == Brightness.dark;
  final t = _tones[p]!;
  final c = Cini.forPalette(p, b);
  // Yüzeyler: nötr zemine temanın rengi çok az karışır.
  Color mix(Color base, double a) =>
      Color.lerp(base, dark ? t.fieldDark : t.field, a)!;
  const darkBase = Color(0xFF09090C);
  const lightBase = Color(0xFFF4F4F6);
  final sec = dark ? t.secondaryDark : t.secondary;
  final base = ColorScheme.fromSeed(seedColor: t.primary, brightness: b);
  final scheme = base.copyWith(
    primary: c.cobalt,
    onPrimary: dark ? t.onPrimaryDark : Colors.white,
    primaryContainer: dark ? t.pContainerDark : t.pContainer,
    onPrimaryContainer: dark ? t.onPContainerDark : t.onPContainer,
    secondary: sec,
    onSecondary: dark ? Color.lerp(sec, Colors.black, .8)! : Colors.white,
    secondaryContainer: dark
        ? Color.lerp(sec, Colors.black, .68)!
        : Color.lerp(sec, Colors.white, .85)!,
    onSecondaryContainer: dark
        ? Color.lerp(sec, Colors.white, .75)!
        : Color.lerp(sec, Colors.black, .55)!,
    tertiary: c.bole,
    onTertiary: dark ? const Color(0xFF4A0700) : Colors.white,
    error: c.bole,
    onError: dark ? const Color(0xFF4A0700) : Colors.white,
    surface: dark ? mix(darkBase, .45) : mix(lightBase, .03),
    onSurface: dark ? const Color(0xFFE9EBF2) : const Color(0xFF16181F),
    onSurfaceVariant: dark ? const Color(0xFFB6BAC8) : const Color(0xFF4C5161),
    surfaceContainerLowest: dark ? mix(darkBase, .3) : Colors.white,
    surfaceContainerLow: dark ? mix(darkBase, .55) : mix(Colors.white, .015),
    surfaceContainer: dark ? mix(darkBase, .65) : Colors.white,
    surfaceContainerHigh: dark ? mix(darkBase, .8) : mix(lightBase, .07),
    surfaceContainerHighest: dark ? mix(darkBase, .95) : mix(lightBase, .13),
    outline: dark ? const Color(0xFF656978) : const Color(0xFF8D92A2),
    outlineVariant: dark
        ? mix(const Color(0xFF26272E), .4)
        : mix(const Color(0xFFD6D8E0), .08),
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
      backgroundColor: dark ? mix(darkBase, .58) : Colors.white,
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
      backgroundColor: dark ? mix(darkBase, .58) : Colors.white,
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
