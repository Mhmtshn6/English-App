import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/grammar_data.dart';
import '../logic/grammar_world.dart';
import 'world_screen.dart';
import '../logic/stats.dart';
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

/// Dilbilgisinin dışarıdan görünüşü: gökyüzünde evren ve bölüm adaları.
class GrammarScreen extends StatefulWidget {
  const GrammarScreen({super.key});
  @override
  State<GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends State<GrammarScreen> {
  static const _gap = 190.0;
  static const _top = 100.0;
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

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

  /// Evrenler sırayla açılır: ilki, öncekinin sınavı geçilen ya da içinde
  /// ilerleme olan evren açıktır.
  bool _open(AppState s, GrammarWorld w) {
    final i = grammarWorlds.indexOf(w);
    if (i <= 0) return true;
    final prev = grammarWorlds[i - 1];
    if (islandDone(s, prev, prev.islands.length - 1)) return true;
    return [for (var k = 0; k < w.islands.length; k++) w.key(k)]
        .any(s.hasGameBest);
  }

  void _openWorld(GrammarWorld w) {
    final s = AppScope.read(context);
    if (!_open(s, w)) {
      final prev = grammarWorlds[grammarWorlds.indexOf(w) - 1];
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Önce ${prev.title} evrenini bitir.')),
        );
      return;
    }
    _push(WorldScreen(w));
  }

  _Place _place(AppState s, GrammarWorld w, int n) {
    final count = w.islands.length;
    var done = 0;
    for (var i = 0; i < count; i++) {
      if (islandDone(s, w, i)) done++;
    }
    return _Place(
      w.title,
      '$done / $count ada',
      variant: n,
      finale: true,
      done: done == count,
      locked: !_open(s, w),
      () => _openWorld(w),
    );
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
      for (var n = 0; n < grammarWorlds.length; n++)
        _place(s, grammarWorlds[n], n),
    ];
    // Daha önce kaydırılmadıysa kalınan evrenden başla.
    final at = grammarWorlds.indexWhere(
      (w) => !islandDone(s, w, w.islands.length - 1),
    );
    _scroll ??= ScrollController(initialScrollOffset: at <= 0 ? 0 : at * _gap);
    final current = at < 0 ? nodes.length - 1 : at + 1;
    final t = Theme.of(context);
    return Scaffold(
      appBar: appBar,
      body: SingleChildScrollView(
        controller: _scroll,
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
                      ], current),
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
                              Opacity(
                                opacity: nodes[i].locked ? .5 : 1,
                                child: IslandArt(
                                  width: nodes[i].finale ? 150 : 130,
                                  variant: nodes[i].variant,
                                  finale: nodes[i].finale,
                                  done: nodes[i].done,
                                  glow: i == current,
                                ),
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
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (nodes[i].locked) ...[
                                          const Icon(
                                            Icons.lock_rounded,
                                            size: 14,
                                            semanticLabel: 'Kilitli',
                                          ),
                                          const SizedBox(width: 4),
                                        ],
                                        Text(
                                          nodes[i].sub,
                                          style: t.textTheme.bodySmall,
                                        ),
                                      ],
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
  final bool locked;
  final VoidCallback open;
  const _Place(
    this.name,
    this.sub,
    this.open, {
    this.variant = 0,
    this.finale = false,
    this.done = false,
    this.locked = false,
  });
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
