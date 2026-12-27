import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/game_words.dart';
import '../logic/stats.dart';
import 'common.dart';
import 'ghost.dart';
import 'games/balloon_game.dart';
import 'games/city_riddle_game.dart';
import 'games/daily_word_game.dart';
import 'games/fly_game.dart';
import 'games/hunt_game.dart';
import 'games/listen_game.dart';
import 'games/match_game.dart';
import 'games/memory_game.dart';
import 'games/puzzle_game.dart';
import 'games/room_screen.dart';
import 'games/rain_game.dart';
import 'games/run_game.dart';
import 'games/scramble_game.dart';
import 'games/quiz_games.dart';
import 'grammar_screen.dart';
import 'games/sentence_game.dart';
import 'games/tower_game.dart';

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
        'puzzle',
        Icons.grid_on_rounded,
        'Kelime bulmaca',
        'İlk harften kelimeyi bul, tek ya da iki kişi.',
        () => const PuzzleGame(),
        (s) => rec('puzzle', (v) => '$v puan'),
      ),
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
      _GameInfo(
        'sentence',
        Icons.short_text_rounded,
        'Cümle kur',
        'Karışık kelimelerden cümleyi sırala.',
        () => const SentenceGame(),
        (s) => rec('sentence', (v) => '$v / 6'),
      ),
      _GameInfo(
        'fill',
        Icons.edit_note_rounded,
        'Boşluk doldur',
        'Cümledeki eksik kelimeyi seç.',
        () => QuizGame(
          gameKey: 'fill',
          title: 'Boşluk doldur',
          hint: 'Eksik kelimeyi seç.',
          make: fillQuiz,
        ),
        (s) => rec('fill', (v) => '$v / 10'),
      ),
      _GameInfo(
        'opposite',
        Icons.swap_horiz_rounded,
        'Zıtını bul',
        'Kelimenin zıt anlamlısını seç.',
        () => QuizGame(
          gameKey: 'opposite',
          title: 'Zıtını bul',
          hint: 'Zıt anlamlısı hangisi?',
          make: oppositeQuiz,
        ),
        (s) => rec('opposite', (v) => '$v / 10'),
      ),
      _GameInfo(
        'emoji',
        Icons.emoji_emotions_outlined,
        'Resimli tahmin',
        'Resme bak, İngilizcesini bul.',
        () => QuizGame(
          gameKey: 'emoji',
          title: 'Resimli tahmin',
          hint: 'Resmin İngilizcesi ne?',
          make: emojiQuiz,
        ),
        (s) => rec('emoji', (v) => '$v / 10'),
      ),
      _GameInfo(
        'speed',
        Icons.timer_outlined,
        'Hız turu',
        '60 saniyede kaç kelime bilirsin?',
        () => QuizGame(
          gameKey: 'speed',
          title: 'Hız turu',
          hint: 'Hızlı ol!',
          mode: QuizMode.speed,
          make: (s) => meaningQuiz(s, 80),
        ),
        (s) => rec('speed', (v) => '$v kelime'),
      ),
      _GameInfo(
        'grammar_daily',
        Icons.spellcheck_rounded,
        'Günlük dilbilgisi',
        'Her gün 5 yeni dilbilgisi sorusu.',
        () => QuizGame(
          gameKey: 'grammar_daily',
          title: 'Günlük dilbilgisi',
          hint: 'Doğru seçeneği bul.',
          make: dailyGrammar,
        ),
        (s) => rec('grammar_daily', (v) => '$v / 5'),
      ),
      _GameInfo(
        'duel',
        Icons.people_alt_rounded,
        'Düello',
        'Telefonu arkadaşınla paylaş, sırayla cevaplayın.',
        () => QuizGame(
          gameKey: 'duel',
          title: 'Düello',
          hint: 'Sıra sende!',
          mode: QuizMode.duel,
          make: (s) => meaningQuiz(s, 10),
        ),
        (s) => '2 kişilik',
      ),
    ];
    final arcade = <_GameInfo>[
      _GameInfo(
        'balloon',
        Icons.bubble_chart_rounded,
        'Balon patlat',
        'Doğru kelimeli balonu patlat.',
        () => const BalloonGame(),
        (s) => rec('balloon', (v) => '$v balon'),
      ),
      _GameInfo(
        'rain',
        Icons.water_drop_outlined,
        'Kelime yağmuru',
        'Sepetle doğru kelimeyi yakala.',
        () => const RainGame(),
        (s) => rec('rain', (v) => '$v kelime'),
      ),
      _GameInfo(
        'run',
        Icons.directions_run_rounded,
        'Kelime koşusu',
        'Doğru kapının şeridine geç.',
        () => const RunGame(),
        (s) => rec('run', (v) => '$v kapı'),
      ),
      _GameInfo(
        'fly',
        Icons.flight_rounded,
        'Uçan Bubu',
        'Doğru açıklıktan uç.',
        () => const FlyGame(),
        (s) => rec('fly', (v) => '$v kapı'),
      ),
      _GameInfo(
        'tower',
        Icons.apartment_rounded,
        'Kule yap',
        'Bildikçe çini kule yükselir.',
        () => const TowerGame(),
        (s) => rec('tower', (v) => '$v sn'),
      ),
      _GameInfo(
        'hunt',
        Icons.search_rounded,
        'Kelime avı',
        'Tabloda saklı kelimeleri bul.',
        () => const HuntGame(),
        (s) => rec('hunt', (v) => '$v sn'),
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

    Widget gridOf(List<_GameInfo> list, int off) =>
GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              // Dar telefonda ve büyük yazıda kartlar uzar, yazı taşmaz.
              childAspectRatio:
                  (MediaQuery.sizeOf(context).width < 400 ? .84 : 1.02) /
                  MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4),
              children: [
                for (final (i, g) in list.indexed)
                  Material(
                    color: accents[(i + off) % accents.length].withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _open(context, g.build()),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accents[(i + off) % accents.length].withValues(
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
                                color: accents[(i + off) % accents.length],
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(g.icon, size: 26, color: Colors.white),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Flexible(
                                    child: Text(
                                      g.desc,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.textTheme.bodySmall,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    g.record(s),
                                    maxLines: 1,
                                    style: t.textTheme.labelSmall?.copyWith(
                                      color: t.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Text(
        text,
        style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );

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
            const SizedBox(height: 10),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Arkadaşınla kapış',
                      style: t.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'İki telefonda Kelime bulmaca: biri oda kurar, öteki '
                      'numarayla katılır.',
                      style: t.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              _open(context, const RoomScreen(host: true)),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Oda kur'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _open(context, const RoomScreen(host: false)),
                          icon: const Icon(Icons.login_rounded, size: 18),
                          label: const Text('Odaya katıl'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            heading('Sakin oyunlar'),
            gridOf(games, 0),
            heading('Hareketli oyunlar'),
            gridOf(arcade, games.length),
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
