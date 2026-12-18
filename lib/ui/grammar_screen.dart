import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/grammar_data.dart';
import '../logic/grammar_map.dart';
import '../logic/grammar_world.dart';
import 'world_screen.dart';
import '../logic/stats.dart';
import 'common.dart';
import 'games/quiz_games.dart';

/// Test sorusuna çevirir (şıkları karıştırır).
QuizQ grammarQ(GrammarQ g, math.Random r) {
  final right = g.opts.first;
  final o = [...g.opts]..shuffle(r);
  return QuizQ(g.q, o, o.indexOf(right));
}

/// Günlük dilbilgisi: konulardan günün tarihine göre 5 soru.
List<QuizQ> dailyGrammar(AppState s) {
  final r = math.Random(dayKey(s.now).hashCode);
  final all = [for (final t in grammarTopics) ...t.qs]..shuffle(r);
  return [for (final g in all.take(5)) grammarQ(g, r)];
}

/// Bir seviyeyi açar: Anla bir ders sayfasıdır, diğerleri test.
void openGrammarLevel(BuildContext context, GrammarLevel l) {
  final nav = Navigator.of(context);
  if (l.kind == LevelKind.lesson) {
    nav.push(MaterialPageRoute<void>(builder: (_) => GrammarLessonScreen(l)));
    return;
  }
  nav.push(
    MaterialPageRoute<void>(
      builder: (_) => QuizGame(
        gameKey: l.key,
        title: l.title,
        hint: 'Doğru seçeneği bul.',
        make: (s) {
          final r = math.Random();
          final pool = l.topic != null
              ? [...l.topic!.qs]
              : [for (final t in l.unit.topics) ...t.qs];
          pool.shuffle(r);
          final n = l.kind == LevelKind.quiz ? pool.length : l.max;
          return [for (final g in pool.take(n)) grammarQ(g, r)];
        },
      ),
    ),
  );
}

/// Dilbilgisi haritası: bölümler ve numaralı seviyeler.
class GrammarScreen extends StatelessWidget {
  const GrammarScreen({super.key});

  static const _xs = [-0.55, 0.0, 0.55, 0.0];

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final next = grammarLevels.where((l) => !s.hasGameBest(l.key)).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Dilbilgisi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Anlatımlar ve sorular Bi Bak için hazırlandı. Kurallar, '
              'Cambridge Dictionary ve British Council LearnEnglish '
              'dilbilgisi sayfalarına bakılarak kontrol edildi.',
              style: t.textTheme.bodySmall?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Card(
            color: t.colorScheme.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.today_rounded),
              title: const Text('Günlük dilbilgisi'),
              subtitle: const Text('Her gün 5 yeni soru'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => QuizGame(
                    gameKey: 'grammar_daily',
                    title: 'Günlük dilbilgisi',
                    hint: 'Doğru seçeneği bul.',
                    make: dailyGrammar,
                  ),
                ),
              ),
            ),
          ),
          for (final wd in grammarWorlds)
            Card(
              color: t.colorScheme.tertiaryContainer,
              child: ListTile(
                leading: const Icon(Icons.public_rounded),
                title: Text('${wd.title} evreni'),
                subtitle: Text('${wd.islands.length} ada · ${wd.blurb}'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => WorldScreen(wd)),
                ),
              ),
            ),
          for (final u in grammarUnits) ...[
            _UnitHeader(u),
            for (final l in grammarLevels.where((e) => e.unit == u))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Align(
                  alignment: Alignment(_xs[l.n % 4], 0),
                  child: _Node(l, isNext: l == next),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _UnitHeader extends StatelessWidget {
  final GrammarUnit u;
  const _UnitHeader(this.u);

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final ls = grammarLevels.where((e) => e.unit == u).toList();
    final done = ls.where((l) => s.hasGameBest(l.key)).length;
    return Container(
      margin: const EdgeInsets.only(top: 22, bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bölüm ${u.no}',
                  style: t.textTheme.labelLarge?.copyWith(
                    color: t.colorScheme.onSecondaryContainer,
                  ),
                ),
                Text(
                  u.title,
                  style: t.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: t.colorScheme.onSecondaryContainer,
                  ),
                ),
                Text(
                  'Seviye ${ls.first.n} - ${ls.last.n}',
                  style: t.textTheme.bodySmall?.copyWith(
                    color: t.colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$done / ${ls.length}',
            style: t.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: t.colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _Node extends StatelessWidget {
  final GrammarLevel l;
  final bool isNext;
  const _Node(this.l, {required this.isNext});

  int _stars(AppState s) {
    if (l.kind == LevelKind.lesson) return 0;
    final r = s.gameBest(l.key) / l.max;
    return r >= 0.9 ? 3 : (r >= 0.6 ? 2 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final done = s.hasGameBest(l.key);
    final stars = done ? _stars(s) : 0;
    final bg = done
        ? c.green
        : (isNext ? t.colorScheme.primary : t.colorScheme.surfaceContainerHighest);
    final fg = done || isNext ? Colors.white : t.colorScheme.onSurface;
    final Widget face = switch (l.kind) {
      LevelKind.boss => Icon(Icons.emoji_events_rounded, color: fg, size: 30),
      LevelKind.review => Icon(Icons.replay_rounded, color: fg, size: 28),
      _ => Text(
        '${l.n}',
        style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.w800),
      ),
    };
    return Semantics(
      button: true,
      label: 'Seviye ${l.n}, ${l.title}${done ? ', tamamlandı' : ''}',
      child: InkWell(
        borderRadius: BorderRadius.circular(40),
        onTap: () => openGrammarLevel(context, l),
        child: SizedBox(
          width: 150,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: isNext
                      ? Border.all(color: t.colorScheme.primaryContainer, width: 5)
                      : null,
                ),
                child: face,
              ),
              const SizedBox(height: 4),
              Text(
                l.kind == LevelKind.review || l.kind == LevelKind.boss
                    ? l.label
                    : '${l.label} · ${l.topic!.title}',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.bodySmall,
              ),
              if (done && l.kind != LevelKind.lesson)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 16,
                        color: i < stars ? Colors.amber : t.colorScheme.outline,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Anla seviyesi: kural ve örnekler.
class GrammarLessonScreen extends StatelessWidget {
  final GrammarLevel level;
  const GrammarLessonScreen(this.level, {super.key});

  @override
  Widget build(BuildContext context) {
    final g = level.topic!;
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(g.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Seviye ${level.n} · ${g.level}',
            style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary),
          ),
          const SizedBox(height: 8),
          Text(g.rule, style: t.textTheme.bodyLarge?.copyWith(height: 1.5)),
          const SizedBox(height: 16),
          Text(
            'Örnekler',
            style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final e in g.examples)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(e, style: t.textTheme.bodyLarge),
            ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () async {
              final s = AppScope.read(context);
              await s.gameFinished(level.key, 1);
              if (context.mounted) Navigator.of(context).pop();
            },
            icon: const Icon(Icons.check_rounded),
            label: const Text('Anladım'),
          ),
        ],
      ),
    );
  }
}

/// Ana sayfadaki Dilbilgisi kartı.
class GrammarCard extends StatelessWidget {
  const GrammarCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final done = grammarLevels.where((l) => s.hasGameBest(l.key)).length;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.spellcheck_rounded),
        title: const Text('Dilbilgisi'),
        subtitle: Text(
          '$done / ${grammarLevels.length} seviye · bölüm bölüm ilerle',
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const GrammarScreen()),
        ),
      ),
    );
  }
}
