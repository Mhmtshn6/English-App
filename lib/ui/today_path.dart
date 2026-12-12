import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/journey.dart';
import 'common.dart';
import 'journey_screen.dart';
import 'quick_screen.dart';
import 'task_screen.dart';

/// Ana sayfanın tek ana kartı: bugünün yolu. Üç adım (şehir, görev, çalışma),
/// altında sıradaki adım için tek büyük düğme. Yeni biri "ne yapayım?" diye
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              allDone ? 'Bugünün yolu tamam!' : 'Bugünün yolu',
              style: t.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < steps.length; i++)
              _StepRow(step: steps[i], highlight: i == next, c: c),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: allDone
                  ? () => _push(context, const QuickRoundScreen())
                  : steps[next].onTap,
              icon: Icon(
                allDone ? Icons.bolt_rounded : Icons.play_arrow_rounded,
              ),
              label: Text(
                allDone ? 'Bir tur daha: Hızlı tur' : steps[next].label,
              ),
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

class _StepRow extends StatelessWidget {
  final _Step step;
  final bool highlight;
  final Cini c;
  const _StepRow({
    required this.step,
    required this.highlight,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: step.onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: highlight
              ? t.colorScheme.primaryContainer.withValues(alpha: 0.45)
              : null,
          border: highlight
              ? Border.all(color: t.colorScheme.primary, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              step.done ? Icons.check_circle_rounded : step.icon,
              color: step.done ? c.green : t.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: t.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      decoration: step.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    step.sub,
                    style: t.textTheme.bodySmall?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
