import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../common.dart';
import 'game_common.dart';

class _Card {
  final Word w;
  final bool en;
  bool up = false;
  bool done = false;
  _Card(this.w, this.en);
}

/// Hafıza kartları: kartları çevir, kelime ile anlamını eşle. Az hamle = iyi.
class MemoryGame extends StatefulWidget {
  const MemoryGame({super.key});
  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  List<_Card> _cards = [];
  final List<_Card> _open = [];
  int _moves = 0;
  int _found = 0;
  bool _lock = false;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      _start();
    }
  }

  void _start() {
    final s = AppScope.read(context);
    final words = GameWords.pick(s, 6);
    _cards = [
      for (final w in words) ...[_Card(w, true), _Card(w, false)],
    ]..shuffle();
    _open.clear();
    _moves = 0;
    _found = 0;
    _lock = false;
    setState(() {});
  }

  Future<void> _flip(_Card c) async {
    if (_lock || c.up || c.done) return;
    setState(() => c.up = true);
    _open.add(c);
    if (_open.length < 2) return;
    final a = _open[0], b = _open[1];
    _open.clear();
    setState(() => _moves++);
    _lock = true;
    final s = AppScope.read(context);
    if (a.w.id == b.w.id) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      s.gameCorrect();
      Speech.say(a.w.en, online: s.settings.online);
      setState(() {
        a.done = b.done = true;
        _lock = false;
        _found++;
      });
      if (_found == 6) _finish();
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 850));
      if (!mounted) return;
      setState(() {
        a.up = b.up = false;
        _lock = false;
      });
    }
  }

  Future<void> _finish() async {
    final s = AppScope.read(context);
    final rec = await s.gameFinished('memory', _moves, higherBetter: false);
    if (!mounted) return;
    await showGameEnd(
      context,
      title: 'Bitti! $_moves hamle',
      line: rec ? null : 'Rekorun: ${s.gameBest('memory')} hamle',
      record: rec,
      onAgain: _start,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return GameShell(
      title: 'Hafıza kartları',
      trailing: '$_moves hamle',
      progress: _found / 6,
      child: Column(
        children: [
          Text(
            'Kartları çevir: İngilizce kelime ile Türkçe anlamını eşle.',
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
              children: [
                for (final k in _cards)
                  GestureDetector(
                    onTap: () => _flip(k),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: k.done
                            ? c.green.withValues(alpha: .25)
                            : k.up
                            ? t.colorScheme.primaryContainer
                            : t.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: k.done ? c.green : t.colorScheme.outlineVariant,
                        ),
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        k.up || k.done ? (k.en ? k.w.en : k.w.tr) : '?',
                        textAlign: TextAlign.center,
                        style: k.up || k.done
                            ? (k.en
                                  ? headword(
                                      context,
                                      size: 20,
                                      color: t.colorScheme.onSurface,
                                    )
                                  : t.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ))
                            : t.textTheme.headlineSmall?.copyWith(
                                color: t.colorScheme.onSurfaceVariant,
                              ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
