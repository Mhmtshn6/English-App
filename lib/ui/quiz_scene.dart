import 'package:flutter/material.dart';

import 'picture.dart';

import 'ghost.dart';
import 'island_art.dart';
import 'lives.dart';

/// Dilbilgisi soru ekranı: üstte gökyüzü, ada üstünde Bubu ve konuşma balonu,
/// altta soruların durduğu panel.
class QuizScene extends StatelessWidget {
  final String title;
  final String counter;

  /// Kaçıncı soruda olunduğu (0'dan) ve toplam soru sayısı.
  final int current;
  final int total;
  final String say;
  final GhostMood mood;
  final int variant;
  final bool finale;
  final List<Widget> children;
  const QuizScene({
    super.key,
    required this.title,
    required this.counter,
    required this.current,
    required this.total,
    required this.say,
    required this.mood,
    required this.children,
    this.variant = 0,
    this.finale = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    // Klavye açıkken sahne gizlenir, soruya yer kalır.
    final typing = MediaQuery.of(context).viewInsets.bottom > 0;
    return Scaffold(
      backgroundColor: const Color(0xFF14285F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF14285F),
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: Text(
          title,
          style: t.textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
        actions: [
          const LivesBadge(color: Colors.white),
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                counter,
                style: t.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF14285F),
                ),
              ),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF14285F), Color(0xFF3F8FC4)],
            stops: [0, .4],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                    child: _Steps(current, total),
                  ),
                  if (!typing)
                    SizedBox(
                      height: 116,
                      child: Stack(
                        children: [
                          const Positioned.fill(
                            child: CustomPaint(painter: _Stars()),
                          ),
                          Positioned(
                            left: 12,
                            bottom: 2,
                            child: IslandArt(
                              width: 118,
                              variant: variant,
                              finale: finale,
                            ),
                          ),
                          Positioned(
                            left: 36,
                            bottom: 56,
                            child: Ghost.of(context, size: 52, mood: mood),
                          ),
                          Positioned(
                            left: 140,
                            right: 16,
                            top: 0,
                            bottom: 0,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _Bubble(say),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: t.colorScheme.surface,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          20,
                          16,
                          20 + MediaQuery.of(context).padding.bottom,
                        ),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        children: children,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soru metninin durduğu kart.
class QuestionCard extends StatelessWidget {
  final List<Widget> children;

  /// Sorunun konusunu gösteren küçük resim (isteğe bağlı).
  final String? picture;
  const QuestionCard({super.key, required this.children, this.picture});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      decoration: BoxDecoration(
        color: c.primaryContainer,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.primary, width: 1.5),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: c.onPrimaryContainer),
        child: Column(
          children: [
            if (picture != null) ...[
              PictureBadge(picture!, key: ValueKey(picture), size: 44),
              const SizedBox(height: 10),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Her soru için bir basamak: geçilenler altın, sıradaki beyaz.
class _Steps extends StatelessWidget {
  final int current;
  final int total;
  const _Steps(this.current, this.total);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${current + 1}. soru, toplam $total',
      child: Row(
        children: [
          for (var i = 0; i < total; i++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: i == current ? 10 : 8,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i < current
                      ? const Color(0xFFFFD54F)
                      : (i == current
                            ? Colors.white
                            : Colors.white.withValues(alpha: .25)),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sol tarafı sivri konuşma balonu.
class _Bubble extends StatelessWidget {
  final String text;
  const _Bubble(this.text);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: Text(
          text,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: const Color(0xFF14285F),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _Stars extends CustomPainter {
  const _Stars();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: .6);
    var s = 11;
    double r() {
      s = (s * 1103515245 + 12345) & 0x7fffffff;
      return s / 0x7fffffff;
    }

    for (var i = 0; i < 24; i++) {
      canvas.drawCircle(
        Offset(r() * size.width, r() * size.height),
        .6 + r() * 1.1,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Stars old) => false;
}
