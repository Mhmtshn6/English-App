import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/grammar_world.dart';
import 'common.dart';
import 'ghost.dart';
import 'island_art.dart';
import 'island_game.dart';
import 'island_screen.dart';
import 'lives.dart';

/// Evren haritası: yüzen adalar gökyüzünde sıralanır, Bubu adadan adaya uçar
/// ve bulunduğu adada dinlenir.
class WorldScreen extends StatefulWidget {
  final GrammarWorld world;
  const WorldScreen(this.world, {super.key});
  @override
  State<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends State<WorldScreen>
    with SingleTickerProviderStateMixin {
  static const _gap = 160.0;
  static const _top = 120.0;
  static const _xs = [0.3, 0.7, 0.32, 0.7, 0.3, 0.7, 0.35, 0.68, 0.3, 0.7, 0.5];

  final _scroll = ScrollController();
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);
  late final AnimationController _sky = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 90),
  )..repeat();
  int _at = 0;
  bool _init = false;

  GrammarWorld get w => widget.world;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      _at = _target(AppScope.read(context));
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow(false));
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    _sky.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _done(AppState s, int i) => islandDone(s, w, i);

  int _target(AppState s) {
    for (var i = 0; i < w.islands.length; i++) {
      if (!_done(s, i)) return i;
    }
    return w.islands.length - 1;
  }

  void _follow(bool animate) {
    if (!_scroll.hasClients) return;
    final y = (_top + _at * _gap - 300).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    if (animate) {
      _scroll.animateTo(
        y,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeInOut,
      );
    } else {
      _scroll.jumpTo(y);
    }
  }

  Future<void> _open(int i) async {
    final state = AppScope.read(context);
    if (!islandOpen(state, w, i)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Önce ${w.islands[i - 1].name} adasını bitir.'),
          ),
        );
      return;
    }
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => IslandScreen(w, i)));
    if (!mounted) return;
    final s = AppScope.read(context);
    setState(() => _at = _target(s));
    _follow(true);
  }

  int _stars(AppState s, int i) {
    final r = s.gameBest(w.key(i)) / islandCount(w.islands[i]);
    return r >= 0.9 ? 3 : (r >= 0.6 ? 2 : 1);
  }

  IconData _icon(GrammarIsland isl) {
    if (isl.finale) return Icons.emoji_events_rounded;
    if (isl.lesson.isNotEmpty) return Icons.menu_book_rounded;
    return switch (isl.kind) {
      StepKind.choice => Icons.touch_app_rounded,
      StepKind.listen => Icons.headphones_rounded,
      StepKind.write => Icons.edit_rounded,
      StepKind.order => Icons.extension_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final done = [for (var i = 0; i < w.islands.length; i++) _done(s, i)];
    final next = done.indexOf(false);
    final height = _top + w.islands.length * _gap + 60;
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              w.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            Text(
              '${done.where((d) => d).length} / ${w.islands.length} ada',
              style: t.textTheme.labelMedium,
            ),
          ],
        ),
        actions: const [LivesBadge(), SizedBox(width: 8)],
      ),
      body: SingleChildScrollView(
        controller: _scroll,
        child: LayoutBuilder(
          builder: (context, box) {
            final wd = box.maxWidth;
            Offset center(int i) =>
                Offset(_xs[i % _xs.length] * wd, _top + i * _gap);
            return Container(
              height: height,
              width: wd,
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
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _sky,
                        builder: (_, _) =>
                            CustomPaint(painter: SkyPainter(_sky.value)),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: PathPainter([
                        for (var i = 0; i < w.islands.length; i++) center(i),
                      ], _at),
                    ),
                  ),
                  for (var i = 0; i < w.islands.length; i++)
                    Positioned(
                      left: center(i).dx - 75,
                      top: center(i).dy - 52,
                      width: 150,
                      child: _IslandNode(
                        index: i,
                        variant: i,
                        island: w.islands[i],
                        icon: _icon(w.islands[i]),
                        done: done[i],
                        isNext: i == next,
                        locked: !islandOpen(s, w, i),
                        stars: done[i] ? _stars(s, i) : 0,
                        green: c.green,
                        onTap: () => _open(i),
                      ),
                    ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 1700),
                    curve: Curves.easeInOutCubic,
                    left: center(_at).dx - 58,
                    top: center(_at).dy - 54,
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _bob,
                        builder: (_, child) => Transform.translate(
                          offset: Offset(0, (_bob.value - .5) * 8),
                          child: child,
                        ),
                        child: Ghost.of(
                          context,
                          size: 54,
                          mood: GhostMood.happy,
                        ),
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

class _IslandNode extends StatelessWidget {
  final int index;
  final int variant;
  final GrammarIsland island;
  final IconData icon;
  final bool done;
  final bool isNext;
  final bool locked;
  final int stars;
  final Color green;
  final VoidCallback onTap;
  const _IslandNode({
    required this.index,
    required this.variant,
    required this.island,
    required this.icon,
    required this.done,
    required this.isNext,
    required this.locked,
    required this.stars,
    required this.green,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      button: true,
      label:
          '${index + 1}. ${island.name}${done ? ', tamamlandı' : ''}${locked ? ', kilitli' : ''}',
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 130,
              height: 115,
              child: Stack(
                children: [
                  Opacity(
                    opacity: locked ? .55 : 1,
                    child: IslandArt(
                      done: done,
                      glow: isNext,
                      variant: variant,
                      finale: island.finale,
                    ),
                  ),
                  Positioned(
                    left: 50,
                    top: 68,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF1C3D8F),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        locked ? Icons.lock_rounded : icon,
                        size: 18,
                        color: const Color(0xFF3B5BA8),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: done
                            ? green
                            : (isNext ? const Color(0xFFFFC107) : Colors.white),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: done
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                          : Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1B2559),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: t.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isNext
                      ? const Color(0xFFFFC107)
                      : t.colorScheme.outlineVariant,
                  width: isNext ? 2 : 1,
                ),
              ),
              child: Text(
                island.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (done)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        i < stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 16,
                        color: i < stars ? Colors.amber : Colors.white70,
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

/// Adalar arasındaki noktalı rota.
class PathPainter extends CustomPainter {
  final List<Offset> pts;
  final int at;
  PathPainter(this.pts, this.at);

  @override
  void paint(Canvas canvas, Size size) {
    // Her ada çifti arası ayrı bir parça: gidilen yol altın, kalanı beyaz.
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1], b = pts[i];
      final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(a.dx, mid.dy, mid.dx, mid.dy)
        ..quadraticBezierTo(b.dx, mid.dy, b.dx, b.dy);
      final walked = i <= at;
      final color = walked ? const Color(0xFFFFD54F) : Colors.white;
      final halo = Paint()
        ..color = color.withValues(alpha: walked ? .22 : .10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round;
      final dash = Paint()
        ..color = color.withValues(alpha: walked ? .95 : .55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, halo);
      for (final PathMetric m in path.computeMetrics()) {
        var d = 0.0;
        while (d < m.length) {
          canvas.drawPath(m.extractPath(d, d + 7), dash);
          d += 17;
        }
      }
    }
  }

  @override
  bool shouldRepaint(PathPainter old) => old.pts != pts || old.at != at;
}
