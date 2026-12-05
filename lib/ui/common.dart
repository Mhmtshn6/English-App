import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/confusables.dart';
import '../logic/srs.dart';
import '../logic/stats.dart';
import '../models/settings.dart';
import '../models/word.dart';
import '../services/speech.dart';
import 'theme.dart';

export 'theme.dart';

/// Seviye etiketi: küçük bir karo + ad. Renk tek başına anlam taşımaz.
class LevelChip extends StatelessWidget {
  final String lvl;
  const LevelChip(this.lvl, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final col = levelColor(context, lvl);
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 3, 8, 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: col.withValues(alpha: .45)),
        color: col.withValues(alpha: .08),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: col,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            AppSettings.levelName(lvl),
            style: t.textTheme.labelMedium?.copyWith(
              color: col,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class SpeakButton extends StatelessWidget {
  final String text;
  final Color? color;
  const SpeakButton(this.text, {super.key, this.color});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    if (!s.settings.tts) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Dinle',
      color: color,
      icon: const Icon(Icons.volume_up_rounded),
      onPressed: () => Speech.say(text, online: s.settings.online),
    );
  }
}

/// Başlık kelime stili (İngilizce kelime).
TextStyle headword(BuildContext context, {double size = 40, Color? color}) =>
    TextStyle(
      fontFamily: kHeadwordFont,
      fontSize: size,
      height: 1.1,
      fontWeight: FontWeight.w700,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );

/// Çini bordürlü kelime kartı çerçevesi (çift çizgi).
class TileFrame extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticsHint;
  const TileFrame({
    super.key,
    required this.child,
    this.onTap,
    this.semanticsHint,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final rule = c.cobalt.withValues(alpha: .4);
    return Material(
      color: t.colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: rule, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Semantics(hint: semanticsHint, child: child),
            // bordürün tek süsü: köşelerde küçük çini karoları
            for (final a in const [
              Alignment.topLeft,
              Alignment.topRight,
              Alignment.bottomLeft,
              Alignment.bottomRight,
            ])
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    alignment: a,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: ExcludeSemantics(
                        child: Tile(size: 14, glaze: Pigment.cobalt),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kelimenin ön/arka yüzü. Açılınca yerleşim kaymaz: anlam alanı hep ayrılmıştır.
class WordFace extends StatelessWidget {
  final Word word;
  final bool revealed;
  const WordFace({super.key, required this.word, required this.revealed});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final motion = !reduceMotion(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LevelChip(word.lvl),
            if (word.posLabel.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                word.posLabel,
                style: t.textTheme.labelLarge?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                word.en,
                textAlign: TextAlign.center,
                style: headword(context, size: 44),
              ),
            ),
            SpeakButton(word.en),
          ],
        ),
        const SizedBox(height: 20),
        AnimatedCrossFade(
          duration: motion ? const Duration(milliseconds: 260) : Duration.zero,
          sizeCurve: Curves.easeOutExpo,
          crossFadeState: revealed
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  color: t.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 6),
                Text(
                  'Anlamını görmek için dokun',
                  style: t.textTheme.bodyLarge?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          secondChild: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                Container(width: 40, height: 3, color: c.turquoise),
                const SizedBox(height: 14),
                Text(
                  word.tr,
                  textAlign: TextAlign.center,
                  style: t.textTheme.headlineSmall?.copyWith(
                    color: c.turquoise,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (word.ex.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    word.ex,
                    textAlign: TextAlign.center,
                    style: t.textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                  if (word.exTr.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        word.exTr,
                        textAlign: TextAlign.center,
                        style: t.textTheme.bodyMedium?.copyWith(
                          color: t.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bilmiyorum / Emin değilim / Biliyorum
class GradeButtons extends StatelessWidget {
  final void Function(Grade g) onGrade;
  const GradeButtons({super.key, required this.onGrade});

  @override
  Widget build(BuildContext context) {
    final c = Cini.of(context);
    final fg = c.onGrade;
    final label = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w700, color: fg);
    Widget b(Grade g, String text, IconData icon, Color col) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: col,
            foregroundColor: fg,
            minimumSize: const Size(0, 64),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          ),
          onPressed: () => onGrade(g),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22),
              const SizedBox(height: 2),
              Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: label,
              ),
            ],
          ),
        ),
      ),
    );
    return Row(
      children: [
        b(Grade.dontKnow, 'Bilmiyorum', Icons.close_rounded, c.bole),
        b(Grade.unsure, 'Emin değilim', Icons.help_outline_rounded, c.unsure),
        b(Grade.know, 'Biliyorum', Icons.check_rounded, c.green),
      ],
    );
  }
}

