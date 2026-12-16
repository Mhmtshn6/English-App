import 'package:flutter/material.dart';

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
                        builder: (_, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 10,
                        ),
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
  required VoidCallback onAgain,
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      icon: Ghost.of(
        c,
        size: 80,
        mood: record ? GhostMood.party : GhostMood.happy,
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(
        [if (record) 'Yeni rekor!', ?line].join('\n'),
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(c);
            Navigator.pop(context);
          },
          child: const Text('Oyunlar'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(c);
            onAgain();
          },
          child: const Text('Tekrar'),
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
  const OptionTile({
    super.key,
    required this.text,
    required this.onTap,
    this.color,
    this.selected = false,
    this.english = false,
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
                color: color ??
                    (selected
                        ? t.colorScheme.primary
                        : t.colorScheme.outlineVariant),
                width: color != null || selected ? 2.5 : 1,
              ),
            ),
            child: Row(
              children: [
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
