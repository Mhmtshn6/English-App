import 'package:flutter/material.dart';

bool _still(BuildContext c) => MediaQuery.of(c).disableAnimations;

/// Küçük resim (emoji): belirirken zıplar, sonra hafifçe sallanır.
class PictureBadge extends StatefulWidget {
  final String emoji;
  final double size;
  final bool bob;
  const PictureBadge(this.emoji, {super.key, this.size = 40, this.bob = true});

  @override
  State<PictureBadge> createState() => _PictureBadgeState();
}

class _PictureBadgeState extends State<PictureBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.bob && !_still(context)) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = _still(context);
    final label = Text(
      widget.emoji,
      style: TextStyle(fontSize: widget.size, height: 1.1),
      textAlign: TextAlign.center,
    );
    if (still) return ExcludeSemantics(child: label);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 650),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, -4 * Curves.easeInOut.transform(_c.value)),
            child: Transform.rotate(angle: (_c.value - .5) * .08, child: child),
          ),
          child: label,
        ),
      ),
    );
  }
}

/// Alt alta gelen parçaların sırayla süzülerek belirmesi.
class Reveal extends StatelessWidget {
  final int index;
  final Widget child;
  const Reveal({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    if (_still(context)) return child;
    final ms = 380 + index * 110;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: ms),
      curve: Interval(index * 110 / ms, 1, curve: Curves.easeOutCubic),
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 14 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}
