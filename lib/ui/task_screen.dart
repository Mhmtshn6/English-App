import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import '../logic/daily_task.dart';
import '../logic/picker.dart';
import '../logic/srs.dart';
import '../logic/themes.dart';
import '../models/word.dart';
import 'like_flow.dart';
import '../services/speech.dart';
import 'common.dart';
import 'ghost.dart';
import 'house_view.dart';
import 'room_scene.dart';

/// Günün görevi: 3 kelime ve 2 cümle (2 kelime ve 1 cümle zor). Her madde
/// 3 kez doğru bilinince çini olur. Soru tipi her turda karışık gelir:
/// anlamını seç, İngilizcesini seç ya da yaz, boşluk doldur, cümleyi diz.
class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});
  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final _rng = math.Random();
  late List<String> _queue;
  bool _started = false;

  TaskQ _type = TaskQ.card;
  final Map<String, TaskQ> _last = {};

  bool _revealed = false;

  /// Çoktan seçmeli: seçenekler, doğru olan ve seçilen.
  List<String> _options = [];
  String _correct = '';
  String? _picked;

  /// Yazma sorusu.
  final _spell = TextEditingController();
  final _spellFocus = FocusNode();

  /// Cümle dizme: kalan kelimeler (karışık) ve dizilenler (sıra numaralı).
  List<(int, String)> _bank = [];
  List<(int, String)> _placed = [];

  /// Yazma ya da dizme sonucu (null: henüz kontrol edilmedi).
  bool? _result;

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
        : 'Bugün zor bir görev var: 3 kelime, 2 cümle. Her birini '
              '${HouseRules.correctNeeded} kez bilince evime bir çini koyarız.';
    _prepare();
  }

  @override
  void dispose() {
    _moodTimer?.cancel();
    _spell.dispose();
    _spellFocus.dispose();
    super.dispose();
  }

  Word? get _current {
    if (_queue.isEmpty) return null;
    return AppScope.read(context).wordById(_queue.first);
  }

  int _round(String id) => AppScope.read(context).todayTask.countOf(id);

  /// Kutlama mesajlarında maddenin adı.
  String _name(Word w) =>
      AppScope.read(context).isSentence(w.id) ? 'Bu cümle' : '"${w.en}"';

  void _prepare() {
    _revealed = false;
    _picked = null;
    _result = null;
    _spell.clear();
    final w = _current;
    if (w == null) return;
    final s = AppScope.read(context);
    final meta = s.taskMeta(w.id);
    _type = nextQuestion(meta, _round(w.id), _last[w.id], _rng);
    _last[w.id] = _type;

    List<String> withAnswer(String answer, Iterable<String> others) {
      final seen = {answer.toLowerCase()};
      final list = [
        answer,
        ...others
            .where((o) => o.isNotEmpty && seen.add(o.toLowerCase()))
            .take(3),
      ];
      return list..shuffle(_rng);
    }

    List<Word> wordPool() => [...s.taskPool.words, ...s.optionPool];
    List<Word> otherSentences() {
      final hard = meta?.hard ?? false;
      final all = [
        for (final x in s.taskPool.sentences)
          if (x.id != w.id) x,
      ]..shuffle(_rng);
      // Aynı zorluktakiler önce: seçenekler birbirine benzesin.
      all.sort(
        (a, b) => ((s.taskMeta(a.id)?.hard ?? false) == hard ? 0 : 1).compareTo(
          (s.taskMeta(b.id)?.hard ?? false) == hard ? 0 : 1,
        ),
      );
      return all;
    }

    switch (_type) {
      case TaskQ.meaning:
        _correct = w.tr;
        _options = withAnswer(
          w.tr,
          pickDistractors(w, wordPool(), 6, rng: _rng).map((d) => d.tr),
        );
      case TaskQ.english:
        _correct = w.en;
        _options = withAnswer(
          w.en,
          pickDistractors(w, wordPool(), 6, rng: _rng).map((d) => d.en),
        );
      case TaskQ.translation:
        _correct = w.tr;
        _options = withAnswer(w.tr, otherSentences().map((x) => x.tr));
      case TaskQ.blank:
        final key = meta?.key ?? '';
        _correct = key;
        _options = withAnswer(key, [
          for (final x in otherSentences()) s.taskMeta(x.id)?.key ?? '',
        ]);
      case TaskQ.order:
        final tokens = sentenceTokens(w.en);
        var shuffled = [for (final (i, t) in tokens.indexed) (i, t)];
        for (var k = 0; k < 5; k++) {
          shuffled.shuffle(_rng);
          if (!orderMatches([for (final x in shuffled) x.$2], w.en)) break;
        }
        _bank = shuffled;
        _placed = [];
      case TaskQ.spell:
      case TaskQ.card:
        break;
    }
    if (s.settings.tts && (_type == TaskQ.card || _type == TaskQ.meaning)) {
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
    showConfusionTip(context, s.takeConfusion());
    HapticFeedback.selectionClick();
    final task = s.todayTask;
    final left = HouseRules.correctNeeded - task.countOf(w.id);

    setState(() {
      _queue.removeAt(0);
      if (!task.isDone(w.id)) {
        // Aynı madde hemen değil, birkaç soru sonra tekrar gelir.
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
        '${_name(w)} çini oldu, sandığa koydum. Sandıkta ${s.house.stored} çini, yeni katı bekliyor!',
      );
    } else if (r.task.contains(TaskEvent.roomDone)) {
      final done =
          HouseRules.rooms[(s.house.roomIndex - 1) % HouseRules.rooms.length];
      _react(
        GhostMood.party,
        '$done tamamlandı! Sıradaki oda: ${s.house.roomName}.',
      );
      // Oda bitince (mutlu an) seyrek olarak mağaza puanı istenir.
      _celebrate(
        '$done tamamlandı!',
        'Sıradaki oda: ${s.house.roomName}. $ghostName çok mutlu.$gift',
      ).then((_) {
        if (mounted) maybeAskLike(context);
      });
    } else if (r.task.contains(TaskEvent.tilePlaced)) {
      _react(
        GhostMood.party,
        '${_name(w)} artık bir çini! ${s.house.roomName}: ${s.house.tilesInRoom}/${HouseRules.tilesPerRoom}',
      );
    } else if (g == Grade.know) {
      _react(
        GhostMood.happy,
        left == 1
            ? 'Bir doğru daha, ${_name(w)} çini oluyor!'
            : 'Bildin! $left doğru kaldı.',
      );
    } else {
      _react(GhostMood.sad, 'Olsun, ${_name(w)} birazdan tekrar gelecek.');
    }
  }

  /// Sonucu gösterip kısa bir süre sonra sıradaki soruya geçer.
  void _finish(bool ok) {
    final w = _current!;
    if (!ok) HapticFeedback.heavyImpact();
    final s = AppScope.read(context);
    if (s.settings.tts) {
      if (s.isSentence(w.id)) {
        Speech.sayTts(w.en);
      } else {
        Speech.say(w.en, online: s.settings.online);
      }
    }
    Future.delayed(Duration(milliseconds: ok ? 800 : 2200), () {
      if (mounted && _current?.id == w.id) {
        _answer(ok ? Grade.know : Grade.dontKnow);
      }
    });
  }

  void _pick(String o) {
    if (_picked != null) return;
    setState(() => _picked = o);
    _finish(o == _correct);
  }

  void _checkSpell() {
    if (_result != null) return;
    final w = _current!;
    if (_spell.text.trim().isEmpty) return;
    final ok = spellMatches(w.en, _spell.text);
    setState(() => _result = ok);
    _finish(ok);
  }

  void _place((int, String) t) {
    if (_result != null) return;
    final w = _current!;
    setState(() {
      _bank.remove(t);
      _placed.add(t);
    });
    if (_bank.isEmpty) {
      final ok = orderMatches([for (final x in _placed) x.$2], w.en);
      setState(() => _result = ok);
      _finish(ok);
    }
  }

  void _unplace((int, String) t) {
    if (_result != null) return;
    setState(() {
      _placed.remove(t);
      _bank.add(t);
    });
  }

  Future<void> _celebrate(String title, String body) => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      icon: Center(
        heightFactor: 1,
        child: Ghost.of(c, size: 80, mood: GhostMood.party),
      ),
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
              // Çini oturunca odada görünür: yeni çini yukarıdan düşer.
              if (!s.house.complete && MediaQuery.sizeOf(context).height > 680)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Center(
                    child: SizedBox(
                      width: 190,
                      child: RoomScene(
                        room: s.house.roomIndex,
                        tiles: s.house.roomTiles(s.house.roomIndex),
                        current: true,
                      ),
                    ),
                  ),
                ),
              Expanded(child: w == null ? _done(context) : _body(context, w)),
            ],
          ),
        ),
      ),
    );
  }

  static String _typeLabel(TaskQ q) => switch (q) {
    TaskQ.card => 'Biliyor musun?',
    TaskQ.meaning => 'Anlamını seç',
    TaskQ.english => 'İngilizcesini seç',
    TaskQ.spell => 'İngilizcesini yaz',
    TaskQ.translation => 'Doğru çeviriyi seç',
    TaskQ.blank => 'Boşluğu doldur',
    TaskQ.order => 'Cümleyi doğru sıraya diz',
  };

  Widget _body(BuildContext context, Word w) {
    final s = AppScope.of(context);
    final meta = s.taskMeta(w.id);
    final round = _round(w.id);
    final t = Theme.of(context);
    final c = Cini.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                'Tur ${round + 1} / ${HouseRules.correctNeeded} · ${_typeLabel(_type)}',
                textAlign: TextAlign.center,
                style: t.textTheme.labelLarge?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (meta?.hard ?? false) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: c.bole.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Zor',
                  style: t.textTheme.labelSmall?.copyWith(
                    color: c.bole,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        ...switch (_type) {
          TaskQ.card => _cardQ(context, w),
          TaskQ.meaning => _choiceQ(
            context,
            prompt: _promptWord(context, w),
            english: false,
          ),
          TaskQ.english => _choiceQ(
            context,
            prompt: _promptText(context, w.tr),
            english: true,
          ),
          TaskQ.translation => _choiceQ(
            context,
            prompt: _promptSentence(context, w.en, speak: true),
            english: false,
          ),
          TaskQ.blank => _choiceQ(
            context,
            prompt: Column(
              children: [
                _promptSentence(context, blankSentence(w.en, meta?.key ?? '')),
                const SizedBox(height: 8),
                Text(
                  w.tr,
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            english: true,
          ),
          TaskQ.spell => _spellQ(context, w),
          TaskQ.order => _orderQ(context, w),
        },
      ],
    );
  }

  Widget _frame(Widget child) => TileFrame(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: child,
    ),
  );

  Widget _promptWord(BuildContext context, Word w) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Flexible(
        child: Text(
          w.en,
          textAlign: TextAlign.center,
          style: headword(context, size: 34),
        ),
      ),
      SpeakButton(w.en),
    ],
  );

  Widget _promptText(BuildContext context, String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.headlineSmall
        ?.copyWith(fontWeight: FontWeight.w800),
  );

  Widget _promptSentence(
    BuildContext context,
    String text, {
    bool speak = false,
  }) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Flexible(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: headword(context, size: 24),
        ),
      ),
      if (speak)
        IconButton(
          tooltip: 'Dinle',
          onPressed: () => Speech.sayTts(text),
          icon: const Icon(Icons.volume_up_rounded),
        ),
    ],
  );

  List<Widget> _cardQ(BuildContext context, Word w) => [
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
  ];

  List<Widget> _choiceQ(
    BuildContext context, {
    required Widget prompt,
    required bool english,
  }) => [
    _frame(prompt),
    const SizedBox(height: 14),
    for (final o in _options) ...[
      _option(context, o, english: english),
      const SizedBox(height: 8),
    ],
  ];

  Color? _feedbackColor(BuildContext context) {
    final c = Cini.of(context);
    return switch (_result) {
      true => c.green,
      false => c.bole,
      null => null,
    };
  }

  List<Widget> _spellQ(BuildContext context, Word w) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final color = _feedbackColor(context);
    return [
      _frame(
        Column(
          children: [
            _promptText(context, w.tr),
            const SizedBox(height: 10),
            Text(
              spellHint(w.en),
              textAlign: TextAlign.center,
              style: t.textTheme.titleMedium?.copyWith(
                letterSpacing: 1.5,
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _spell,
        focusNode: _spellFocus,
        autofocus: true,
        enabled: _result == null,
        autocorrect: false,
        enableSuggestions: false,
        textCapitalization: TextCapitalization.none,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _checkSpell(),
        style: headword(context, size: 24, color: t.colorScheme.onSurface),
        decoration: InputDecoration(
          hintText: 'İngilizcesini yaz',
          enabledBorder: color == null
              ? null
              : OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color, width: 2),
                ),
          disabledBorder: color == null
              ? null
              : OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color, width: 2),
                ),
        ),
      ),
      const SizedBox(height: 10),
      if (_result == null)
        FilledButton(onPressed: _checkSpell, child: const Text('Kontrol et'))
      else
        Text(
          _result! ? 'Doğru!' : 'Doğrusu: ${w.en}',
          textAlign: TextAlign.center,
          style: t.textTheme.titleMedium?.copyWith(
            color: _result! ? c.green : c.bole,
            fontWeight: FontWeight.w800,
          ),
        ),
    ];
  }

  List<Widget> _orderQ(BuildContext context, Word w) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final color = _feedbackColor(context);
    final end = sentenceEnd(w.en);
    Widget chip((int, String) x, {required bool placed}) => ActionChip(
      label: Text(x.$2, style: const TextStyle(fontSize: 17)),
      onPressed: placed ? () => _unplace(x) : () => _place(x),
      backgroundColor: placed ? t.colorScheme.primaryContainer : null,
    );
    return [
      _frame(_promptText(context, w.tr)),
      const SizedBox(height: 14),
      Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color ?? t.colorScheme.outlineVariant,
            width: color == null ? 1 : 2,
          ),
        ),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (_placed.isEmpty)
              Text(
                'Kelimelere sırayla dokun',
                style: t.textTheme.bodyMedium?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            for (final x in _placed) chip(x, placed: true),
            if (_placed.isNotEmpty && end.isNotEmpty)
              Text(end, style: t.textTheme.titleLarge),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: [for (final x in _bank) chip(x, placed: false)],
      ),
      if (_result == false) ...[
        const SizedBox(height: 12),
        Text(
          'Doğrusu: ${w.en}',
          textAlign: TextAlign.center,
          style: t.textTheme.titleMedium?.copyWith(
            color: c.bole,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ];
  }

  Widget _option(BuildContext context, String o, {required bool english}) {
    final c = Cini.of(context);
    final t = Theme.of(context);
    final picked = _picked != null;
    final isTarget = o == _correct;
    final chosen = _picked == o;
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      onPressed: picked ? () {} : () => _pick(o),
      child: Text(
        o,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: english
            ? headword(context, size: 22, color: t.colorScheme.onSurface)
            : t.textTheme.titleMedium,
      ),
    );
  }

  Widget _done(BuildContext context) {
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
              'Bugünün 3 kelimesi ve 2 cümlesi çini oldu. Yarın yeni bir görev seni bekliyor.',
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

/// Görevdeki 5 maddenin durumu: her biri için 3 küçük karo.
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
                  ? 'Bugünün görevi çini oldu. Yarın yeni görev!'
                  : s.taskPool.isEmpty
                  ? '${task.ids.length} kelime · her birini'
                        ' ${HouseRules.correctNeeded} kez bil, çini olsun.'
                  : '3 kelime, 2 cümle · zor sorular · her birini'
                        ' ${HouseRules.correctNeeded} kez bil, çini olsun.',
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
                    label: Text(s.isSentence(w.id) ? 'Cümle' : w.en),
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
