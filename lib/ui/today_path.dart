import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/game_words.dart';
import '../logic/journey.dart';
import '../logic/stats.dart';
import 'common.dart';
import 'games/daily_word_game.dart';
import 'journey_screen.dart';
import 'quick_screen.dart';
import 'task_screen.dart';

/// Ana sayfanın tek ana kartı: sıradaki iş (şehir, görev) için tek büyük
/// düğme, altında öteki iş küçük satır olarak. Yeni biri "ne yapayım?" diye
/// düşünmez, $ghostName'nun söylediğini yapar.
class TodayPathCard extends StatelessWidget {
  /// Üçüncü adım (kelime çalışma). Çalışacak kelime yoksa null.
  final VoidCallback? onStudy;
  final String studyLabel;
  const TodayPathCard({super.key, this.onStudy, this.studyLabel = 'Başla'});

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final task = s.todayTask;
    final goal = s.settings.dailyGoal;
    final today = s.todayCount;
    final plate = s.journeyPlate;
    final word = GameWords.dailyRecord(s);
    final wordDone =
        word != null && word.day == dayKey(s.now) && word.state.isNotEmpty;

    final steps = <_Step>[
      _Step(
        icon: Icons.map_rounded,
        title: s.journeyComplete
            ? 'Türkiye turu tamam'
            : 'Bugünün şehri: ${plateText(plate)} ${cityName(plate)}',
        sub: s.journeyTodayDone
            ? 'Geçildi ✓'
            : '${s.journeyQuizCount} kelimeyi bil, şehri geç${s.journeyHardToday ? ' · zor şehir 💪' : ''}',
        done: s.journeyTodayDone || s.journeyComplete,
        label: 'Şehri geç',
        onTap: () => _push(context, const JourneyScreen()),
      ),
      _Step(
        icon: Icons.flag_circle_outlined,
        title: 'Günün görevi',
        sub: '${task.doneCount} / ${task.ids.length} çini',
        done: task.complete,
        label: 'Göreve başla',
        onTap: () => _push(context, const TaskScreen()),
      ),
      if (onStudy != null)
        _Step(
          icon: Icons.auto_awesome_rounded,
          title: 'Kelime çalış',
          sub: 'Bugün $today / $goal cevap',
          done: today >= goal,
          label: studyLabel,
          onTap: onStudy!,
        ),
    ];
    final next = steps.indexWhere((e) => !e.done);
    final allDone = next < 0;

    final step = allDone ? null : steps[next];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  step?.icon ?? Icons.check_circle_rounded,
                  size: 32,
                  color: step == null ? c.green : t.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step?.title ?? 'Bugünün yolu tamam!',
                        style: t.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        step?.sub ?? 'İstersen bir tur daha yap.',
                        style: t.textTheme.bodyMedium?.copyWith(
                          color: t.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed:
                  step?.onTap ??
                  () => _push(context, const QuickRoundScreen()),
              icon: Icon(
                allDone ? Icons.bolt_rounded : Icons.play_arrow_rounded,
              ),
              label: Text(step?.label ?? 'Hızlı tur'),
            ),
            const SizedBox(height: 4),
            // Öteki işler de görünsün: tek satır, dokununca açılır.
            for (final other in steps)
              if (other != step)
                _Row(
                  other.done ? Icons.check_circle_rounded : other.icon,
                  other.done ? c.green : null,
                  other.title,
                  other.sub,
                  other.onTap,
                ),
            _Row(
              wordDone ? Icons.check_circle_rounded : Icons.grid_view_rounded,
              wordDone && word.state == 'won' ? c.green : null,
              'Günün kelimesi',
              !wordDone
                  ? '5 harf, 6 hak'
                  : (word.state == 'won' ? 'Buldun ✓' : 'Yarın yenisi'),
              () => _push(context, const DailyWordGame()),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step {
  final IconData icon;
  final String title;
  final String sub;
  final bool done;
  final String label;
  final VoidCallback onTap;
  const _Step({
    required this.icon,
    required this.title,
    required this.sub,
    required this.done,
    required this.label,
    required this.onTap,
  });
}

class _Row extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final String title, info;
  final VoidCallback onTap;
  const _Row(this.icon, this.color, this.title, this.info, this.onTap);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final muted = t.colorScheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Icon(icon, size: 22, color: color ?? muted),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: t.textTheme.titleSmall)),
            const SizedBox(width: 8),
            Text(info, style: t.textTheme.bodySmall?.copyWith(color: muted)),
            Icon(Icons.chevron_right_rounded, size: 20, color: muted),
          ],
        ),
      ),
    );
  }
}
