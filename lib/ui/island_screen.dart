import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/grammar_world.dart';
import 'common.dart';
import 'ghost.dart';
import 'island_art.dart';
import 'island_game.dart';
import 'lesson_screen.dart';

/// Ada kapısı: adanın resmi, Bubu, kısa özet ve başlama düğmeleri.
class IslandScreen extends StatelessWidget {
  final GrammarWorld world;
  final int index;
  const IslandScreen(this.world, this.index, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final isl = world.islands[index];
    final n = islandCount(isl);
    final key = world.key(index);
    final hasLesson = isl.lesson.isNotEmpty;
    void toQuestions() => Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => IslandGame(world, index)),
    );
    return Scaffold(
      appBar: AppBar(title: Text('${index + 1}. ${isl.name}')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B2559), Color(0xFF3B5BA8), Color(0xFF5CC3E8)],
            stops: [0, .45, 1],
          ),
        ),
        child: Readable(
          max: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              SizedBox(
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned(
                      bottom: 0,
                      child: IslandArt(width: 230, glow: true),
                    ),
                    Positioned(
                      bottom: 62,
                      child: Ghost.of(context, size: 92, mood: GhostMood.happy),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: t.colorScheme.surface.withValues(alpha: .94),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      isl.name,
                      textAlign: TextAlign.center,
                      style: t.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${islandKindLabel(isl.kind, finale: isl.finale)} · $n soru'
                      '${s.hasGameBest(key) ? ' · En iyi ${s.gameBest(key)}' : ''}',
                      textAlign: TextAlign.center,
                      style: t.textTheme.labelLarge?.copyWith(
                        color: t.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isl.tip,
                      textAlign: TextAlign.center,
                      style: t.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 18),
                    if (hasLesson) ...[
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => LessonScreen(world, index),
                          ),
                        ),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: Text('Konuyu öğren (${isl.lesson.length} sayfa)'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: toQuestions,
                        child: const Text('Direkt sorulara geç'),
                      ),
                    ] else
                      FilledButton.icon(
                        onPressed: toQuestions,
                        icon: const Icon(Icons.flight_takeoff_rounded),
                        label: const Text('Başla'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
