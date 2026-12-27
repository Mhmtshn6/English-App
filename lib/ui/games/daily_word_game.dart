import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_state.dart';
import '../../logic/dictionary.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../common.dart';
import '../like_flow.dart';
import 'game_common.dart';

/// Günün kelimesi: 5 harfli İngilizce kelimeyi 6 hakta bul. Her gün herkese
/// aynı kural, kelime seviyene göre seçilir. Bittikten sonra istersen
/// rastgele kelimeyle pratik yapabilirsin.
class DailyWordGame extends StatefulWidget {
  const DailyWordGame({super.key});
  @override
  State<DailyWordGame> createState() => _DailyWordGameState();
}

enum _L { none, absent, present, correct }

class _DailyWordGameState extends State<DailyWordGame> {
  static const rows = 6, cols = 5;
  Word? _target;
  bool _practice = false;
  final List<String> _guesses = [];
  String _cur = '';
  final Map<String, _L> _keys = {};
  bool _over = false;
  bool _won = false;
  bool _trHint = false;
  final Set<int> _letterHints = {};
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      _start(practice: false);
    }
  }

  void _start({required bool practice}) {
    final s = AppScope.read(context);
    _practice = practice;
    _guesses.clear();
    _cur = '';
    _keys.clear();
    _over = false;
    _won = false;
    _trHint = false;
    _letterHints.clear();
    if (practice) {
      final c = GameWords.dailyCandidates(s);
      _target = c.isEmpty ? null : c[math.Random().nextInt(c.length)];
    } else {
      _target = GameWords.dailyWord(s);
      final rec = GameWords.dailyRecord(s);
      if (rec != null && rec.day == _today(s) && rec.state.isNotEmpty) {
        _over = true;
        _won = rec.state == 'won';
      }
    }
    setState(() {});
  }

  Future<void> _useTr() async {
    if (_trHint) return;
    if (await AppScope.read(context).useJoker('tr')) setState(() => _trHint = true);
  }

  Future<void> _useLetter() async {
    final t = _target;
    if (t == null || _over) return;
    final known = <int>{..._letterHints};
    for (final g in _guesses) {
      for (var i = 0; i < cols; i++) {
        if (g[i] == t.en[i]) known.add(i);
      }
    }
    final free = [for (var i = 0; i < cols; i++) if (!known.contains(i)) i];
    if (free.isEmpty) return;
    if (!await AppScope.read(context).useJoker('letter')) return;
    setState(() => _letterHints.add(free[math.Random().nextInt(free.length)]));
  }

  String _today(AppState s) => s.settings.dailyWord.split('|').first;

  List<_L> _eval(String g, String t) {
    final res = List.filled(cols, _L.absent);
    final left = t.split('');
    for (var i = 0; i < cols; i++) {
      if (g[i] == t[i]) {
        res[i] = _L.correct;
        left[i] = '';
      }
    }
    for (var i = 0; i < cols; i++) {
      if (res[i] == _L.absent) {
        final k = left.indexOf(g[i]);
        if (k >= 0) {
          res[i] = _L.present;
          left[k] = '';
        }
      }
    }
    return res;
  }

  void _type(String ch) {
    if (_over || _cur.length >= cols) return;
    setState(() => _cur += ch);
  }

  void _back() {
    if (_over || _cur.isEmpty) return;
    setState(() => _cur = _cur.substring(0, _cur.length - 1));
  }

  Future<void> _enter() async {
    final t = _target;
    if (_over || t == null) return;
    final why = _cur.length < cols
        ? '5 harf gerekli'
        : (_cur != t.en && !Dictionary.knows(_cur)
              ? 'Sözlükte böyle bir kelime yok'
              : null);
    if (why != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(why),
            duration: const Duration(milliseconds: 900),
          ),
        );
      return;
    }
    final res = _eval(_cur, t.en);
    for (var i = 0; i < cols; i++) {
      final k = _cur[i];
      final old = _keys[k] ?? _L.none;
      if (res[i].index > old.index) _keys[k] = res[i];
    }
    setState(() {
      _guesses.add(_cur);
      _cur = '';
    });
    final won = _guesses.last == t.en;
    if (won || _guesses.length >= rows) await _finish(won);
  }

  Future<void> _finish(bool won) async {
    final s = AppScope.read(context);
    final t = _target!;
    setState(() {
      _over = true;
      _won = won;
    });
    Speech.say(t.en, online: s.settings.online);
    if (won) {
      s.gameCorrect();
    } else {
      s.gameWrong(t);
    }
    if (!_practice) {
      await GameWords.saveDaily(s, t, won ? 'won' : 'lost', _guesses.length);
    }
    if (won) {
      await s.gameFinished(
        _practice ? 'daily_practice' : 'daily',
        _guesses.length,
        higherBetter: false,
      );
    } else {
      await s.gameFinished('daily_lost', 0);
    }
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted) await maybeAskLike(context);
  }

  String _shareText() {
    final t = _target!;
    final grid = _guesses
        .map(
          (g) => _eval(g, t.en)
              .map(
                (l) => switch (l) {
                  _L.correct => '🟩',
                  _L.present => '🟨',
                  _ => '⬛',
                },
              )
              .join(),
        )
        .join('\n');
    final mark = _won ? '${_guesses.length}/6' : 'X/6';
    return 'Bi Bak · Günün kelimesi $mark\n$grid\n$inviteLink';
  }

  Color _bg(_L l, ThemeData t, Cini c) => switch (l) {
    _L.correct => c.green,
    _L.present => const Color(0xFFB58B1A),
    _L.absent => t.colorScheme.surfaceContainerHighest,
    _L.none => Colors.transparent,
  };

  Widget _cell(String ch, _L l, ThemeData t, Cini c, {bool active = false}) {
    final filled = l != _L.none;
    return Container(
      decoration: BoxDecoration(
        color: _bg(l, t, c),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: filled
              ? Colors.transparent
              : (ch.isNotEmpty
                    ? t.colorScheme.outline
                    : t.colorScheme.outlineVariant),
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        ch.toUpperCase(),
        style: t.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: filled && l != _L.absent ? Colors.white : null,
        ),
      ),
    );
  }

  Widget _key(String label, VoidCallback f, ThemeData t, Cini c, {double w = 30}) {
    final st = _keys[label] ?? _L.none;
    return Padding(
      padding: const EdgeInsets.all(2.5),
      child: SizedBox(
        width: w,
        height: 46,
        child: FilledButton(
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: st == _L.none
                ? t.colorScheme.surfaceContainerHighest
                : _bg(st, t, c),
            foregroundColor: st == _L.none || st == _L.absent
                ? t.colorScheme.onSurface
                : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: f,
          child: Text(
            label.length == 1 ? label.toUpperCase() : label,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final target = _target;
    if (target == null) {
      return const GameShell(
        title: 'Günün kelimesi',
        child: Center(child: Text('Bu seviyede uygun kelime bulunamadı.')),
      );
    }
    final width = MediaQuery.sizeOf(context).width;
    final kw = math.min(34.0, (width - 32 - 10 * 5) / 10);
    return GameShell(
      title: _practice ? 'Günün kelimesi · pratik' : 'Günün kelimesi',
      child: ListView(
        children: [
          Text(
            _over
                ? (_won
                      ? 'Bildin! ${target.en} = ${target.tr}'
                      : 'Kelime: ${target.en} = ${target.tr}')
                : (_trHint
                      ? '5 harfli İngilizce kelime. Anlamı: "${target.tr}"'
                      : '5 harfli İngilizce kelime. Jokerle ipucu al.'),
            textAlign: TextAlign.center,
            style: t.textTheme.bodyMedium?.copyWith(
              color: _over ? null : t.colorScheme.onSurfaceVariant,
              fontWeight: _over ? FontWeight.w800 : null,
            ),
          ),
          if (!_over) ...[
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                JokerButton(
                  kind: 'tr',
                  icon: Icons.translate_rounded,
                  label: 'Türkçe ipucu',
                  enabled: !_trHint,
                  onUse: _useTr,
                ),
                JokerButton(
                  kind: 'letter',
                  icon: Icons.abc_rounded,
                  label: '1 harf aç',
                  onUse: _useLetter,
                ),
              ],
            ),
            if (_letterHints.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  [
                    for (final i in (_letterHints.toList()..sort()))
                      '${i + 1}. harf: ${target.en[i].toUpperCase()}',
                  ].join('  ·  '),
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: t.colorScheme.primary,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 12),
          Center(
            child: SizedBox(
              width: 290,
              child: Column(
                children: [
                  for (var r = 0; r < rows; r++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: SizedBox(
                        height: 52,
                        child: Row(
                          children: [
                            for (var k = 0; k < cols; k++)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: r < _guesses.length
                                      ? _cell(
                                          _guesses[r][k],
                                          _eval(_guesses[r], target.en)[k],
                                          t,
                                          c,
                                        )
                                      : r == _guesses.length && !_over
                                      ? _cell(
                                          k < _cur.length ? _cur[k] : '',
                                          _L.none,
                                          t,
                                          c,
                                          active: true,
                                        )
                                      : _cell('', _L.none, t, c),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (_over) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_guesses.isNotEmpty)
                  FilledButton.icon(
                    onPressed: () => SharePlus.instance.share(
                      ShareParams(text: _shareText()),
                    ),
                    icon: const Icon(Icons.ios_share_rounded, size: 18),
                    label: const Text('Paylaş'),
                  ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () => _start(practice: true),
                  child: const Text('Başka kelime'),
                ),
              ],
            ),
            if (!_practice)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Yarın yeni kelime geliyor. İstersen şimdi pratik yap.',
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodySmall?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ] else ...[
            for (final row in ['qwertyuiop', 'asdfghjkl'])
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final ch in row.split(''))
                      _key(ch, () => _type(ch), t, c, w: kw),
                  ],
                ),
              ),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _key('Gir', _enter, t, c, w: kw * 1.6),
                  for (final ch in 'zxcvbnm'.split(''))
                    _key(ch, () => _type(ch), t, c, w: kw),
                  _key('⌫', _back, t, c, w: kw * 1.6),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
