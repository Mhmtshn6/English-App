import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/grammar_world.dart';
import '../services/speech.dart';
import 'common.dart';
import 'ghost.dart';
import 'island_game.dart';

/// Sayfa sayfa konu anlatımı. Son sayfadan sonra ada soruları başlar.
class LessonScreen extends StatefulWidget {
  final GrammarWorld world;
  final int index;
  const LessonScreen(this.world, this.index, {super.key});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _pc = PageController();
  int _p = 0;

  GrammarIsland get _isl => widget.world.islands[widget.index];

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int to) => _pc.animateToPage(
    to,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOut,
  );

  void _toQuestions() => Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (_) => IslandGame(widget.world, widget.index),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final pages = _isl.lesson;
    final last = _p == pages.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text(_isl.name)),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: GhostSays(
                  pages[_p].say.isEmpty ? 'Devam edelim.' : pages[_p].say,
                  size: 52,
                  mood: GhostMood.happy,
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  itemCount: pages.length,
                  onPageChanged: (i) => setState(() => _p = i),
                  itemBuilder: (_, i) => _Page(pages[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < pages.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _p ? 22 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _p
                                  ? t.colorScheme.primary
                                  : t.colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (_p > 0)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _go(_p - 1),
                              child: const Text('Geri'),
                            ),
                          ),
                        if (_p > 0) const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed: last ? _toQuestions : () => _go(_p + 1),
                            child: Text(last ? 'Sorulara geç' : 'İleri'),
                          ),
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
    );
  }
}

class _Page extends StatelessWidget {
  final LessonPage page;
  const _Page(this.page);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = AppScope.read(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      children: [
        Text(
          page.title,
          style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Text(page.body, style: t.textTheme.bodyLarge?.copyWith(height: 1.55)),
        const SizedBox(height: 16),
        for (final e in page.examples)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: t.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Speech.say(e.$1, online: s.settings.online),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.$1,
                              style: t.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              e.$2,
                              style: t.textTheme.bodyMedium?.copyWith(
                                color: t.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.volume_up_rounded, color: t.colorScheme.primary),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (page.tip != null)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: t.colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_rounded,
                  color: t.colorScheme.onTertiaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    page.tip!,
                    style: t.textTheme.bodyMedium?.copyWith(
                      color: t.colorScheme.onTertiaryContainer,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
