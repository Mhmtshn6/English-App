import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/game_words.dart';
import '../logic/stats.dart';
import 'common.dart';
import 'games/daily_word_game.dart';

/// Ana sayfadaki "Günün kelimesi" kartı: bugün oynanmadıysa davet eder,
/// oynandıysa sonucu gösterir. Dokununca oyunu açar.
class DailyWordCard extends StatelessWidget {
  const DailyWordCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final rec = GameWords.dailyRecord(s);
    final today = dayKey(s.now);
    final done = rec != null && rec.day == today && rec.state.isNotEmpty;
    final won = done && rec.state == 'won';
    final text = !done
        ? '5 harfli kelimeyi 6 hakta bul'
        : (won ? '${rec.tries}. denemede buldun' : 'Bugün olmadı, yarın yenisi var');
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const DailyWordGame()),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: done ? (won ? c.green : t.colorScheme.outline) : t.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  done ? (won ? Icons.check_rounded : Icons.close_rounded) : Icons.grid_view_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Günün kelimesi',
                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      text,
                      style: t.textTheme.bodySmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!done) const Icon(Icons.play_arrow_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
