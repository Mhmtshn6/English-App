import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import '../logic/picker.dart';
import '../logic/srs.dart';
import '../logic/themes.dart';
import '../models/word.dart';
import '../services/speech.dart';
import 'common.dart';
import 'ghost.dart';
import 'house_view.dart';

/// Günün görevi: 5 kelime, her biri 3 kez doğru bilinince çini olur.
/// Tur 1 kart, tur 2 anlamını seç, tur 3 İngilizcesini seç.
class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});
  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final _rng = math.Random();
  late List<String> _queue;
  bool _started = false;

  bool _revealed = false;
  List<Word> _options = [];
  String? _picked;

  GhostMood _mood = GhostMood.idle;
  String _say = '';
  Timer? _moodTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final s = AppScope.read(context);
    final task = s.todayTask;
    _queue = [
      for (final id in task.ids)
        if (!task.isDone(id) && s.wordById(id) != null) id,
    ];
    _say = _queue.isEmpty
        ? 'Bugünün görevi zaten tamam!'
        : 'Hadi başlayalım! Her kelimeyi ${HouseRules.correctNeeded} kez bilince evime bir çini koyarız.';
    _prepare();
  }

  @override
  void dispose() {
    _moodTimer?.cancel();
    super.dispose();
  }

  Word? get _current {
    if (_queue.isEmpty) return null;
    return AppScope.read(context).wordById(_queue.first);
  }

  int _round(String id) => AppScope.read(context).todayTask.countOf(id);

  void _prepare() {
    _revealed = false;
    _picked = null;
    final w = _current;
    if (w == null) return;
    final s = AppScope.read(context);
    if (_round(w.id) > 0) {
      _options = [w, ...pickDistractors(w, s.optionPool, 3, rng: _rng)]
        ..shuffle(_rng);
    }
    if (s.settings.tts && _round(w.id) == 0) {
      Speech.say(w.en, online: s.settings.online);
    }
  }

  void _react(GhostMood m, String text) {
    _moodTimer?.cancel();
    setState(() {
      _mood = m;
      _say = text;
    });
    _moodTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _mood = GhostMood.idle);
    });
  }

  void _answer(Grade g) {
    final w = _current!;
    final s = AppScope.read(context);
    final r = s.taskAnswer(w.id, g);
    showEvents(context, r.stats);
    HapticFeedback.selectionClick();
    final task = s.todayTask;
    final left = HouseRules.correctNeeded - task.countOf(w.id);

    setState(() {
      _queue.removeAt(0);
      if (!task.isDone(w.id)) {
        // Aynı kelime hemen değil, birkaç kelime sonra tekrar gelir.
        _queue.insert(math.min(2, _queue.length), w.id);
      }
      _prepare();
    });

    // Bu çiniyle açılan renk temaları (oda ya da ev bittiyse).
    final roomFinished =
        r.task.contains(TaskEvent.roomDone) ||
        r.task.contains(TaskEvent.houseDone);
    final unlocked = roomFinished
        ? palettesUnlockedAt(s.house.roomsDone)
        : const <AppPalette>[];
    final gift = unlocked.isEmpty
        ? ''
        : ' Hediye: ${unlocked.map((p) => p.label).join(', ')} renk teması açıldı, '
              'evden ya da ayarlardan seçebilirsin.';

    if (r.task.contains(TaskEvent.houseDone)) {
      _react(GhostMood.party, 'Evimizi tamamladık! Devamı yakında geliyor.');
      _celebrate(
        'Ev tamam, devamı geliyor!',
        'Bütün odalar çiniyle kaplandı. Yeni katlar yolda; o zamana kadar '
            'kazandığın çiniler çini sandığında birikecek, hiçbiri kaybolmaz.$gift',
      );
    } else if (r.task.contains(TaskEvent.tileStored)) {
      _react(
        GhostMood.party,
        '"${w.en}" çini oldu, sandığa koydum. Sandıkta ${s.house.stored} çini, yeni katı bekliyor!',
      );
    } else if (r.task.contains(TaskEvent.roomDone)) {
      final done =
          HouseRules.rooms[(s.house.roomIndex - 1) % HouseRules.rooms.length];
      _react(
        GhostMood.party,
        '$done tamamlandı! Sıradaki oda: ${s.house.roomName}.',
      );
      _celebrate(
        '$done tamamlandı!',
        'Sıradaki oda: ${s.house.roomName}. Bubu çok mutlu.$gift',
      );
    } else if (r.task.contains(TaskEvent.tilePlaced)) {
      _react(
        GhostMood.party,
        '"${w.en}" artık bir çini! ${s.house.roomName}: ${s.house.tilesInRoom}/${HouseRules.tilesPerRoom}',
      );
    } else if (g == Grade.know) {
      _react(
        GhostMood.happy,
        left == 1
            ? 'Bir doğru daha, "${w.en}" çini oluyor!'
            : 'Bildin! $left doğru kaldı.',
      );
    } else {
      _react(GhostMood.sad, 'Olsun, "${w.en}" birazdan tekrar gelecek.');
    }
  }

  void _pick(Word o) {
    if (_picked != null) return;
    final w = _current!;
    final ok = o.id == w.id;
    setState(() => _picked = o.id);
    if (!ok) HapticFeedback.heavyImpact();
    final st = AppScope.read(context).settings;
    if (st.tts) Speech.say(w.en, online: st.online);
    Future.delayed(Duration(milliseconds: ok ? 700 : 1500), () {
      if (mounted && _current?.id == w.id) {
        _answer(ok ? Grade.know : Grade.dontKnow);
      }
    });
  }

  Future<void> _celebrate(String title, String body) => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      icon: Ghost.of(c, size: 80, mood: GhostMood.party),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(body, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(c);
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const HouseScreen()));
          },
          child: const Text('Evi gör'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Devam'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final task = s.todayTask;
    final w = _current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Günün görevi'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(30),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: _TaskStrip(task: task),
          ),
        ),
      ),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: GhostSays(_say, size: 56, mood: _mood),
              ),
              Expanded(child: w == null ? _done(context) : _body(context, w)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, Word w) {
    final round = _round(w.id);
    final t = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          switch (round) {
            0 => 'Tur 1 / 3 · Biliyor musun?',
            1 => 'Tur 2 / 3 · Anlamını seç',
            _ => 'Tur 3 / 3 · İngilizcesini seç',
          },
          textAlign: TextAlign.center,
          style: t.textTheme.labelLarge?.copyWith(
            color: t.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        if (round == 0) ...[
          TileFrame(
            onTap: _revealed ? null : () => setState(() => _revealed = true),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: WordFace(word: w, revealed: _revealed),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 72,
            child: _revealed
                ? GradeButtons(onGrade: _answer)
                : FilledButton(
                    onPressed: () => setState(() => _revealed = true),
                    child: const Text('Anlamını göster'),
                  ),
          ),
        ] else ...[
          TileFrame(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      round == 1 ? w.en : w.tr,
                      textAlign: TextAlign.center,
                      style: round == 1
                          ? headword(context, size: 36)
                          : t.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                    ),
                  ),
                  if (round == 1) SpeakButton(w.en),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final o in _options) ...[
            _option(context, o, w, english: round == 2),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }

  Widget _option(
    BuildContext context,
    Word o,
    Word target, {
    required bool english,
  }) {
    final c = Cini.of(context);
    final t = Theme.of(context);
    final picked = _picked != null;
    final isTarget = o.id == target.id;
    final chosen = _picked == o.id;
    final Color? bg = !picked
        ? null
        : isTarget
        ? c.green.withValues(alpha: 0.2)
        : chosen
        ? c.bole.withValues(alpha: 0.2)
        : null;
    final Color side = !picked
        ? t.colorScheme.outlineVariant
        : isTarget
        ? c.green
        : chosen
        ? c.bole
        : t.colorScheme.outlineVariant;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: bg,
        side: BorderSide(
          color: side,
          width: picked && (isTarget || chosen) ? 2 : 1,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      onPressed: picked ? () {} : () => _pick(o),
      child: Text(
        english ? o.en : o.tr,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: english
            ? headword(context, size: 22, color: t.colorScheme.onSurface)
            : t.textTheme.titleMedium,
      ),
    );
  }

  Widget _done(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Görev tamam!',
              style: t.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bugün ${s.todayTask.ids.length} kelime çini oldu. Yarın yeni 5 kelime seni bekliyor.',
              textAlign: TextAlign.center,
              style: t.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(240, 56)),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HouseScreen()),
              ),
              icon: const Icon(Icons.home_outlined),
              label: Text('$ghostName\'nun evini gör'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Ana sayfaya dön'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Görevdeki 5 kelimenin durumu: her kelime için 3 küçük karo.
class _TaskStrip extends StatelessWidget {
  final DailyTask task;
  const _TaskStrip({required this.task});
  @override
  Widget build(BuildContext context) {
    final c = Cini.of(context);
    return Row(
      children: [
        for (final (i, id) in task.ids.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: [
                for (var k = 0; k < HouseRules.correctNeeded; k++) ...[
                  if (k > 0) const SizedBox(width: 2),
                  Expanded(
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: task.countOf(id) > k
                            ? (task.isDone(id) ? c.green : c.turquoise)
                            : Theme.of(context).colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Ana sayfadaki "Günün görevi" kartı.
class TaskCard extends StatelessWidget {
  const TaskCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final task = s.todayTask;
    final t = Theme.of(context);
    final c = Cini.of(context);
    final words = s.taskWords;
    final done = task.complete;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  done ? Icons.verified_rounded : Icons.flag_circle_outlined,
                  color: done ? c.green : c.cobalt,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Günün görevi',
                    style: t.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${task.doneCount} / ${task.ids.length} çini',
                  style: t.textTheme.labelLarge?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              done
                  ? 'Bugünkü ${task.ids.length} kelime çini oldu. Yarın yeni görev!'
                  : '${task.ids.length} kelime · her birini ${HouseRules.correctNeeded} kez bil, $ghostName\'nun evine çini olsun.',
              style: t.textTheme.bodySmall?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final w in words)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: task.isDone(w.id)
                        ? Tile(size: 18, glaze: tileGlaze(w.id))
                        : Text(
                            '${task.countOf(w.id)}/${HouseRules.correctNeeded}',
                            style: t.textTheme.labelSmall,
                          ),
                    label: Text(w.en),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: task.progress,
                minHeight: 8,
                color: done ? c.green : c.turquoise,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: words.isEmpty
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            done ? const HouseScreen() : const TaskScreen(),
                      ),
                    ),
              icon: Icon(done ? Icons.home_outlined : Icons.play_arrow_rounded),
              label: Text(
                words.isEmpty
                    ? 'Görev için kelime yok, paket indir'
                    : done
                    ? 'Evi gör'
                    : task.progress > 0
                    ? 'Göreve devam et'
                    : 'Göreve başla',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
