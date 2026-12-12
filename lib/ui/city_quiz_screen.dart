import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import '../logic/daily_task.dart';
import '../logic/journey.dart';
import '../logic/picker.dart';
import '../logic/srs.dart';
import '../models/word.dart';
import 'common.dart';
import 'ghost.dart';
import 'like_flow.dart';

/// Şehir sınavı: günün görevi gibi karışık sorular (kart, anlamını seç,
/// İngilizcesini seç, boşluk doldur), ama yazma yok. Her kelime
/// [HouseRules.correctNeeded] kez bilinince tamam; hepsi bitince şehir geçilir.
/// Kelimelerin seviyesi şehirler geçildikçe yükselir, her 5. şehir zordur.
class CityQuizScreen extends StatefulWidget {
  const CityQuizScreen({super.key});
  @override
  State<CityQuizScreen> createState() => _CityQuizScreenState();
}

enum _Q { card, meaning, english, blank }

class _CityQuizScreenState extends State<CityQuizScreen> {
  final _rng = math.Random();
  late final List<Word> _words;
  final List<Word> _queue = [];
  final Map<String, int> _count = {};
  final Map<String, _Q> _last = {};

  _Q _type = _Q.card;
  bool _revealed = false;
  List<String> _options = [];
  String _correct = '';
  String? _picked;
  bool _done = false;

  GhostMood _mood = GhostMood.idle;
  String _say = '';

  static const _need = HouseRules.correctNeeded;

  @override
  void initState() {
    super.initState();
    final s = AppScope.read(context);
    _words = s.journeyQuizWords();
    _queue.addAll(_words);
    _say =
        '${_words.length} kelime, her birini $_need kez bil, '
        '${cityName(s.journeyPlate)} senin olsun!'
        '${s.journeyHardToday ? ' Zor şehir, dikkat!' : ''}';
    _prepare();
  }

  Word? get _q => _queue.isEmpty ? null : _queue.first;
  int get _totalNeeded => _words.length * _need;
  int get _progress => _count.values.fold(0, (a, b) => a + b);

  bool _hasBlank(Word w) =>
      w.ex.isNotEmpty && blankSentence(w.ex, w.en) != w.ex;

  void _prepare() {
    _revealed = false;
    _picked = null;
    final w = _q;
    if (w == null) return;
    final s = AppScope.read(context);
    final round = _count[w.id] ?? 0;
    // İlk turda tanıma (kart ya da anlam), sonra daha zor tipler.
    final types = <_Q>[
      if (round == 0) ...[_Q.card, _Q.meaning] else ...[
        _Q.meaning,
        _Q.english,
        if (_hasBlank(w)) _Q.blank,
      ],
    ]..remove(_last[w.id]);
    _type = types.isEmpty ? _Q.meaning : types[_rng.nextInt(types.length)];
    _last[w.id] = _type;

    final others = pickDistractors(w, s.optionPool, 6, rng: _rng);
    List<String> withAnswer(String answer, Iterable<String> rest) {
      final seen = {answer.toLowerCase()};
      return [
        answer,
        ...rest.where((o) => o.isNotEmpty && seen.add(o.toLowerCase())).take(3),
      ]..shuffle(_rng);
    }

    switch (_type) {
      case _Q.meaning:
        _correct = w.tr;
        _options = withAnswer(w.tr, others.map((d) => d.tr));
      case _Q.english:
      case _Q.blank:
        _correct = w.en;
        _options = withAnswer(w.en, others.map((d) => d.en));
      case _Q.card:
        break;
    }
  }

