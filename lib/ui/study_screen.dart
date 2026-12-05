import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/groups.dart';
import '../logic/picker.dart';
import '../logic/srs.dart';
import '../models/word.dart';
import '../services/speech.dart';
import 'common.dart';
import 'ghost.dart';
import 'word_details.dart';

enum StudyMode { cards, quiz, reverseQuiz, typing, cloze, listening }

extension StudyModeX on StudyMode {
  String get title => switch (this) {
    StudyMode.cards => 'Kartlar',
    StudyMode.quiz => 'Quiz: anlamı ne?',
    StudyMode.reverseQuiz => 'Quiz: İngilizcesi ne?',
    StudyMode.typing => 'Yazarak öğren',
    StudyMode.cloze => 'Boşluk doldurma',
    StudyMode.listening => 'Dinle ve seç',
  };
}

class StudyScreen extends StatefulWidget {
  final StudyMode mode;
  final int size;

  /// Yalnızca bu kelimelerden çalış (ör. tek bir paket veya zor kelimeler).
  final List<Word>? pool;
  final String? poolTitle;

  /// Bir çalışma grubundan çalış (Yeni / Zorlandıklarım / Tekrar).
  final WordGroup? group;
  const StudyScreen({
    super.key,
    required this.mode,
    this.size = 10,
    this.pool,
    this.poolTitle,
    this.group,
  });

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  final _rng = math.Random();
  late List<Word> _queue;
  final List<Grade> _grades = [];
  // Oturum şeridi: başta belirlenen N kelime = N karo; tekrar sorulan kelime kendi karosunu yeniden sırlar.
  late final List<String> _order;
  final Map<String, Grade> _slot = {};
  int _right = 0;
  bool _started = false;
  bool _revealed = false;

  // quiz
  List<Word> _options = [];
  String? _picked;

  // Bubu'nun tepkisi
  GhostMood _mood = GhostMood.idle;
  Timer? _moodTimer;

