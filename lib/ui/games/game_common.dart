import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../logic/companion.dart';
import '../common.dart';
import '../ghost.dart';

/// Oyun ekranı çerçevesi: başlık, sağ üstte skor/süre, isteğe bağlı ilerleme
/// çubuğu ve Bubu'nun tepki balonu.
class GameShell extends StatelessWidget {
  final String title;
  final String? trailing;
  final Widget child;

  /// 0..1: tur ilerlemesi (verilirse çubuk gösterilir).
  final double? progress;

  /// Bubu'nun söylediği kısa söz (boşsa gösterilmez) ve ruh hali.
  final String? say;
  final GhostMood mood;

  const GameShell({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.progress,
    this.say,
    this.mood = GhostMood.idle,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: t.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    trailing!,
                    style: t.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: t.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              children: [
                if (progress != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: progress!.clamp(0.0, 1.0)),
                        duration: const Duration(milliseconds: 350),
                        builder: (_, v, _) =>
                            LinearProgressIndicator(value: v, minHeight: 10),
                      ),
                    ),
                  ),
                if (say != null && say!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: GhostSays(say!, size: 46, mood: mood),
                  ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Doğru cevapta söylenen kısa övgüler.
const _praise = ['Harika!', 'Bildin!', 'Süper!', 'Aferin!', 'Tam isabet!'];
String praise() =>
    _praise[DateTime.now().microsecondsSinceEpoch % _praise.length];

/// Oyun bitince: sonuç penceresi (Oyunlar'a dön / Tekrar).
Future<void> showGameEnd(
  BuildContext context, {
  required String title,
  String? line,
  bool record = false,
  VoidCallback? onAgain,
  VoidCallback? onRevive,
  String backLabel = 'Oyunlar',
}) async {
  final st = AppScope.read(context);
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      icon: Center(
        heightFactor: 1,
        child: Ghost.of(
          c,
          size: 80,
          mood: record ? GhostMood.party : GhostMood.happy,
        ),
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(
        [if (record) 'Yeni rekor!', ?line].join('\n'),
        textAlign: TextAlign.center,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      actions: [
        SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onRevive != null && st.jokerLeft('revive') > 0) ...[
                FilledButton.tonalIcon(
                  onPressed: () async {
                    if (!await st.useJoker('revive')) return;
                    if (c.mounted) Navigator.pop(c);
                    onRevive();
                  },
                  icon: const Icon(Icons.favorite_rounded, size: 18),
                  label: Text('Devam et (${st.jokerLeft('revive')})'),
                ),
                const SizedBox(height: 8),
              ],
              if (onAgain != null)
                FilledButton(
                  onPressed: () {
                    Navigator.pop(c);
                    onAgain();
                  },
                  child: const Text('Tekrar'),
                ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () {
                  Navigator.pop(c);
                  Navigator.pop(context);
                },
                child: Text(backLabel),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Oyun kartlarında kullanılan seçenek düğmesi: yuvarlak, renkli, cevapta
/// doğru ve yanlış simgesi gösterir.
class OptionTile extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final Color? color;
  final bool selected;
  final bool english;

  /// Şıkkın başındaki harf (A, B, C).
  final String? letter;
  const OptionTile({
    super.key,
    required this.text,
    required this.onTap,
    this.color,
    this.selected = false,
    this.english = false,
    this.letter,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final good = color == c.green;
    final bad = color == c.bole;
    return AnimatedScale(
      scale: selected ? 1.03 : 1,
      duration: const Duration(milliseconds: 160),
      child: Material(
        color: color != null
            ? color!.withValues(alpha: .22)
            : (selected
                  ? t.colorScheme.primaryContainer
                  : t.colorScheme.surfaceContainerHigh),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    color ??
                    (selected
                        ? t.colorScheme.primary
                        : t.colorScheme.outlineVariant),
                width: color != null || selected ? 2.5 : 1,
              ),
            ),
            child: Row(
              children: [
                if (letter != null) ...[
                  ExcludeSemantics(
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color ?? t.colorScheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        letter!,
                        style: TextStyle(
                          color: color != null
                              ? Colors.white
                              : t.colorScheme.onPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    text,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: english
                        ? headword(
                            context,
                            size: 22,
                            color: t.colorScheme.onSurface,
                          )
                        : t.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                  ),
                ),
                if (good || bad)
                  Icon(
                    good ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: color,
                    size: 22,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tek sayı gösterimi: 12,3 sn.
String sec(int tenths) => '${(tenths / 10).toStringAsFixed(1)} sn';

/// "Bilmesem de" mesajları için kısa ad.
String get gameGhost => ghostName;

/// Hareketli oyunlarda üstte: Bubu'nun sorduğu soru ve kalan canlar.
class ArcadeBar extends StatelessWidget {
  final String prompt;
  final int lives;
  const ArcadeBar({super.key, required this.prompt, required this.lives});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: t.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                prompt,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: t.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: t.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Icon(
                  i < lives
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: i < lives
                      ? const Color(0xFFE24B4A)
                      : t.colorScheme.outline,
                  size: 24,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Bir kareden diğerine geçen süre (saniye), çok büyük sıçramalar kırpılır.
double frameDt(Duration now, Duration last) {
  final d = (now - last).inMicroseconds / 1e6;
  return d.clamp(0.0, 0.05);
}

/// Yazıyı verilen noktaya ortalayarak boyar. Yazı [maxWidth]'e sığmazsa
/// punto küçültülür (taşma olmaz), en az 9 punto.
void paintCentered(
  Canvas canvas,
  String text,
  Offset center,
  TextStyle style, {
  double maxWidth = 200,
}) {
  var st = style;
  TextPainter tp = TextPainter(
    text: TextSpan(text: text, style: st),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  if (tp.width > maxWidth) {
    final size = ((st.fontSize ?? 14) * maxWidth / tp.width * 0.93).clamp(
      9.0,
      200.0,
    );
    st = st.copyWith(fontSize: size);
    tp = TextPainter(
      text: TextSpan(text: text, style: st),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
  }
  tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
}

/// Verilen yazının (verilen punto ve ağırlıkla) genişliği.
double textWidth(String text, TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  return tp.width;
}

/// Joker düğmesi: kalan hakkı rozet olarak gösterir. Hak bitince bilgi verir
/// (ileride burada ödüllü reklam teklif edilecek).
class JokerButton extends StatelessWidget {
  final String kind;
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onUse;
  const JokerButton({
    super.key,
    required this.kind,
    required this.icon,
    required this.label,
    required this.onUse,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final left = s.jokerLeft(kind);
    final t = Theme.of(context);
    return Opacity(
      opacity: enabled ? 1 : .45,
      child: Material(
        color: t.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: !enabled
              ? null
              : () async {
                  if (left <= 0) {
                    final ok = await s.grantJokerByAd(kind);
                    if (ok) return onUse();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Bugünkü hakkın bitti, yarın yenilenir. (Reklamla ek hak yakında)',
                          ),
                        ),
                      );
                    return;
                  }
                  onUse();
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: t.colorScheme.onSecondaryContainer),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: t.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: left > 0
                        ? t.colorScheme.primary
                        : t.colorScheme.outline,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    left > 0 ? '$left' : '▶',
                    style: TextStyle(
                      color: t.colorScheme.onPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
