import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/grammar_world.dart';
import '../services/speech.dart';
import 'common.dart';
import 'ghost.dart';
import 'games/game_common.dart';

/// Ada kapısı: adın, kısa bilgi ve Başla düğmesi.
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
    return Scaffold(
      appBar: AppBar(title: Text('${index + 1}. ${isl.name}')),
      body: Readable(
        max: 560,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Ghost.of(context, size: 96, mood: GhostMood.happy),
            ),
            const SizedBox(height: 16),
            Text(
              islandKindLabel(isl.kind, finale: isl.finale),
              textAlign: TextAlign.center,
              style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary),
            ),
            const SizedBox(height: 8),
            Text(
              isl.tip,
              textAlign: TextAlign.center,
              style: t.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 12),
            Text(
              s.hasGameBest(key)
                  ? 'En iyi: ${s.gameBest(key)} / $n'
                  : '$n soru',
              textAlign: TextAlign.center,
              style: t.textTheme.bodyMedium?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => IslandGame(world, index)),
              ),
              icon: const Icon(Icons.flight_takeoff_rounded),
              label: const Text('Başla'),
            ),
          ],
        ),
      ),
    );
  }
}

int islandCount(GrammarIsland i) => i.finale ? 10 : i.steps.length;

String islandKindLabel(StepKind k, {bool finale = false}) {
  if (finale) return 'Final adası';
  return switch (k) {
    StepKind.choice => 'Şıklı ada',
    StepKind.listen => 'Dinleme adası',
    StepKind.write => 'Yazma adası',
    StepKind.order => 'Cümle adası',
  };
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
    _steps = _build();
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
    if (ok) {
      _score++;
      s.gameCorrect();
      HapticFeedback.selectionClick();
      _say = praise();
      _mood = GhostMood.happy;
    } else {
      HapticFeedback.heavyImpact();
      _say = 'Olsun, doğrusu: $right';
      _mood = GhostMood.sad;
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
    _i++;
    _load();
  }

  Future<void> _finish() async {
    final s = AppScope.read(context);
    final key = widget.world.key(widget.index);
    final rec = await s.gameFinished(key, _score);
    if (!mounted) return;
    await showGameEnd(
      context,
      title: '$_score / ${_steps.length}',
      line: rec ? null : 'Rekorun: ${s.gameBest(key)}',
      record: rec,
      onAgain: _start,
    );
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

  Widget _chip(String text, VoidCallback? f, ThemeData t, {bool placed = false}) {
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

  Widget _card(ThemeData t, List<Widget> kids) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: t.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(children: kids),
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final st = _st;
    final body = <Widget>[];
    switch (st.kind) {
      case StepKind.choice:
        body.add(
          _card(t, [
            Text(
              st.text,
              textAlign: TextAlign.center,
              style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ]),
        );
        body.add(const SizedBox(height: 16));
        for (var k = 0; k < _opts.length; k++) {
          body.add(
            OptionTile(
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
          _card(t, [
            IconButton.filledTonal(
              iconSize: 44,
              onPressed: _speak,
              icon: const Icon(Icons.volume_up_rounded),
              tooltip: 'Tekrar dinle',
            ),
            const SizedBox(height: 8),
            Text('Ne duydun?', style: t.textTheme.titleMedium),
          ]),
        );
        body.add(const SizedBox(height: 16));
        for (var k = 0; k < _opts.length; k++) {
          body.add(
            OptionTile(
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
          _card(t, [
            Text(
              st.text,
              textAlign: TextAlign.center,
              style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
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
          ]),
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
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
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
            style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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
    return GameShell(
      title: _isl.name,
      trailing: '${_i + 1} / ${_steps.length}',
      progress: _i / _steps.length,
      say: _say,
      mood: _mood,
      child: ListView(children: body),
    );
  }
}