  void _react(Grade g) {
    _moodTimer?.cancel();
    setState(
      () => _mood = switch (g) {
        Grade.know => GhostMood.happy,
        Grade.unsure => GhostMood.idle,
        Grade.dontKnow => GhostMood.sad,
      },
    );
    _moodTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _mood = GhostMood.idle);
    });
  }

  // typing
  final _input = TextEditingController();
  final _focus = FocusNode();
  Grade? _typedGrade;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      final s = AppScope.read(context);
      final g = widget.group;
      _queue = g != null
          ? s.groupWords(g).take(widget.size).toList()
          : widget.pool != null && widget.pool!.length <= widget.size
          ? [...widget.pool!]
          : s.nextCards(widget.size, extra: true, pool: widget.pool);
      _order = [for (final w in _queue) w.id];
      _prepare();
    }
  }

  @override
  void dispose() {
    _moodTimer?.cancel();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  Word? get _current => _queue.isEmpty ? null : _queue.first;

  void _prepare() {
    _revealed = false;
    _picked = null;
    _typedGrade = null;
    _input.clear();
    final w = _current;
    if (w == null) return;
    final s = AppScope.read(context);
    if (widget.mode != StudyMode.cards && widget.mode != StudyMode.typing) {
      _options = [w, ...pickDistractors(w, s.optionPool, 3, rng: _rng)]
        ..shuffle(_rng);
    }
    if (widget.mode == StudyMode.typing) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _focus.requestFocus(),
      );
    }
    if (widget.mode == StudyMode.listening) {
      // Dinleme modunda ses her zaman çalınır.
      Speech.say(w.en, online: s.settings.online);
    } else if (widget.mode == StudyMode.cards && s.settings.tts) {
      Speech.say(w.en, online: s.settings.online);
    }
  }

  void _grade(Grade g) {
    final w = _current!;
    final s = AppScope.read(context);
    final events = s.answer(w.id, g);
    _react(g);
    showEvents(context, events);
    showConfusionTip(context, s.takeConfusion());
    HapticFeedback.selectionClick();
    setState(() {
      _queue.removeAt(0);
      _grades.add(g);
      _slot[w.id] = g;
      if (g == Grade.know) _right++;
      // Bilinmeyen kelime oturum içinde tekrar sorulur.
      if (g == Grade.dontKnow) _queue.insert(math.min(3, _queue.length), w);
      _prepare();
    });
  }

  void _pick(Word o) {
    if (_picked != null) return;
    final ok = o.id == _current!.id;
    setState(() => _picked = o.id);
    _react(ok ? Grade.know : Grade.dontKnow);
    if (!ok) HapticFeedback.heavyImpact();
    final st = AppScope.read(context).settings;
    if (st.tts) Speech.say(_current!.en, online: st.online);
  }

  void _checkTyped() {
    if (_typedGrade != null) return;
    setState(() => _typedGrade = gradeTyped(_input.text, _current!.en));
    _react(_typedGrade!);
    final st = AppScope.read(context).settings;
    if (st.tts) Speech.say(_current!.en, online: st.online);
  }

  @override
  Widget build(BuildContext context) {
    final w = _current;
    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Ghost.of(context, size: 30, mood: _mood),
          ),
        ],
        title: Text(switch (widget.group?.title ?? widget.poolTitle) {
          null => widget.mode.title,
          final t => '$t · ${widget.mode.title}',
        }),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: _SessionStrip(slots: [for (final id in _order) _slot[id]]),
          ),
        ),
      ),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: w == null ? _summary(context) : _body(context, w),
        ),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final empty = _grades.isEmpty;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (empty)
              Icon(Icons.check_circle_outline_rounded, size: 56, color: c.green)
            else
              Wrap(
                spacing: 4,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  for (final id in _order)
                    Tile(
                      size: 28,
                      glaze: _slot[id] == null
                          ? null
                          : _gradePigment(_slot[id]!),
                    ),
                ],
              ),
            const SizedBox(height: 20),
            Text(
              empty ? 'Şimdilik çalışacak kelime yok' : 'Oturum bitti',
              textAlign: TextAlign.center,
              style: t.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (empty)
              Text(
                switch (widget.group) {
                  WordGroup.fresh =>
                    'Seçili seviyelerdeki tüm kelimeleri gördün. '
                        'Ayarlardan yeni bir seviye aç veya paket indir.',
                  WordGroup.struggling =>
                    'Zorlandığın kelime kalmadı. Harika! '
                        'Yeni kelimelere geçebilirsin.',
                  WordGroup.review => 'Henüz hiç kelime görmedin. Önce "Yeni kelimeler" ile başla.',
                  null =>
                    'Bugünkü yeni kelime hakkını doldurdun ve tekrarı gelen kelime yok. '
                        'Yeni kelimeler grubundan devam edebilirsin.',
                },
                textAlign: TextAlign.center,
                style: t.textTheme.bodyLarge,
              )
            else
              Text(
                '${_grades.length} cevap, $_right tanesini bildin.\n'
                'Bugün ${s.todayCount} / ${s.settings.dailyGoal} · seri ${s.streak} gün',
                textAlign: TextAlign.center,
                style: t.textTheme.bodyLarge,
              ),
            const SizedBox(height: 28),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(240, 56)),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => StudyScreen(
                    mode: widget.mode,
                    size: widget.size,
                    group: widget.group,
                    pool: widget.group == null ? widget.pool : null,
                    poolTitle: widget.poolTitle,
                  ),
                ),
              ),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Devam et'),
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

  Widget _body(BuildContext context, Word w) => switch (widget.mode) {
    StudyMode.cards => _cards(context, w),
    StudyMode.quiz ||
    StudyMode.reverseQuiz ||
    StudyMode.cloze ||
    StudyMode.listening => _quiz(context, w),
    StudyMode.typing => _typing(context, w),
  };

  /// Yer yetiyorsa kart kalan alanı doldurur; yatay ekranda veya büyük yazıda
  /// her şey kaydırılabilir bir listeye geçer (taşma olmaz).
  Widget _fitOrScroll({
    required double need,
    required Widget card,
    required List<Widget> below,
  }) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      const pad = EdgeInsets.fromLTRB(16, 8, 16, 16);
      if (box.maxHeight >= need * scale) {
        return Padding(
          padding: pad,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: card),
              ...below,
            ],
          ),
        );
      }
      // Yatay ekran: kart solda, şıklar ve eylemler sağda; kaydırmadan cevaplanır.
      if (box.maxWidth > box.maxHeight * 1.3) {
        return Padding(
          padding: pad,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: card),
              const SizedBox(width: 16),
              Expanded(
                child: ListView(padding: EdgeInsets.zero, children: below),
              ),
            ],
          ),
        );
      }
      return ListView(
        padding: pad,
        children: [
          SizedBox(height: 300, child: card),
          ...below,
        ],
      );
    },
  );

  /// Alt eylem alanı: yüksekliği sabittir, kart durumları değişince yerleşim kaymaz.
  Widget _actionArea(Widget child) => SizedBox(
    height: 72,
    child: AnimatedSwitcher(
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      child: child,
    ),
  );

  Widget _cards(BuildContext context, Word w) {
    return _fitOrScroll(
      need: 460,
      card: TileFrame(
        onTap: () => setState(() => _revealed = !_revealed),
        semanticsHint: _revealed ? null : 'Anlamını göstermek için dokun',
        child: Stack(
          children: [
            // Kelime her durumda aynı yerde durur; anlam altına açılır.
            LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  math.max(28, box.maxHeight * .2),
                  20,
                  32,
                ),
                child: WordFace(word: w, revealed: _revealed),
              ),
            ),
            if (_revealed)
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: 'Sözlük ve daha fazla örnek',
                  icon: const Icon(Icons.menu_book_outlined),
                  onPressed: () => showWordDetails(context, w, actions: false),
                ),
              ),
          ],
        ),
      ),
      below: [
        const SizedBox(height: 12),
        _actionArea(
          _revealed
              ? GradeButtons(key: const ValueKey('g'), onGrade: _grade)
              : SizedBox(
                  key: const ValueKey('r'),
                  width: double.infinity,
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(64),
                    ),
                    onPressed: () => setState(() => _revealed = true),
                    child: const Text('Anlamını göster'),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _quiz(BuildContext context, Word w) {
    final cloze = widget.mode == StudyMode.cloze ? clozeOf(w) : null;
    final listening = widget.mode == StudyMode.listening;
    // Boşluk doldurulamayan kelimede ters quiz'e düşülür.
    final reverse =
        widget.mode == StudyMode.reverseQuiz ||
        (widget.mode == StudyMode.cloze && cloze == null);
    final answered = _picked != null;
    final correct = _picked == w.id;
    final t = Theme.of(context);
    return _fitOrScroll(
      need: 640,
      card: TileFrame(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LevelChip(w.lvl),
                const SizedBox(height: 14),
                if (cloze != null) ...[
                  Text(
                    answered ? w.ex : cloze,
                    textAlign: TextAlign.center,
                    style: t.textTheme.headlineSmall?.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    answered ? w.exTr : 'Boşluğa hangi kelime gelir?',
                    textAlign: TextAlign.center,
                    style: t.textTheme.bodyMedium?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (answered) ...[
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: w.en,
                                  style: headword(context, size: 24),
                                ),
                                TextSpan(
                                  text: '  ${w.tr}',
                                  style: t.textTheme.titleMedium?.copyWith(
                                    color: Cini.of(context).turquoise,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SpeakButton(w.en),
                      ],
                    ),
                  ],
                ] else if (listening && !answered) ...[
                  IconButton.filledTonal(
                    iconSize: 40,
                    padding: const EdgeInsets.all(20),
                    tooltip: 'Tekrar dinle',
                    onPressed: () => Speech.say(
                      w.en,
                      online: AppScope.read(context).settings.online,
                    ),
                    icon: const Icon(Icons.volume_up_rounded),
                  ),
                  const SizedBox(height: 10),
                  Text('Dinle, anlamını seç', style: t.textTheme.bodyLarge),
                ] else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          reverse ? w.tr : w.en,
                          textAlign: TextAlign.center,
                          style: reverse
                              ? t.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                )
                              : headword(context, size: 40),
                        ),
                      ),
                      if (!reverse) SpeakButton(w.en),
                    ],
                  ),
                if (answered && cloze == null && w.ex.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    w.ex,
                    textAlign: TextAlign.center,
                    style: t.textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  Text(
                    w.exTr,
                    textAlign: TextAlign.center,
                    style: t.textTheme.bodyMedium?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      below: [
        const SizedBox(height: 12),
        for (final o in _options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _OptionTile(
              text: reverse || cloze != null ? o.en : o.tr,
              headword: reverse || cloze != null,
              state: !answered
                  ? _Opt.idle
                  : o.id == w.id
                  ? _Opt.right
                  : o.id == _picked
                  ? _Opt.wrong
                  : _Opt.dim,
              onTap: () => _pick(o),
            ),
          ),
        _actionArea(
          answered
              ? FilledButton.icon(
                  key: const ValueKey('next'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(60),
                  ),
                  onPressed: () =>
                      _grade(correct ? Grade.know : Grade.dontKnow),
                  icon: Icon(
                    correct ? Icons.check_rounded : Icons.arrow_forward_rounded,
                  ),
                  label: Text(correct ? 'Doğru, devam' : 'Devam'),
                )
              : const SizedBox.shrink(key: ValueKey('none')),
        ),
      ],
    );
  }

  Widget _typing(BuildContext context, Word w) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final g = _typedGrade;
    final col = g == null ? null : _gradeColor(c, g);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        TileFrame(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            child: Column(
              children: [
                LevelChip(w.lvl),
                const SizedBox(height: 14),
                Text(
                  w.tr,
                  textAlign: TextAlign.center,
                  style: t.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text('İngilizcesini yaz', style: t.textTheme.bodyLarge),
                if (g == null && w.en.length > 2) ...[
                  const SizedBox(height: 6),
                  Text(
                    'İpucu: ${w.en[0]}${' _' * (w.en.length - 1)}  (${w.en.length} harf)',
                    style: t.textTheme.bodyMedium?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _input,
          focusNode: _focus,
          enabled: g == null,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _checkTyped(),
          decoration: const InputDecoration(labelText: 'Cevabın'),
          style: headword(context, size: 26),
        ),
        const SizedBox(height: 12),
        if (g == null)
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() => _typedGrade = Grade.dontKnow);
                    Speech.say(
                      w.en,
                      online: AppScope.read(context).settings.online,
                    );
                  },
                  child: const Text('Bilmiyorum'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: _checkTyped,
                  child: const Text('Kontrol et'),
                ),
              ),
            ],
          )
        else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: col!.withValues(alpha: .1),
              border: Border.all(color: col.withValues(alpha: .6)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      g == Grade.know
                          ? Icons.check_circle_rounded
                          : g == Grade.unsure
                          ? Icons.spellcheck_rounded
                          : Icons.cancel_rounded,
                      color: col,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        g == Grade.know
                            ? 'Doğru'
                            : g == Grade.unsure
                            ? 'Çok yakın, küçük bir yazım hatası var'
                            : 'Doğrusu',
                        style: t.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(w.en, style: headword(context, size: 30)),
                    ),
                    SpeakButton(w.en),
                  ],
                ),
                if (w.ex.isNotEmpty)
                  Text(
                    w.ex,
                    textAlign: TextAlign.center,
                    style: t.textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(60),
            ),
            onPressed: () => _grade(g),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Devam'),
          ),
        ],
      ],
    );
  }
}

