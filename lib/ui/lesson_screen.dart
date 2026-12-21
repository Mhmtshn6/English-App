import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/grammar_world.dart';
import '../logic/lesson_help.dart';
import '../logic/pictures.dart';
import '../services/speech.dart';
import 'common.dart';
import 'ghost.dart';
import 'island_game.dart';
import 'picture.dart';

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

  /// Ders bitti: Bubu anlaşılıp anlaşılmadığını sorar.
  Future<void> _ask() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: Center(
          heightFactor: 1,
          child: Ghost.of(c, size: 90, mood: GhostMood.happy),
        ),
        title: const Text('Anladın mı?', textAlign: TextAlign.center),
        content: const Text(
          'Takıldığın bir yer varsa daha basit anlatayım.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Anlamadım'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Anladım'),
          ),
        ],
      ),
    );
    if (ok == null || !mounted) return;
    if (ok) return _toQuestions();
    final ready = await Navigator.of(context)
        .push<bool>(MaterialPageRoute<bool>(builder: (_) => _HelpScreen(_isl)));
    if (ready == true && mounted) _toQuestions();
  }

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
                            onPressed: last ? _ask : () => _go(_p + 1),
                            child: Text(last ? 'Bitirdim' : 'İleri'),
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
    final hero = [for (final e in page.examples) pictureFor(e.$1)]
        .nonNulls
        .firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      children: [
        if (hero != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Center(child: PictureBadge(hero, size: 60)),
          ),
        Text(
          page.title,
          style: t.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(page.body, style: t.textTheme.bodyLarge?.copyWith(height: 1.55)),
        if (lessonHelp[page.title] case final help?) ...[
          const SizedBox(height: 10),
          Text(help.more, style: t.textTheme.bodyLarge?.copyWith(height: 1.55)),
        ],
        const SizedBox(height: 16),
        for (final (k, e) in page.examples.indexed)
          Reveal(
            index: k,
            child: Padding(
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
                        if (pictureFor(e.$1) case final pic?) ...[
                          PictureBadge(pic, size: 30, bob: false),
                          const SizedBox(width: 12),
                        ],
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
                        Icon(
                          Icons.volume_up_rounded,
                          color: t.colorScheme.primary,
                        ),
                      ],
                    ),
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

/// "Anlamadım": hangi yer olduğunu sorar, o yeri basitçe anlatır.
class _HelpScreen extends StatefulWidget {
  final GrammarIsland island;
  const _HelpScreen(this.island);
  @override
  State<_HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<_HelpScreen> {
  String? _open;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = AppScope.read(context);
    final help = lessonHelp[_open];
    return Scaffold(
      appBar: AppBar(title: const Text('Bir daha anlatayım')),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GhostSays(
                help == null
                    ? 'Hangi yeri anlamadın? Dokun, basitçe anlatayım.'
                    : 'Şöyle düşün.',
                size: 56,
                mood: GhostMood.happy,
              ),
              const SizedBox(height: 12),
              for (final p in widget.island.lesson)
                if (lessonHelp.containsKey(p.title)) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _open = p.title),
                      icon: Icon(
                        _open == p.title
                            ? Icons.lightbulb_rounded
                            : Icons.help_outline_rounded,
                      ),
                      label: Text(p.title, textAlign: TextAlign.center),
                    ),
                  ),
                  if (_open == p.title)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: t.colorScheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            help!.easy,
                            style: t.textTheme.titleMedium?.copyWith(
                              height: 1.5,
                              color: t.colorScheme.onTertiaryContainer,
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () =>
                                Speech.say(help.en, online: s.settings.online),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${help.en}\n${help.tr}',
                                    style: t.textTheme.bodyLarge?.copyWith(
                                      height: 1.5,
                                      fontWeight: FontWeight.w700,
                                      color: t.colorScheme.onTertiaryContainer,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.volume_up_rounded,
                                  color: t.colorScheme.onTertiaryContainer,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Şimdi anladım, sorulara geç'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
