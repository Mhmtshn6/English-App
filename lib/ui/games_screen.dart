import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/game_words.dart';
import '../logic/stats.dart';
import 'common.dart';
import 'ghost.dart';
import 'games/city_riddle_game.dart';
import 'games/daily_word_game.dart';
import 'games/listen_game.dart';
import 'games/match_game.dart';
import 'games/memory_game.dart';
import 'games/scramble_game.dart';

class _GameInfo {
  final String key;
  final IconData icon;
  final String name;
  final String desc;
  final Widget Function() build;

  /// Rekor metni: kaç (birim) ve küçük mü iyi.
  final String Function(AppState s) record;
  const _GameInfo(
    this.key,
    this.icon,
    this.name,
    this.desc,
    this.build,
    this.record,
  );
}

/// Oyunlar sekmesi: bugünün oyunu ve diğer kelime oyunları.
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  void _open(BuildContext context, Widget page) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);

    String rec(String key, String Function(int) fmt) =>
        s.hasGameBest(key) ? 'Rekor: ${fmt(s.gameBest(key))}' : 'Henüz oynamadın';

    final games = <_GameInfo>[
      _GameInfo(
        'match',
        Icons.compare_arrows_rounded,
        'Kelime eşleştirme',
        'Kelime ve anlamını eşle, süreyi yen.',
        () => const MatchGame(),
        (s) => rec('match', (v) => '${(v / 10).toStringAsFixed(1)} sn'),
      ),
      _GameInfo(
        'memory',
        Icons.style_outlined,
        'Hafıza kartları',
        'Kartları çevir, çiftleri bul.',
        () => const MemoryGame(),
        (s) => rec('memory', (v) => '$v hamle'),
      ),
      _GameInfo(
        'scramble',
        Icons.abc_rounded,
        'Harfleri diz',
        'Karışık harflerden kelimeyi kur.',
        () => const ScrambleGame(),
        (s) => rec('scramble', (v) => '$v kelime'),
      ),
      _GameInfo(
        'listen',
        Icons.hearing_rounded,
        'Dinle ve yakala',
        'Duyduğun kelimeyi seç.',
        () => const ListenGame(),
        (s) => rec('listen', (v) => '$v / 10'),
      ),
      _GameInfo(
        'city',
        Icons.map_outlined,
        'Şehir bilmecesi',
        'İngilizce ipucundan şehri bil.',
        () => const CityRiddleGame(),
        (s) => rec('city', (v) => '$v / 8'),
      ),
    ];

    // Günün kelimesi durumu
    final accents = [
      c.cobalt,
      c.turquoise,
      c.bole,
      const Color(0xFF7F77DD),
      const Color(0xFF3B6D11),
    ];
    final dr = GameWords.dailyRecord(s);
    final today = dayKey(s.now);
    final dailyDone = dr != null && dr.day == today && dr.state.isNotEmpty;
    final dailyWon = dailyDone && dr.state == 'won';

    return Scaffold(
      appBar: AppBar(title: const Text('Oyunlar')),
      body: Readable(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Material(
              color: c.field,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _open(context, const DailyWordGame()),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Row(
                    children: [
                      Ghost.of(
                        context,
                        size: 68,
                        mood: dailyDone ? GhostMood.party : GhostMood.happy,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GÜNÜN KELİMESİ',
                              style: t.textTheme.labelSmall?.copyWith(
                                color: c.onFieldBole,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dailyDone
                                  ? (dailyWon
                                        ? 'Bildin! ${dr.tries} / 6'
                                        : 'Bu sefer olmadı')
                                  : '5 harf, 6 hak',
                              style: t.textTheme.titleLarge?.copyWith(
                                color: c.onField,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dailyDone
                                  ? 'Yarın yeni kelime gelir. İstersen pratik yap.'
                                  : 'Her gün yeni bir kelime. Bakalım kaç hakta bulacaksın?',
                              style: t.textTheme.bodySmall?.copyWith(
                                color: c.onField.withValues(alpha: .8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        dailyDone
                            ? Icons.check_circle_rounded
                            : Icons.play_circle_fill_rounded,
                        size: 36,
                        color: dailyDone ? c.onFieldTurquoise : c.onFieldBole,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.02,
              children: [
                for (final (i, g) in games.indexed)
                  Material(
                    color: accents[i % accents.length].withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _open(context, g.build()),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accents[i % accents.length].withValues(
                              alpha: .45,
                            ),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: accents[i % accents.length],
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(g.icon, size: 26, color: Colors.white),
                            ),
                            const Spacer(),
                            Text(
                              g.name,
                              style: t.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              g.desc,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: t.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              g.record(s),
                              style: t.textTheme.labelSmall?.copyWith(
                                color: t.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.rocket_launch_outlined, color: t.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Yakında: balon patlat, kelime yağmuru, kelime koşusu, uçan Bubu, kule yap ve kelime avı.',
                        style: t.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Oyundaki cevaplar günlük hedefine sayılır. Bilemediğin kelimeler Zorlandıklarım\'a eklenir.',
              textAlign: TextAlign.center,
              style: t.textTheme.bodySmall?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
