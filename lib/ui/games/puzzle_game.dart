import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../logic/daily_task.dart';
import '../../logic/game_words.dart';
import '../../logic/journey.dart';
import '../../logic/room_match.dart';
import '../../logic/word_puzzle.dart';
import '../../models/word.dart';
import '../../services/room_client.dart';
import '../../services/speech.dart';
import '../common.dart';
import '../ghost.dart';
import 'game_common.dart';

/// Kelime bulmaca: ilk harfi verilen İngilizce kelimeyi süre dolmadan bul.
/// Tek kişi (sonuç kodla arkadaşa gönderilir) ya da aynı telefonda iki kişi.
class PuzzleGame extends StatefulWidget {
  /// Canlı oda: iki telefon sırayla oynar.
  final RoomClient? room;
  final RoomState? roomState;
  const PuzzleGame({
    super.key,
    this.room,
    this.roomState,
  });

  /// Her uzunluktan rastgele, birbirinden farklı kelimeler.
  static List<Word> drawWords(AppState s) {
    final pool = GameWords.puzzlePool(s)..shuffle();
    final used = <String>{};
    return [
      for (final len in puzzleLengths)
        ...pool.where((w) => w.en.length == len && used.add(w.en)).take(1),
    ];
  }

  static const seconds = 25;

  @override
  State<PuzzleGame> createState() => _PuzzleGameState();
}

class _PuzzleGameState extends State<PuzzleGame> {
  bool? _duel; // null: mod henüz seçilmedi
  List<Word> _words = [];
  PuzzleRound? _round;
  String _cur = '';
  final _score = [0, 0];
  int _solved = 0;
  int _left = PuzzleGame.seconds;
  Timer? _timer;
  String _say = '';
  GhostMood _mood = GhostMood.idle;
  bool _init = false;

  // canlı oda
  RoomMatch? _match;
  Timer? _poll;
  int _applied = 0;
  bool _sending = false;
  bool _polling = false;
  bool _ended = false;