IconData badgeIcon(String id) => switch (id) {
  'first' => Icons.spa_outlined,
  'goal1' => Icons.flag_outlined,
  'streak3' => Icons.local_fire_department_outlined,
  'streak7' => Icons.bolt_outlined,
  'streak30' => Icons.emoji_events_outlined,
  'streak100' => Icons.workspace_premium_outlined,
  'know10' => Icons.trending_up_rounded,
  'know50' => Icons.rocket_launch_outlined,
  'learn25' => Icons.menu_book_outlined,
  'learn100' => Icons.auto_stories_outlined,
  'ans500' => Icons.forum_outlined,
  'custom' => Icons.edit_note_rounded,
  'lvl5' => Icons.star_outline_rounded,
  _ => Icons.military_tech_outlined,
};

/// Cevap sonrası olayları (hedef, rozet, seviye) gösterir.
void showEvents(BuildContext context, List<StatEvent> events) {
  final s = AppScope.read(context);
  final msgs = <(IconData, String)>[
    for (final e in events)
      switch (e) {
        StatEvent.goalMet => (Icons.flag_rounded, 'Günlük hedef tamam, +50 XP'),
        StatEvent.freezeUsed => (
          Icons.ac_unit_rounded,
          'Seri dondurucu kullanıldı, serin korundu',
        ),
        StatEvent.freezeEarned => (
          Icons.ac_unit_rounded,
          'Yeni seri dondurucu kazandın',
        ),
        StatEvent.newBestStreak => (
          Icons.local_fire_department_rounded,
          'Yeni rekor: ${s.streak} gün',
        ),
        StatEvent.levelUp => (
          Icons.star_rounded,
          'Seviye atladın: ${s.stats.level}',
        ),
      },
    for (final b in s.freshBadges)
      (badgeIcon(b.id), 'Rozet kazandın: ${b.title}'),
  ];
  s.freshBadges.clear();
  if (msgs.isEmpty) return;
  showToast(context, msgs.map((m) => m.$2).join('\n'), icon: msgs.first.$1);
}

/// Kısa bildirim: Material floating SnackBar. Alt kenardan yukarıda durur,
/// böylece çalışma ekranındaki cevap düğmelerini kapatmaz.
void showToast(
  BuildContext context,
  String text, {
  IconData icon = Icons.info_outline_rounded,
}) {
  final m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  final t = Theme.of(context);
  m
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 104),
        duration: const Duration(milliseconds: 2800),
        content: Row(
          children: [
            Icon(icon, color: t.colorScheme.onInverseSurface),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
}

/// Bölüm başlığı (kicker değil: kendi başına başlık).
class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 24, 0, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Geniş ekranlarda içeriği okunur genişlikte ortalar.
class Readable extends StatelessWidget {
  final Widget child;
  final double max;
  const Readable({super.key, required this.child, this.max = 640});
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: max),
      child: child,
    ),
  );
}

/// Sık karıştırılan bir çiftte yanlış yapılınca Bubu'nun ipucu.
/// Çiftin iki kelimesi de "Zorlandıklarım"a eklenmiş olur.
void showConfusionTip(BuildContext context, Confusion? c) {
  if (c == null) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 8),
      showCloseIcon: true,
      content: Text(
        'Bubu: "${c.a}" ile "${c.b}" çok karıştırılır. ${c.tip} '
        'İkisini de Zorlandıklarım listene ekledim.',
      ),
    ),
  );
}
