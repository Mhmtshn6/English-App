import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import 'theme.dart';

/// Kilitli bir temanın nasıl açılacağı ("Mutfak bitince").
String paletteUnlockHint(AppPalette p) {
  final n = p.roomsNeeded;
  if (n <= 0) return '';
  if (n >= HouseRules.rooms.length) return 'Ev bitince';
  return '${HouseRules.rooms[n - 1]} bitince';
}

/// Renk teması seçici: açık temalar seçilir, kilitliler ne zaman açılacağını söyler.
class PalettePicker extends StatelessWidget {
  const PalettePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final current = s.palette;
    final rooms = s.house.roomsDone;
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth >= 420 ? 6 : 3;
        const gap = 10.0;
        final w = (box.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: 14,
          children: [
            for (final p in AppPalette.values)
              SizedBox(
                width: w,
                child: _Swatch(
                  palette: p,
                  selected: p == current,
                  locked: !p.unlockedWith(rooms),
                  onTap: () {
                    if (p.unlockedWith(rooms)) {
                      s.setPalette(p);
                    } else {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              '${p.label} teması ${paletteUnlockHint(p).toLowerCase()} açılır. '
                              'Günün görevini yaparak $ghostName\'nun evine çini koy.',
                            ),
                          ),
                        );
                    }
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Swatch extends StatelessWidget {
  final AppPalette palette;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;
  const _Swatch({
    required this.palette,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.forPalette(palette, Brightness.light);
    final label = locked ? paletteUnlockHint(palette) : palette.note;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${palette.label} teması. ${locked ? 'Kilitli, $label açılır' : label}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ExcludeSemantics(
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 64,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    width: 2.5,
                    color: selected
                        ? t.colorScheme.primary
                        : Colors.transparent,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(color: c.field),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Tile(
                            size: 22,
                            glaze: c.turquoise,
                            accent: c.cobalt,
                            outline: Colors.white24,
                          ),
                        ),
                      ),
                      if (locked)
                        ColoredBox(
                          color: Colors.black.withValues(alpha: .45),
                          child: const Icon(
                            Icons.lock_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      if (selected)
                        const Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: EdgeInsets.all(5),
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                palette.label,
                style: t.textTheme.labelLarge?.copyWith(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.labelSmall?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
