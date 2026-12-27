import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/grammar_world.dart';
import '../logic/pictures.dart';
import '../services/speech.dart';
import '../services/usage.dart';
import 'common.dart';
import 'ghost.dart';
import 'games/game_common.dart';
import 'lives.dart';
import 'quiz_scene.dart';

int islandCount(GrammarIsland i) => i.finale ? 10 : i.steps.length;

/// Adayı geçmek için gereken doğru sayısı: sınavda 8, diğerlerinde %60.
int islandPass(GrammarIsland i) =>
    i.finale ? 8 : (islandCount(i) * 6 + 9) ~/ 10;

bool islandDone(AppState s, GrammarWorld w, int i) {
  final key = w.key(i);
  return s.hasGameBest(key) && s.gameBest(key) >= islandPass(w.islands[i]);
}

/// Adalar sırayla açılır.
bool islandOpen(AppState s, GrammarWorld w, int i) =>
    i == 0 || islandDone(s, w, i - 1) || islandDone(s, w, i);

String islandKindLabel(StepKind k, {bool finale = false}) {
  if (finale) return 'Karışık sorular';
  return switch (k) {
    StepKind.choice => 'Şıklı sorular',
    StepKind.listen => 'Dinleyerek cevapla',
    StepKind.write => 'Yazarak cevapla',
    StepKind.order => 'Cümleyi sıraya diz',
  };
}

String stepId(IslandStep s) => '${s.kind.name}:${s.text}';

/// Sorulara geçmeden tekrar sorulacaklar: bu evrende daha önce yanlış
/// yapılan en eski [max] soru.
List<IslandStep> reviewSteps(AppState s, GrammarWorld w, {int max = 3}) {
  final byId = {
    for (final i in w.islands)
      for (final st in i.steps) stepId(st): st,
  };
  return [for (final id in s.settings.grammarWrong) ?byId[id]]
      .take(max)
      .toList();
}

/// Ada oyunu: şıklı, dinleme, yazma ve cümle sıralama soruları.
class IslandGame extends StatefulWidget {
  final GrammarWorld world;
  final int index;
  const IslandGame(this.world, this.index, {super.key});
  @override
  State<IslandGame> createState() => _IslandGameState();
}

class _IslandGameState extends State<IslandGame> {
  List<IslandStep> _steps = [];
  int _i = 0;
  int _score = 0;

  /// Baştaki tekrar sorularının sayısı (puana sayılmaz).
  int _review = 0;
  int get _total => _steps.length - _review;
  bool _init = false;

  List<String> _opts = [];
  String _right = '';
  int? _picked;
  final _tc = TextEditingController();
  List<(int, String)> _bank = [];
  final List<(int, String)> _put = [];
  bool _checked = false;
  bool _ok = false;
  String _say = '';
  GhostMood _mood = GhostMood.idle;

