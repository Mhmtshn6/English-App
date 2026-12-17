import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/grammar_data.dart';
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

/// Dilbilgisi bölümü: konu listesi.
class GrammarScreen extends StatelessWidget {
  const GrammarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final levels = <String>[];
    for (final g in grammarTopics) {
      if (!levels.contains(g.level)) levels.add(g.level);
    }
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
          for (final lv in levels) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
              child: Text(
                lv,
                style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            for (final g in grammarTopics.where((e) => e.level == lv))
              Card(
                child: ListTile(
                  leading: Icon(
                    s.hasGameBest('g_${g.id}')
                        ? Icons.check_circle_rounded
                        : Icons.menu_book_outlined,
                    color: s.hasGameBest('g_${g.id}') ? c.green : null,
                  ),
                  title: Text(g.title),
                  subtitle: Text(
                    s.hasGameBest('g_${g.id}')
                        ? 'En iyi: ${s.gameBest('g_${g.id}')} / ${g.qs.length}'
                        : 'Henüz çalışmadın',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GrammarTopicScreen(g),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class GrammarTopicScreen extends StatelessWidget {
  final GrammarTopic g;
  const GrammarTopicScreen(this.g, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(g.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(g.level, style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
          const SizedBox(height: 8),
          Text(g.rule, style: t.textTheme.bodyLarge?.copyWith(height: 1.5)),
          const SizedBox(height: 16),
          Text('Örnekler', style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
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
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => QuizGame(
                  gameKey: 'g_${g.id}',
                  title: g.title,
                  hint: 'Doğru seçeneği bul.',
                  make: (s) {
                    final r = math.Random();
                    return [for (final q in g.qs) grammarQ(q, r)]..shuffle(r);
                  },
                ),
              ),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Alıştırmaya başla'),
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
    final done = grammarTopics.where((g) => s.hasGameBest('g_${g.id}')).length;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.spellcheck_rounded),
        title: const Text('Dilbilgisi'),
        subtitle: Text('$done / ${grammarTopics.length} konu · kısa ders ve alıştırma'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const GrammarScreen()),
        ),
      ),
    );
  }
}