Color _gradeColor(Cini c, Grade g) => switch (g) {
  Grade.know => c.green,
  Grade.unsure => c.unsure,
  Grade.dontKnow => c.bole,
};

Color _gradePigment(Grade g) => switch (g) {
  Grade.know => Pigment.green,
  Grade.unsure => Pigment.ochre,
  Grade.dontKnow => Pigment.bole,
};

/// Oturum şeridi: her cevap bir karo; kalanlar sırsız.
class _SessionStrip extends StatelessWidget {
  final List<Grade?> slots;
  const _SessionStrip({required this.slots});
  @override
  Widget build(BuildContext context) {
    final total = slots.length;
    final done = slots.where((g) => g != null).length;
    return Semantics(
      label: '$total kelimeden $done tanesi cevaplandı',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          const gap = 3.0;
          final size = total == 0
              ? 0.0
              : math.min(18.0, (box.maxWidth - gap * (total - 1)) / total);
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                Tile(
                  size: size,
                  glaze: slots[i] == null ? null : _gradePigment(slots[i]!),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

enum _Opt { idle, right, wrong, dim }

class _OptionTile extends StatelessWidget {
  final String text;
  final bool headword;
  final _Opt state;
  final VoidCallback onTap;
  const _OptionTile({
    required this.text,
    required this.state,
    required this.onTap,
    this.headword = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final col = switch (state) {
      _Opt.right => c.green,
      _Opt.wrong => c.bole,
      _ => null,
    };
    return Opacity(
      opacity: state == _Opt.dim ? .55 : 1,
      child: Material(
        color: col?.withValues(alpha: .12) ?? t.colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: col ?? t.colorScheme.outlineVariant,
            width: col == null ? 1 : 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: headword
                          ? TextStyle(
                              fontFamily: kHeadwordFont,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: t.colorScheme.onSurface,
                            )
                          : t.textTheme.titleMedium,
                    ),
                  ),
                  if (state == _Opt.right)
                    Icon(
                      Icons.check_circle_rounded,
                      color: c.green,
                      semanticLabel: 'Doğru',
                    ),
                  if (state == _Opt.wrong)
                    Icon(
                      Icons.cancel_rounded,
                      color: c.bole,
                      semanticLabel: 'Yanlış',
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
