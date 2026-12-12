import 'house_view.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/badges.dart';
import '../logic/stats.dart';
import 'common.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final st = s.stats;
    final acc = st.totalAnswers == 0
        ? 0
        : (st.totalKnow * 100 / st.totalAnswers).round();
    final week = st.lastDays(s.now, 7);
    final goal = s.settings.dailyGoal;
    final maxV = math.max(goal, week.map((e) => e.value).fold(0, math.max));
    const dayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

    return Scaffold(
      appBar: AppBar(title: const Text("Bubu'nun evi")),
      body: Readable(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            // Bubu'nun evi (ana sayfa sade kalsın diye burada)
            const HouseCard(),
            const SizedBox(height: 20),
            // Seviye
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Seviye ${st.level}',
                  style: t.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  '${st.xp} XP',
                  style: t.textTheme.titleMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: st.levelProgress,
                minHeight: 8,
                semanticsLabel: 'Sonraki seviyeye ilerleme',
              ),
            ),

            // Çalışma takvimi: çini panosu
            SectionTitle(
              'Son 15 hafta',
              trailing: _Legend(
                items: [
                  (null, 'yok'),
                  (Pigment.turquoise, 'çalıştın'),
                  (Pigment.cobalt, 'hedef tamam'),
                ],
              ),
            ),
            _Heatmap(stats: st, now: s.now, goal: goal),

            // Sayılar
            const SectionTitle('Seriler ve sayılar'),
            Card(
              child: Column(
                children: [
                  _Row(
                    Icons.local_fire_department_rounded,
                    c.bole,
                    'Günlük seri',
                    '${s.streak} gün',
                    'En iyi: ${st.bestStreak} gün',
                  ),
                  const Divider(indent: 56),
                  _Row(
                    Icons.ac_unit_rounded,
                    c.turquoise,
                    'Seri dondurucu',
                    '${st.freezes} / ${Stats.maxFreezes}',
                    'Her 7 günde bir kazanılır',
                  ),
                  const Divider(indent: 56),
                  _Row(
                    Icons.trending_up_rounded,
                    c.green,
                    'Bilme serisi',
                    '${st.knowStreak}',
                    'En iyi: ${st.bestKnowStreak} art arda',
                  ),
                  const Divider(indent: 56),
                  _Row(
                    Icons.task_alt_rounded,
                    c.cobalt,
                    'Doğruluk',
                    '%$acc',
                    '${st.totalAnswers} cevabın ${st.totalKnow} tanesi doğru',
                  ),
                  const Divider(indent: 56),
                  _Row(
                    Icons.school_outlined,
                    c.cobalt,
                    'Kelimeler',
                    '${s.learnedCount} öğrenildi',
                    '${s.learningCount} kelime öğreniliyor',
                  ),
                ],
              ),
            ),

            // Son 7 gün
            const SectionTitle('Son 7 gün'),
            SizedBox(
              height: 160,
              child: Stack(
                children: [
                  // hedef çizgisi
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 22 + 110 * goal / maxV,
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color: c.bole.withValues(alpha: .5),
                          ),
                        ),
                        Text(
                          ' hedef $goal',
                          style: t.textTheme.labelSmall?.copyWith(
                            color: c.bole,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final e in week)
                        Expanded(
                          child: Semantics(
                            label:
                                '${dayNames[DateTime.parse(e.key).weekday - 1]}: ${e.value} cevap',
                            excludeSemantics: true,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '${e.value}',
                                  style: t.textTheme.labelSmall,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  height: math.max(3, 110 * e.value / maxV),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: e.value >= goal
                                        ? c.cobalt
                                        : e.value == 0
                                        ? t.colorScheme.outlineVariant
                                        : c.turquoise,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  dayNames[DateTime.parse(e.key).weekday - 1],
                                  style: t.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Rozetler
            SectionTitle(
              'Rozetler',
              trailing: Text(
                '${st.badges.length} / ${allBadges.length}',
                style: t.textTheme.labelLarge?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, box) {
                final cols = box.maxWidth > 520 ? 4 : 3;
                const gap = 8.0;
                final w = (box.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final b in allBadges)
                      SizedBox(
                        width: w,
                        child: _BadgeTile(b, st.badges.contains(b.id)),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, value, sub;
  const _Row(this.icon, this.color, this.title, this.value, this.sub);
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      subtitle: Text(sub),
      trailing: Text(
        value,
        style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final List<(Color?, String)> items;
  const _Legend({required this.items});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Wrap(
      spacing: 10,
      children: [
        for (final (col, label) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tile(size: 12, glaze: col),
              const SizedBox(width: 4),
              Text(label, style: t.textTheme.labelSmall),
            ],
          ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final Achievement b;
  final bool on;
  const _BadgeTile(this.b, this.on);
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return Semantics(
      label: '${b.title}: ${b.desc}. ${on ? 'Kazanıldı' : 'Henüz kazanılmadı'}',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: on
              ? t.colorScheme.primaryContainer
              : t.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: on
                ? c.cobalt.withValues(alpha: .4)
                : t.colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          children: [
            Icon(
              on ? badgeIcon(b.id) : Icons.lock_outline_rounded,
              size: 28,
              color: on ? c.cobalt : t.colorScheme.outline,
            ),
            const SizedBox(height: 6),
            Text(
              b.title,
              textAlign: TextAlign.center,
              style: t.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: on
                    ? t.colorScheme.onPrimaryContainer
                    : t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              b.desc,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.labelSmall?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Çalışma takvimi: her gün bir çini karosu.
class _Heatmap extends StatelessWidget {
  final Stats stats;
  final DateTime now;
  final int goal;
  const _Heatmap({required this.stats, required this.now, required this.goal});

  @override
  Widget build(BuildContext context) {
    final c = Cini.of(context);
    const weeks = 15;
    final today = dayKey(now);
    final todayWd = DateTime.parse(today).weekday; // 1=Pzt
    final start = shiftDay(today, -((weeks - 1) * 7 + todayWd - 1));
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 3.0;
        final cell = math.min(30.0, (box.maxWidth - gap * (weeks - 1)) / weeks);
        final grid = Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var w = 0; w < weeks; w++)
              Column(
                children: [
                  for (var d = 0; d < 7; d++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: gap),
                      child: Builder(
                        builder: (_) {
                          final k = shiftDay(start, w * 7 + d);
                          if (daysBetween(today, k) > 0) {
                            return SizedBox.square(dimension: cell);
                          }
                          final v = stats.answersOn(k);
                          final frozen = stats.frozenDays.contains(k);
                          final glaze = v == 0
                              ? null
                              : v >= goal
                              ? Pigment.cobalt
                              : Pigment.turquoise;
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(cell * .14),
                              border: k == today
                                  ? Border.all(color: c.bole, width: 2)
                                  : null,
                            ),
                            child: frozen
                                ? Icon(
                                    Icons.ac_unit_rounded,
                                    size: cell * .8,
                                    color: c.turquoise,
                                  )
                                : Tile(size: cell, glaze: glaze),
                          );
                        },
                      ),
                    ),
                ],
              ),
          ],
        );
        return Semantics(
          label: 'Son 15 haftanın çalışma takvimi',
          child: ExcludeSemantics(child: grid),
        );
      },
    );
  }
}