  Future<void> _answer(bool ok) async {
    final w = _q!;
    final s = AppScope.read(context);
    s.quickAnswer(ok);
    if (ok) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.heavyImpact();
    }
    final n = (_count[w.id] ?? 0) + (ok ? 1 : 0);
    _count[w.id] = n;
    setState(() {
      _queue.removeAt(0);
      if (n < _need) {
        // Aynı kelime hemen değil, birkaç soru sonra tekrar gelir.
        _queue.insert(math.min(2, _queue.length), w);
      }
      _mood = ok ? GhostMood.happy : GhostMood.sad;
      _say = ok
          ? (n >= _need ? '"${w.en}" tamam!' : 'Bildin! ${_need - n} doğru kaldı.')
          : 'Olsun, doğrusu: ${w.en} = ${w.tr}. Birazdan tekrar gelecek.';
      _prepare();
    });
    if (_queue.isEmpty) {
      await s.passJourneyCity();
      if (mounted) setState(() => _done = true);
      // Mutlu an: seyrek olarak "beğendin mi?" sorusu.
      await Future<void>.delayed(const Duration(milliseconds: 1800));
      if (mounted) await maybeAskLike(context);
    }
  }

  void _pick(String o) {
    if (_picked != null) return;
    setState(() => _picked = o);
    final ok = o == _correct;
    Future<void>.delayed(Duration(milliseconds: ok ? 600 : 1800), () {
      if (mounted) _answer(ok);
    });
  }

  static String _label(_Q q) => switch (q) {
    _Q.card => 'Biliyor musun?',
    _Q.meaning => 'Anlamını seç',
    _Q.english => 'İngilizcesini seç',
    _Q.blank => 'Boşluğu doldur',
  };

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final plate = s.journeyPlate;
    final w = _q;
    return Scaffold(
      appBar: AppBar(
        title: Text('${cityName(plate)} sınavı'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _done ? 1 : _progress / _totalNeeded,
                minHeight: 6,
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              if (_done) ...[
                GhostSays(
                  s.journeyComplete
                      ? 'Türkiye turu tamam, 81 ilin hepsini gezdin!'
                      : '${cityName(plate)} geçildi! Yarın yeni durak: '
                            '${cityName(plate + 1)}.',
                  size: 60,
                  mood: GhostMood.party,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Tamam'),
                ),
              ] else if (w == null)
                const Text('Bugün için soru bulunamadı.')
              else ...[
                GhostSays(_say, size: 56, mood: _mood),
                const SizedBox(height: 12),
                Text(
                  'Tur ${(_count[w.id] ?? 0) + 1} / $_need · ${_label(_type)}',
                  textAlign: TextAlign.center,
                  style: t.textTheme.labelLarge?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                ..._question(context, w),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _question(BuildContext context, Word w) {
    final t = Theme.of(context);
    Widget frame(Widget child) => TileFrame(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: child,
      ),
    );
    switch (_type) {
      case _Q.card:
        return [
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
                ? GradeButtons(onGrade: (g) => _answer(g == Grade.know))
                : FilledButton(
                    onPressed: () => setState(() => _revealed = true),
                    child: const Text('Anlamını göster'),
                  ),
          ),
        ];
      case _Q.meaning:
      case _Q.english:
      case _Q.blank:
        final english = _type != _Q.meaning;
        final prompt = switch (_type) {
          _Q.meaning => Row(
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
          ),
          _Q.english => Text(
            w.tr,
            textAlign: TextAlign.center,
            style: t.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          _ => Text(
            blankSentence(w.ex, w.en),
            textAlign: TextAlign.center,
            style: headword(context, size: 24),
          ),
        };
        return [
          frame(prompt),
          const SizedBox(height: 14),
          for (final o in _options) ...[
            _option(context, o, english: english),
            const SizedBox(height: 8),
          ],
        ];
    }
  }

  Widget _option(BuildContext context, String o, {required bool english}) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final picked = _picked != null;
    final Color? color = !picked
        ? null
        : o == _correct
        ? c.green
        : _picked == o
        ? c.bole
        : null;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: color?.withValues(alpha: .18),
        side: BorderSide(
          color: color ?? t.colorScheme.outlineVariant,
          width: color == null ? 1 : 2,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      onPressed: () => _pick(o),
      child: Text(
        o,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: english
            ? headword(context, size: 22, color: t.colorScheme.onSurface)
            : t.textTheme.titleMedium,
      ),
    );
  }
}
