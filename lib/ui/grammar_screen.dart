import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/grammar_data.dart';
import '../logic/grammar_map.dart';
import '../logic/grammar_world.dart';
import 'world_screen.dart';
import '../logic/stats.dart';
import 'common.dart';
import 'games/quiz_games.dart';
import 'ghost.dart';
import 'island_art.dart';
import 'island_game.dart';
import 'island_screen.dart';
import 'lives.dart';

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
        livesGame: true,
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

/// Dilbilgisinin dışarıdan görünüşü: gökyüzünde evren ve bölüm adaları.
class GrammarScreen extends StatefulWidget {
  const GrammarScreen({super.key});
  @override
  State<GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends State<GrammarScreen> {
  static const _gap = 190.0;
  static const _top = 100.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _welcome());
  }

  /// Ekran buğulanır, Bubu aşağıdan uçarak gelir ve kalınan yeri söyler.
  Future<void> _welcome() async {
    if (!mounted) return;
    final s = AppScope.read(context);
    if (s.grammarLives == 0) return;
    GrammarWorld? world;
    var at = 0;
    for (final w in grammarWorlds) {
      for (var i = 0; i < w.islands.length; i++) {
        if (world == null && !islandDone(s, w, i)) {
          world = w;
          at = i;
        }
      }
    }
    if (world == null) return;
    final w = world;
    final still = MediaQuery.of(context).disableAnimations;
    final go = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Kapat',
      barrierColor: Colors.black38,
      transitionDuration: Duration(milliseconds: still ? 0 : 750),
      transitionBuilder: (c, a, _, child) {
        final fly = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8 * a.value, sigmaY: 8 * a.value),
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(fly),
            child: child,
          ),
        );
      },
      pageBuilder: (c, _, _) {
        final t = Theme.of(c);
        return SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Ghost.of(c, size: 140, mood: GhostMood.party),
                    const SizedBox(height: 12),
                    Material(
                      color: t.colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text(
                              'Dilbilgisi evrenine hoş geldin!',
                              textAlign: TextAlign.center,
                              style: t.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              at == 0
                                  ? '${w.title} evreninde ilk adan: ${w.islands[at].name}. Başlayalım mı?'
                                  : '${w.title} evreninde ${w.islands[at].name} adasında kalmıştın. Devam edelim mi?',
                              textAlign: TextAlign.center,
                              style: t.textTheme.bodyLarge?.copyWith(
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () => Navigator.pop(c, true),
                              child: Text(
                                at == 0 ? 'Başlayalım' : 'Devam edelim',
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(c, false),
                              child: const Text('Haritaya bak'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (go != true || !mounted) return;
    final nav = Navigator.of(context);
    nav.push(MaterialPageRoute<void>(builder: (_) => WorldScreen(w)));
    nav.push(MaterialPageRoute<void>(builder: (_) => IslandScreen(w, at)));
  }

  /// Evrenler sırayla açılır: öncekinin son sınavı geçilmiş olmalı.
  void _openWorld(GrammarWorld w) {
    final s = AppScope.read(context);
    final i = grammarWorlds.indexOf(w);
    if (i > 0) {
      final prev = grammarWorlds[i - 1];
      if (!islandDone(s, prev, prev.islands.length - 1)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Önce ${prev.title} evrenini bitir.')),
          );
        return;
      }
    }
    _push(WorldScreen(w));
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final appBar = AppBar(
      title: const Text('Dilbilgisi'),
      actions: const [LivesBadge()],
    );
    if (s.grammarLives == 0) {
      return Scaffold(appBar: appBar, body: const LivesRest());
    }
    final nodes = <_Place>[
      for (final w in grammarWorlds)
        _Place(
          '${w.title} evreni',
          '${[for (var i = 0; i < w.islands.length; i++) i].where((i) => islandDone(s, w, i)).length} / ${w.islands.length} ada',
          finale: true,
          () => _openWorld(w),
        ),
      _Place(
        'Günlük dilbilgisi',
        'Her gün 5 soru',
        variant: 5,
        () => _push(
          QuizGame(
            gameKey: 'grammar_daily',
            title: 'Günlük dilbilgisi',
            hint: 'Doğru seçeneği bul.',
            make: dailyGrammar,
            livesGame: true,
          ),
        ),
      ),
      for (final u in grammarUnits)
        _Place(
          u.title,
          '${grammarLevels.where((l) => l.unit == u && s.hasGameBest(l.key)).length} / ${grammarLevels.where((l) => l.unit == u).length} seviye',
          variant: u.no,
          done: grammarLevels
              .where((l) => l.unit == u)
              .every((l) => s.hasGameBest(l.key)),
          () => _push(GrammarUnitScreen(u)),
        ),
    ];
    final t = Theme.of(context);
    return Scaffold(
      appBar: appBar,
      body: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, box) {
            final wd = box.maxWidth;
            Offset center(int i) => Offset(
              i == 0 ? wd * .5 : wd * (i.isOdd ? .3 : .7),
              _top + i * _gap,
            );
            return Container(
              width: wd,
              height: _top + nodes.length * _gap + 100,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF14285F),
                    Color(0xFF1C3D8F),
                    Color(0xFF3F8FC4),
                  ],
                  stops: [0, .5, 1],
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: SkyPainter())),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: PathPainter([
                        for (var i = 0; i < nodes.length; i++) center(i),
                      ], 0),
                    ),
                  ),
                  for (var i = 0; i < nodes.length; i++)
                    Positioned(
                      left: center(i).dx - 90,
                      top: center(i).dy - 70,
                      width: 180,
                      child: Semantics(
                        button: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: nodes[i].open,
                          child: Column(
                            children: [
                              IslandArt(
                                width: nodes[i].finale ? 170 : 130,
                                variant: nodes[i].variant,
                                finale: nodes[i].finale,
                                done: nodes[i].done,
                                glow: i == 0,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: t.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: t.colorScheme.outlineVariant,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      nodes[i].name,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      nodes[i].sub,
                                      style: t.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 16,
                    child: Text(
                      'Anlatımlar ve sorular Bi Bak için hazırlandı. Kurallar, '
                      'Cambridge Dictionary ve British Council LearnEnglish '
                      'dilbilgisi sayfalarına bakılarak kontrol edildi.',
                      textAlign: TextAlign.center,
                      style: t.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Dış haritadaki bir ada.
class _Place {
  final String name;
  final String sub;
  final int variant;
  final bool finale;
  final bool done;
  final VoidCallback open;
  const _Place(
    this.name,
    this.sub,
    this.open, {
    this.variant = 0,
    this.finale = false,
    this.done = false,
  });
}

/// Bir bölümün numaralı seviyeleri; sırayla açılır.
class GrammarUnitScreen extends StatelessWidget {
  final GrammarUnit unit;
  const GrammarUnitScreen(this.unit, {super.key});

  static const _xs = [-0.55, 0.0, 0.55, 0.0];

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final ls = grammarLevels.where((l) => l.unit == unit).toList();
    final next = ls.where((l) => !s.hasGameBest(l.key)).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(unit.title), actions: const [LivesBadge()]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final l in ls)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Align(
                alignment: Alignment(_xs[l.n % 4], 0),
                child: _Node(
                  l,
                  isNext: l == next,
                  locked: l != next && !s.hasGameBest(l.key),
                ),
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
  final bool locked;
  const _Node(this.l, {required this.isNext, required this.locked});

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
        : (isNext
              ? t.colorScheme.primary
              : t.colorScheme.surfaceContainerHighest);
    final fg = done || isNext ? Colors.white : t.colorScheme.onSurface;
    final Widget face = locked
        ? Icon(Icons.lock_rounded, color: fg, size: 26)
        : switch (l.kind) {
            LevelKind.boss => Icon(
              Icons.emoji_events_rounded,
              color: fg,
              size: 30,
            ),
            LevelKind.review => Icon(Icons.replay_rounded, color: fg, size: 28),
            _ => Text(
              '${l.n}',
              style: TextStyle(
                color: fg,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          };
    return Semantics(
      button: true,
      label: 'Seviye ${l.n}, ${l.title}${done ? ', tamamlandı' : ''}',
      child: InkWell(
        borderRadius: BorderRadius.circular(40),
        onTap: locked ? null : () => openGrammarLevel(context, l),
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
                      ? Border.all(
                          color: t.colorScheme.primaryContainer,
                          width: 5,
                        )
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
                        i < stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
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
            style: t.textTheme.labelLarge?.copyWith(
              color: t.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(g.rule, style: t.textTheme.bodyLarge?.copyWith(height: 1.5)),
          const SizedBox(height: 16),
          Text(
            'Örnekler',
            style: t.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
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
    var done = 0, total = 0;
    for (final w in grammarWorlds) {
      for (var i = 0; i < w.islands.length; i++) {
        total++;
        if (islandDone(s, w, i)) done++;
      }
    }
    return Card(
      child: ListTile(
        leading: const Icon(Icons.spellcheck_rounded),
        title: const Text('Dilbilgisi'),
        subtitle: Text('$done / $total ada · ${s.grammarLives} can'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: grammarRoute),
            builder: (_) => const GrammarScreen(),
          ),
        ),
      ),
    );
  }
}
