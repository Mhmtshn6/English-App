import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../common.dart';
import 'game_common.dart';

/// Kelime eşleştirme: İngilizce ve Türkçe kelimeleri çift çift eşle, süre tut.
class MatchGame extends StatefulWidget {
  const MatchGame({super.key});
  @override
  State<MatchGame> createState() => _MatchGameState();
}

class _MatchGameState extends State<MatchGame> {
  late List<Word> _words;
  late List<Word> _en;
  late List<Word> _tr;
  final Set<String> _done = {};
  Word? _sel;
  bool _selEn = true;
  String? _flash;
  final _sw = Stopwatch();
  Timer? _timer;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      _start();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    final s = AppScope.read(context);
    _words = GameWords.pick(s, 6);
    _en = [..._words]..shuffle();
    _tr = [..._words]..shuffle();
    _done.clear();
    _sel = null;
    _flash = null;
    _sw
      ..reset()
      ..stop();
    _timer?.cancel();
    setState(() {});
  }

  void _tap(Word w, bool en) {
    if (_done.contains(w.id)) return;
    if (!_sw.isRunning) {
      _sw.start();
      _timer = Timer.periodic(
        const Duration(milliseconds: 200),
        (_) => mounted ? setState(() {}) : null,
      );
    }
    final s = AppScope.read(context);
    final cur = _sel;
    if (cur == null) {
      setState(() {
        _sel = w;
        _selEn = en;
      });
      return;
    }
    if (_selEn == en) {
      setState(() {
        _sel = w;
      });
      return;
    }
    if (cur.id == w.id) {
      s.gameCorrect();
      Speech.say(w.en, online: s.settings.online);
      setState(() {
        _done.add(w.id);
        _sel = null;
      });
      if (_done.length == _words.length) _finish();
    } else {
      s.gameWrong(en ? w : cur);
      final a = cur.id, b = w.id;
      setState(() {
        _flash = '$a|$b';
        _sel = null;
      });
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _flash = null);
      });
    }
  }

  Future<void> _finish() async {
    _timer?.cancel();
    _sw.stop();
    final s = AppScope.read(context);
    final tenths = _sw.elapsedMilliseconds ~/ 100;
    final rec = await s.gameFinished('match', tenths, higherBetter: false);
    if (!mounted) return;
    await showGameEnd(
      context,
      title: 'Hepsini eşledin! ${sec(tenths)}',
      line: rec ? null : 'Rekorun: ${sec(s.gameBest('match'))}',
      record: rec,
      onAgain: _start,
    );
  }

  Widget _tile(Word w, bool en) {
    final c = Cini.of(context);
    final done = _done.contains(w.id);
    final selected = _sel?.id == w.id && _selEn == en;
    final wrong = _flash != null && _flash!.split('|').contains(w.id);
    return Opacity(
      opacity: done ? 0.25 : 1,
      child: OptionTile(
        text: en ? w.en : w.tr,
        english: en,
        selected: selected,
        color: done ? c.green : (wrong ? c.bole : null),
        onTap: done ? null : () => _tap(w, en),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return GameShell(
      title: 'Kelime eşleştirme',
      trailing: sec(_sw.elapsedMilliseconds ~/ 100),
      progress: _done.length / 6,
      child: Column(
        children: [
          Text(
            'İngilizce bir kelimeye, sonra Türkçe anlamına dokun.',
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      for (final w in _en)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _tile(w, true),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ListView(
                    children: [
                      for (final w in _tr)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _tile(w, false),
                        ),
                    ],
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