  bool get _online => widget.room != null;
  int get _me => widget.room!.player;
  bool get _myTurn => !_online || _round!.turn == _me;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      if (_online) _startRoom();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _poll?.cancel();
    widget.room?.leave();
    super.dispose();
  }

  Word get _word => _words[_round!.index];
  String _player(int i) => _online
      ? (i == _me ? 'Sen' : 'Arkadaşın')
      : '${i + 1}. oyuncu';

  void _start(bool duel) {
    final s = AppScope.read(context);
    _words = PuzzleGame.drawWords(s);
    _duel = duel;
    _score[0] = _score[1] = 0;
    _solved = 0;
    if (_words.isEmpty) {
      setState(() {});
      return;
    }
    _open(0);
  }

  // -------------------------------------------------------------- canlı oda

  void _startRoom() {
    final s = AppScope.read(context);
    final st = widget.roomState!;
    final byEn = {for (final w in GameWords.puzzlePool(s)) w.en: w};
    _words = [for (final e in st.words) byEn[e]!];
    _match = RoomMatch(st.words, st.seed);
    _round = _match!.round;
    _duel = true;
    _cur = _round!.target[0];
    _say = _round!.turn == _me ? 'Sen başlıyorsun!' : 'Arkadaşın başlıyor.';
    _clock();
    _poll = Timer.periodic(const Duration(milliseconds: 1200), (_) async {
      if (_polling || _sending) return;
      _polling = true;
      final state = await widget.room!.state();
      _polling = false;
      if (state != null && mounted) _sync(state);
    });
  }

  /// Sunucudaki yeni hamleleri uygular, rakibin yazdığını gösterir.
  void _sync(RoomState st) {
    final m = _match!;
    if (st.closed) {
      _peerLeft();
      return;
    }
    var changed = false;
    while (_applied < st.moves.length) {
      final (p, move) = st.moves[_applied++];
      final before = m.round.turn;
      if (!m.apply(p, move)) continue;
      changed = true;
      _narrate(move, before);
    }
    final r = m.round;
    _round = r;
    _score.setAll(0, m.score);
    if (changed) {
      _cur = r.target[0];
      r.over ? _timer?.cancel() : _clock();
    }
    if (!r.over && r.turn != _me) {
      _cur = st.typing.startsWith(r.target[0]) &&
              st.typing.length <= r.target.length
          ? st.typing
          : r.target[0];
    }
    setState(() {});
  }

  void _narrate(String move, int before) {
    final r = _match!.round;
    if (move == 'n') {
      _say = r.turn == _me ? 'Sıra sende!' : 'Arkadaşın başlıyor.';
      _mood = GhostMood.idle;
      return;
    }
    final s = AppScope.read(context);
    if (r.over) {
      final win = r.winner;
      _say = win == null
          ? 'Bu kelimeyi ikiniz de bulamadınız.'
          : (win == _me
                ? 'Bildin! +${r.points}'
                : 'Arkadaşın bildi! +${r.points}');
      _mood = win == _me ? GhostMood.party : GhostMood.sad;
      HapticFeedback.mediumImpact();
      Speech.say(_words[r.index].en, online: s.settings.online);
      return;
    }
    if (move == 't') HapticFeedback.heavyImpact();
    if (r.turn != before) {
      _say = r.turn == _me
          ? (r.stealing ? 'Kapma hakkı sende: tek atış!' : 'Sıra sende!')
          : 'Sıra arkadaşında.';
    } else {
      _say = r.turn == _me ? 'Devam et!' : 'Arkadaşın deniyor...';
    }
    _mood = GhostMood.idle;
  }

  Future<void> _send(String move) async {
    if (_sending) return;
    _sending = true;
    final state = await widget.room!.send(_applied, move);
    _sending = false;
    if (!mounted) return;
    if (state == null) {
      setState(() => _say = 'Bağlantı sorunu, tekrar dene.');
    } else {
      _sync(state);
    }
  }

  /// Rakip odadan çıktı (maç bitmeden).
  Future<void> _peerLeft() async {
    _poll?.cancel();
    _timer?.cancel();
    if (_match!.finished || _ended) return;
    _ended = true;
    await showGameEnd(
      context,
      title: 'Arkadaşın odadan çıktı',
      line: 'Sen: ${_score[_me]} puan · Arkadaşın: ${_score[1 - _me]} puan',
    );
  }

  Future<void> _roomResult() async {
    final a = _score[_me], b = _score[1 - _me];
    _ended = true;
    _poll?.cancel();
    await showGameEnd(
      context,
      title: a == b ? 'Berabere!' : (a > b ? 'Kazandın!' : 'Arkadaşın kazandı'),
      line: 'Sen: $a puan · Arkadaşın: $b puan',
    );
  }

  void _open(int i) {
    final r = PuzzleRound(
      _words[i].en,
      index: i,
      duel: _duel!,
      rng: math.Random(),
    );
    _round = r;
    _cur = r.target[0];
    _say = _duel!
        ? '${_player(r.turn)} başlıyor!'
        : (r.doublePoints ? 'Final turu: puanlar iki kat!' : 'Kelimeyi bul!');
    _mood = GhostMood.idle;
    _clock();
    setState(() {});
  }

  void _clock() {
    _timer?.cancel();
    _left = PuzzleGame.seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _left--);
      if (!_online) {
        if (_left <= 0) _timeOut();
      } else if (_left <= 0 && _myTurn || _left <= -8) {
        // Rakibin süresini ancak uzun süre ses çıkmazsa ben bildiririm.
        _send('t');
      }
    });
  }

  void _timeOut() {
    final r = _round!;
    final before = r.turn;
    r.timeOut();
    _cur = r.target[0];
    HapticFeedback.heavyImpact();
    _say = r.turn != before
        ? 'Süre doldu! Sıra ${_player(r.turn)}da, bir harf açtım.'
        : 'Süre doldu, bir satır gitti.';
    _mood = GhostMood.sad;
    _after();
  }

  void _enter() {
    final r = _round!;
    if (r.over) return;
    final why = r.reject(_cur);
    if (why != null) {
      setState(() {
        _say = why;
        _mood = GhostMood.sad;
      });
      return;
    }
    if (_online) {
      if (_myTurn) _send('g:$_cur');
      return;
    }
    final before = r.turn;
    r.guess(_cur);
    _cur = r.target[0];
    if (!r.over) {
      HapticFeedback.selectionClick();
      _say = r.turn != before
          ? 'Kapma hakkı ${_player(r.turn)}da: tek atış!'
          : 'Yaklaşıyorsun!';
      _mood = GhostMood.idle;
    }
    _after();
  }

  void _after() {
    final r = _round!;
    if (!r.over) {
      _clock();
      setState(() {});
      return;
    }
    _timer?.cancel();
    final s = AppScope.read(context);
    final w = _word;
    final win = r.winner;
    if (win != null) {
      _score[win] += r.points;
      _solved++;
      HapticFeedback.mediumImpact();
      _say = _duel!
          ? '${_player(win)} bildi! +${r.points}'
          : '${praise()} +${r.points}';
      _mood = GhostMood.party;
    } else {
      _say = 'Bu sefer olmadı.';
      _mood = GhostMood.sad;
    }
    // İki kişilik oyunda cevaplar kimin olduğu belli olmadığından öğrenme
    // kaydına yazılmaz.
    // Görev ve şehir kelimeleri de öğrenme listene karışmaz.
    final extra = const [
      taskWordLevel,
      cityWordLevel,
      puzzleWordLevel,
    ].contains(w.lvl);
    if (!_duel!) {
      if (win != null) {
        s.gameCorrect();
      } else if (!extra) {
        s.gameWrong(w);
      }
    }
    Speech.say(w.en, online: s.settings.online);
    setState(() {});
  }

  Future<void> _next() async {
    final i = _round!.index + 1;
    if (_online) {
      i < _words.length ? await _send('n') : await _roomResult();
      return;
    }
    if (i < _words.length) {
      _open(i);
      return;
    }
    if (_duel!) {
      final a = _score[0], b = _score[1];
      await showGameEnd(
        context,
        title: a == b
            ? 'Berabere!'
            : '${_player(a > b ? 0 : 1)} kazandı!',
        line: '1. oyuncu: $a puan · 2. oyuncu: $b puan',
        onAgain: () => _start(true),
      );
      return;
    }
    final s = AppScope.read(context);
    final rec = await s.gameFinished('puzzle', _score[0]);
    if (!mounted) return;
    await showGameEnd(
      context,
      title: '${_score[0]} puan',
      line: '$_solved / ${_words.length} kelime'
          '${rec ? '' : ' · Rekorun: ${s.gameBest('puzzle')}'}',
      record: rec,
      onAgain: () => _start(false),
    );
  }

  void _type(String ch) {
    final r = _round!;
    if (r.over || !_myTurn || _cur.length >= r.target.length) return;
    setState(() => _cur += ch);
    widget.room?.type(_cur);
  }

  void _back() {
    if (_round!.over || !_myTurn || _cur.length <= 1) return;
    setState(() => _cur = _cur.substring(0, _cur.length - 1));
    widget.room?.type(_cur);
  }

  // ------------------------------------------------------------------ görünüm

  static const _present = Color(0xFFB58B1A);

  Widget _tile(String ch, LetterState? st, {bool hint = false}) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final bg = switch (st) {
      LetterState.correct => c.green,
      LetterState.present => _present,
      LetterState.absent => t.colorScheme.surfaceContainerHighest,
      null => Colors.transparent,
    };
    return TweenAnimationBuilder<double>(
      key: ValueKey('$ch$st$hint'),
      tween: Tween(begin: st == null ? 1 : .6, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: st != null
                ? Colors.transparent
                : (ch.isEmpty
                      ? t.colorScheme.outlineVariant
                      : t.colorScheme.primary),
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          child: Text(
            ch.toUpperCase(),
            style: t.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: st == LetterState.correct || st == LetterState.present
                  ? Colors.white
                  : (hint ? t.colorScheme.onSurface.withValues(alpha: .4) : null),
            ),
          ),
        ),
      ),
    );
  }

  Widget _board(PuzzleRound r, double width) {
    final n = r.target.length;
    final size = math.min(52.0, (width - (n - 1) * 6) / n);
    return Column(
      children: [
        for (var row = 0; row < r.maxRows; row++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var k = 0; k < n; k++)
                  Padding(
                    padding: EdgeInsets.only(left: k == 0 ? 0 : 6),
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: _cellAt(r, row, k),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cellAt(PuzzleRound r, int row, int k) {
    if (row < r.rows.length) {
      final g = r.rows[row];
      if (g.isEmpty) return _tile('–', LetterState.absent);
      return _tile(g[k], evalGuess(g, r.target)[k]);
    }
    if (row == r.rows.length && !r.over) {
      if (k < _cur.length) return _tile(_cur[k], null);
      if (r.open.contains(k)) return _tile(r.target[k], null, hint: true);
    }
    return _tile('', null);
  }

  Widget _scoreBox(int i, PuzzleRound r) {
    final t = Theme.of(context);
    final active = !r.over && r.turn == i;
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? t.colorScheme.primaryContainer
              : t.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? t.colorScheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(_player(i), style: t.textTheme.labelMedium),
            Text(
              '${_score[i]}',
              style: t.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _keyboard(double width) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final r = _round!;
    final seen = <String, LetterState>{};
    for (final g in r.rows) {
      if (g.isEmpty) continue;
      final ev = evalGuess(g, r.target);
      for (var i = 0; i < g.length; i++) {
        final old = seen[g[i]];
        if (old == null || ev[i].index > old.index) seen[g[i]] = ev[i];
      }
    }
    final kw = math.min(36.0, (width - 10 * 4) / 10);
    Widget key(String label, VoidCallback f, {double w = 1}) {
      final st = seen[label];
      return Padding(
        padding: const EdgeInsets.all(2),
        child: SizedBox(
          width: kw * w,
          height: 48,
          child: FilledButton(
            style: FilledButton.styleFrom(
              padding: EdgeInsets.zero,
              backgroundColor: switch (st) {
                LetterState.correct => c.green,
                LetterState.present => _present,
                LetterState.absent => t.colorScheme.surfaceContainerLow,
                null => t.colorScheme.surfaceContainerHighest,
              },
              foregroundColor: switch (st) {
                LetterState.correct || LetterState.present => Colors.white,
                LetterState.absent => t.colorScheme.onSurface.withValues(
                  alpha: .35,
                ),
                null => t.colorScheme.onSurface,
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            onPressed: f,
            child: label == '⌫'
                ? const Icon(Icons.backspace_outlined, size: 20)
                : Text(
                    label.length == 1 ? label.toUpperCase() : label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
          ),
        ),
      );
    }

    Widget line(List<Widget> keys) =>
        Row(mainAxisAlignment: MainAxisAlignment.center, children: keys);
    return Column(
      children: [
        line([
          for (final ch in 'qwertyuiop'.split('')) key(ch, () => _type(ch)),
        ]),
        line([
          for (final ch in 'asdfghjkl'.split('')) key(ch, () => _type(ch)),
        ]),
        line([
          key('Gir', _enter, w: 1.5),
          for (final ch in 'zxcvbnm'.split('')) key(ch, () => _type(ch)),
          key('⌫', _back, w: 1.5),
        ]),
      ],
    );
  }

  Widget _intro() {
    final t = Theme.of(context);
    Widget rule(IconData i, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(i, color: t.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
    return GameShell(
      title: 'Kelime bulmaca',
      say: 'İlk harf benden!',
      mood: GhostMood.happy,
      child: ListView(
        children: [
          const SizedBox(height: 8),
          rule(Icons.abc_rounded, '6 İngilizce kelime: 4, 5 ve 6 harfli.'),
          rule(
            Icons.timer_outlined,
            'Her tahmin için ${PuzzleGame.seconds} saniye, kelime için 5 satır.',
          ),
          rule(Icons.star_rounded, 'Erken bilen çok puan alır, final iki kat.'),
          rule(
            Icons.people_alt_rounded,
            'İki kişide süresi dolan sırayı kaptırır. Bilinemeyen kelimeyi '
            'rakip tek atışla kapabilir.',
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => _start(true),
            icon: const Icon(Icons.people_alt_rounded),
            label: const Text('İki kişi (bu telefonda)'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _start(false),
            icon: const Icon(Icons.person_rounded),
            label: const Text('Tek başına'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_duel == null) return _intro();
    final r = _round;
    if (r == null) {
      return const GameShell(
        title: 'Kelime bulmaca',
        child: Center(child: Text('Bu oyun için yeterli kelime yok.')),
      );
    }
    final t = Theme.of(context);
    return GameShell(
      title: 'Kelime bulmaca',
      trailing: '${r.index + 1} / ${_words.length}',
      progress: r.over ? 0 : math.max(0, _left) / PuzzleGame.seconds,
      say: _say,
      mood: _mood,
      child: LayoutBuilder(
        builder: (_, box) => ListView(
          children: [
            if (_duel!)
              Row(
                children: [
                  _scoreBox(0, r),
                  const SizedBox(width: 10),
                  _scoreBox(1, r),
                ],
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                r.over
                    ? '${_word.en} = ${_word.tr}'
                    : [
                        '${math.max(0, _left)} sn',
                        '${r.nextPoints} puanlık',
                        if (!_duel!) 'toplam ${_score[0]}',
                      ].join('  ·  '),
                textAlign: TextAlign.center,
                style: t.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _board(r, box.maxWidth),
            const SizedBox(height: 12),
            if (r.over)
              Center(
                child: FilledButton(
                  onPressed: _next,
                  child: Text(
                    r.index + 1 < _words.length ? 'Sonraki kelime' : 'Sonuç',
                  ),
                ),
              )
            else
              Opacity(
                opacity: _myTurn ? 1 : .35,
                child: _keyboard(box.maxWidth),
              ),
          ],
        ),
      ),
    );
  }
}