  GrammarIsland get _isl => widget.world.islands[widget.index];
  IslandStep get _st => _steps[_i];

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
    _tc.dispose();
    super.dispose();
  }

  List<IslandStep> _build() {
    final r = math.Random();
    if (!_isl.finale) return [..._isl.steps]..shuffle(r);
    final all = [for (final x in widget.world.islands) ...x.steps];
    List<IslandStep> pick(StepKind k, int n) =>
        (all.where((e) => e.kind == k).toList()..shuffle(r)).take(n).toList();
    return [
      ...pick(StepKind.choice, 3),
      ...pick(StepKind.listen, 2),
      ...pick(StepKind.write, 3),
      ...pick(StepKind.order, 2),
    ]..shuffle(r);
  }

  void _start() {
    final old = reviewSteps(AppScope.read(context), widget.world);
    _review = old.length;
    _steps = [...old, ..._build()];
    _i = 0;
    _score = 0;
    _load();
  }

  void _load() {
    final st = _st;
    _picked = null;
    _checked = false;
    _ok = false;
    _tc.clear();
    _put.clear();
    final r = math.Random();
    switch (st.kind) {
      case StepKind.choice:
      case StepKind.listen:
        _right = st.opts.first;
        _opts = [...st.opts]..shuffle(r);
      case StepKind.write:
        break;
      case StepKind.order:
        final w = st.text.split(' ');
        _bank = [for (var k = 0; k < w.length; k++) (k, w[k])]..shuffle(r);
    }
    _say = switch (st.kind) {
      StepKind.choice => 'Doğru seçeneği bul.',
      StepKind.listen => 'Dinle ve duyduğunu seç.',
      StepKind.write => 'Boşluğa doğru kelimeyi yaz.',
      StepKind.order => 'Kelimelere dokunarak cümleyi kur.',
    };
    if (_i < _review) _say = 'Önce tekrar: bunu kaçırmıştın.';
    _mood = GhostMood.idle;
    setState(() {});
    if (st.kind == StepKind.listen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _speak());
    }
  }

  void _speak() {
    if (!mounted) return;
    final s = AppScope.read(context);
    Speech.say(_st.text, online: s.settings.online);
  }

  static String _norm(String x) => x
      .toLowerCase()
      .replaceAll('’', "'")
      .replaceAll(RegExp(r'[.?!]+$'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  Future<void> _resolve(bool ok, String right) async {
    final s = AppScope.read(context);
    s.markGrammar(stepId(_st), ok);
    final at = '${widget.world.id}_${widget.index + 1}';
    Usage.event('${ok ? 'q.ok' : 'q.no'}:$at');
    if (!ok) Usage.event('qtext:$at ${stepId(_st)}');
    if (ok) {
      if (_i >= _review) _score++;
      s.gameCorrect();
      HapticFeedback.selectionClick();
      _say = praise();
      _mood = GhostMood.happy;
    } else {
      HapticFeedback.heavyImpact();
      _say = 'Olsun, bir dahaki sefere!';
      _mood = GhostMood.sad;
      await s.loseLife();
      if (!mounted) return;
    }
    setState(() {
      _checked = true;
      _ok = ok;
    });
    await Future<void>.delayed(Duration(milliseconds: ok ? 1000 : 2200));
    if (!mounted) return;
    if (_i + 1 >= _steps.length) {
      await _finish();
      return;
    }
    if (s.grammarLives == 0) {
      await showOutOfLives(context);
      return;
    }
    _i++;
    _load();
  }

  Future<void> _finish() async {
    final s = AppScope.read(context);
    final key = widget.world.key(widget.index);
    final rec = await s.gameFinished(key, _score);
    if (!mounted) return;
    final passed = _score >= islandPass(_isl);
    Usage.event(
      '${passed ? 'isl.pass' : 'isl.fail'}:${widget.world.id}_${widget.index + 1}',
    );
    final again = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        icon: Center(
          heightFactor: 1,
          child: Ghost.of(
            c,
            size: 80,
            mood: passed ? GhostMood.party : GhostMood.sad,
          ),
        ),
        title: Text('$_score / $_total', textAlign: TextAlign.center),
        content: Text(
          [
            if (rec && passed) 'Yeni rekor!',
            passed
                ? (_isl.finale
                      ? '${widget.world.title} evrenini tamamladın!'
                      : 'Ada tamam, sıradaki açıldı.')
                : 'Geçmek için ${islandPass(_isl)} doğru gerekiyor.',
          ].join('\n'),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Tekrar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Haritaya dön'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (s.grammarLives == 0) {
      await showOutOfLives(context);
    } else if (again == true) {
      _start();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _pick(int k) {
    if (_checked || _picked != null) return;
    setState(() => _picked = k);
    _resolve(_opts[k] == _right, _right);
  }

  void _checkWrite() {
    if (_checked) return;
    final a = _norm(_tc.text);
    if (a.isEmpty) return;
    FocusScope.of(context).unfocus();
    final st = _st;
    _resolve(st.answers.any((x) => _norm(x) == a), st.answers.first);
  }

  void _checkOrder() {
    if (_checked) return;
    final st = _st;
    final ok = [for (final p in _put) p.$2].join(' ') == st.text;
    _resolve(ok, st.text);
  }

  Widget _chip(
    String text,
    VoidCallback? f,
    ThemeData t, {
    bool placed = false,
  }) {
    return Material(
      color: placed
          ? t.colorScheme.primaryContainer
          : t.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: f,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            text,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final st = _st;
    final body = <Widget>[];
    switch (st.kind) {
      case StepKind.choice:
        body.add(
          QuestionCard(
            picture: pictureFor(st.text),
            children: [
              Text(
                st.text,
                textAlign: TextAlign.center,
                style: t.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
        body.add(const SizedBox(height: 16));
        for (var k = 0; k < _opts.length; k++) {
          body.add(
            OptionTile(
              letter: 'ABCD'[k],
              text: _opts[k],
              color: _picked == null
                  ? null
                  : (_opts[k] == _right
                        ? c.green
                        : (k == _picked ? c.bole : null)),
              onTap: _picked == null ? () => _pick(k) : null,
            ),
          );
          body.add(const SizedBox(height: 10));
        }
      case StepKind.listen:
        body.add(
          QuestionCard(
            children: [
              IconButton.filledTonal(
                iconSize: 44,
                onPressed: _speak,
                icon: const Icon(Icons.volume_up_rounded),
                tooltip: 'Tekrar dinle',
              ),
              const SizedBox(height: 8),
              Text('Ne duydun?', style: t.textTheme.titleMedium),
            ],
          ),
        );
        body.add(const SizedBox(height: 16));
        for (var k = 0; k < _opts.length; k++) {
          body.add(
            OptionTile(
              letter: 'ABCD'[k],
              text: _opts[k],
              color: _picked == null
                  ? null
                  : (_opts[k] == _right
                        ? c.green
                        : (k == _picked ? c.bole : null)),
              onTap: _picked == null ? () => _pick(k) : null,
            ),
          );
          body.add(const SizedBox(height: 10));
        }
      case StepKind.write:
        body.add(
          QuestionCard(
            picture: pictureFor(st.text),
            children: [
              Text(
                st.text,
                textAlign: TextAlign.center,
                style: t.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (st.tr != null) ...[
                const SizedBox(height: 8),
                Text(
                  st.tr!,
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        );
        body.add(const SizedBox(height: 16));
        body.add(
          TextField(
            controller: _tc,
            enabled: !_checked,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _checkWrite(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: 'Cevabını yaz',
              filled: _checked,
              fillColor: _checked
                  ? (_ok
                        ? c.green.withValues(alpha: .25)
                        : c.bole.withValues(alpha: .25))
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        );
        body.add(const SizedBox(height: 14));
        body.add(
          Center(
            child: FilledButton(
              onPressed: _checked ? null : _checkWrite,
              child: const Text('Kontrol et'),
            ),
          ),
        );
      case StepKind.order:
        body.add(
          Text(
            st.tr ?? '',
            textAlign: TextAlign.center,
            style: t.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        );
        body.add(const SizedBox(height: 14));
        body.add(
          Container(
            constraints: const BoxConstraints(minHeight: 96),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _checked
                  ? (_ok
                        ? c.green.withValues(alpha: .25)
                        : c.bole.withValues(alpha: .25))
                  : t.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.colorScheme.outlineVariant, width: 2),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in _put)
                  _chip(
                    p.$2,
                    _checked
                        ? null
                        : () => setState(() {
                            _put.remove(p);
                            _bank.add(p);
                          }),
                    t,
                    placed: true,
                  ),
              ],
            ),
          ),
        );
        body.add(const SizedBox(height: 18));
        body.add(
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final p in _bank)
                _chip(
                  p.$2,
                  _checked
                      ? null
                      : () => setState(() {
                          _bank.remove(p);
                          _put.add(p);
                        }),
                  t,
                ),
            ],
          ),
        );
        body.add(const SizedBox(height: 22));
        body.add(
          Center(
            child: FilledButton(
              onPressed: _put.length == st.text.split(' ').length && !_checked
                  ? _checkOrder
                  : null,
              child: const Text('Kontrol et'),
            ),
          ),
        );
    }
    if (_checked) {
      final right = switch (st.kind) {
        StepKind.write => st.answers.first,
        StepKind.order => st.text,
        _ => _right,
      };
      body.add(const SizedBox(height: 16));
      body.add(
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: (_ok ? c.green : c.bole).withValues(alpha: .14),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _ok ? c.green : c.bole),
          ),
          child: Row(
            children: [
              Icon(
                _ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: _ok ? c.green : c.bole,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _ok ? 'Doğru!' : 'Doğrusu: $right',
                  style: t.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return QuizScene(
      title: _isl.name,
      counter: _i < _review
          ? 'Tekrar ${_i + 1} / $_review'
          : '${_i - _review + 1} / $_total',
      current: _i,
      total: _steps.length,
      say: _say,
      mood: _mood,
      variant: widget.index,
      finale: _isl.finale,
      children: body,
    );
  }
}
