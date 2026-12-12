import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import '../logic/groups.dart';
import '../logic/picker.dart';
import '../models/word.dart';
import 'like_flow.dart';
import 'common.dart';
import 'ghost.dart';

/// Hızlı tur: 30 saniyede olabildiğince çok doğru. Bubu rekoru hatırlar.
/// Sorular gördüğün kelimelerden gelir (az ise seçili seviyelerden).
class QuickRoundScreen extends StatefulWidget {
  const QuickRoundScreen({super.key});
  @override
  State<QuickRoundScreen> createState() => _QuickRoundScreenState();
}

class _QuickRoundScreenState extends State<QuickRoundScreen> {
  static const seconds = 30;

  final _rng = math.Random();
  late List<Word> _pool;
  Timer? _timer;
  final _clock = Stopwatch();

  bool _running = false;
  bool _over = false;
  int _score = 0;
  int _wrong = 0;
  int _combo = 0;
  bool _record = false;
  int _bestBefore = 0;

  Word? _q;
  bool _toTr = true;
  List<Word> _options = [];
  String? _picked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_running || _over) return;
    final s = AppScope.read(context);
    final seen = s.groupWords(WordGroup.review);
    _pool = seen.length >= 12 ? seen : [...seen, ...s.optionPool];
    _bestBefore = s.settings.quickBest;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  double get _left =>
      math.max(0, seconds - _clock.elapsedMilliseconds / 1000).toDouble();

  void _start() {
    _bestBefore = AppScope.read(context).settings.quickBest;
    setState(() {
      _running = true;
      _over = false;
      _score = 0;
      _wrong = 0;
      _combo = 0;
      _record = false;
    });
    _clock
      ..reset()
      ..start();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      if (_left <= 0) {
        _finish();
      } else {
        setState(() {});
      }
    });
    _next();
  }

  void _next() {
    final s = AppScope.read(context);
    Word w;
    do {
      w = _pool[_rng.nextInt(_pool.length)];
    } while (_pool.length > 1 && w.id == _q?.id);
    _q = w;
    _toTr = _rng.nextBool();
    _options = [w, ...pickDistractors(w, s.optionPool, 3, rng: _rng)]
      ..shuffle(_rng);
    _picked = null;
  }

  void _pick(Word o) {
    if (!_running || _picked != null) return;
    final ok = o.id == _q!.id;
    AppScope.read(context).quickAnswer(ok);
    setState(() {
      _picked = o.id;
      if (ok) {
        _score++;
        _combo++;
      } else {
        _wrong++;
        _combo = 0;
      }
    });
    if (ok) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.heavyImpact();
    }
    Future.delayed(Duration(milliseconds: ok ? 220 : 700), () {
      if (mounted && _running) setState(_next);
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    _clock.stop();
    if (!_running) return;
    setState(() {
      _running = false;
      _over = true;
    });
    final s = AppScope.read(context);
    final record = await s.finishQuickRound(_score);
    if (mounted) setState(() => _record = record);
    // Rekor (mutlu an): seyrek olarak mağaza puanı istenir.
    if (record && _score >= 10) {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      if (mounted) await maybeAskLike(context);
    }
  }

  String get _bubu {
    if (_over) {
      if (_record && _score > 0) {
        return _bestBefore == 0
            ? 'İlk rekorun: $_score! Bunu hatırlayacağım, gelecek sefer geçmeye çalış.'
            : 'YENİ REKOR! $_score doğru, eski rekorun $_bestBefore idi. Muhteşemsin!';
      }
      if (_score == 0) return 'Isınma turuydu, bir daha deneyelim!';
      final gap = _bestBefore - _score;
      return gap <= 2
          ? 'Rekora çok yakındın, $gap eksik! Bir tur daha?'
          : '$_score doğru. Rekorun $_bestBefore, yetişebilirsin!';
    }
    if (!_running) {
      return _bestBefore == 0
          ? '$seconds saniyede kaç kelime bilebilirsin? Hadi görelim!'
          : 'Rekorun $_bestBefore. Bugün kırabilir misin?';
    }
    if (_combo >= 5) return '$_combo üst üste! Durdurulamıyorsun!';
    if (_combo >= 3) return '$_combo üst üste, harika!';
    return 'Hızlı ol!';
  }

  GhostMood get _mood {
    if (_over) return _record ? GhostMood.party : GhostMood.happy;
    if (_running && _combo >= 3) return GhostMood.party;
    if (_running && _picked != null && _picked != _q?.id) return GhostMood.sad;
    return GhostMood.happy;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Hızlı tur')),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              GhostSays(_bubu, size: 60, mood: _mood),
              const SizedBox(height: 14),
              if (_running) ...[
                Row(
                  children: [
                    Text(
                      '${_left.ceil()} sn',
                      style: t.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: _left < 6 ? c.bole : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _left / seconds,
                          minHeight: 10,
                          color: _left < 6 ? c.bole : c.turquoise,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$_score',
                      style: t.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: c.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TileFrame(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 26,
                      horizontal: 20,
                    ),
                    child: Text(
                      _toTr ? _q!.en : _q!.tr,
                      textAlign: TextAlign.center,
                      style: _toTr
                          ? headword(context, size: 34)
                          : t.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final o in _options) ...[
                  _option(context, o),
                  const SizedBox(height: 8),
                ],
              ] else
                _summary(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _option(BuildContext context, Word o) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final picked = _picked != null;
    final isTarget = o.id == _q!.id;
    final chosen = _picked == o.id;
    final Color? color = !picked
        ? null
        : isTarget
        ? c.green
        : chosen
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
        _toTr ? o.tr : o.en,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: _toTr
            ? t.textTheme.titleMedium
            : headword(context, size: 22, color: t.colorScheme.onSurface),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final s = AppScope.of(context);
    final best = s.settings.quickBest;
    Widget stat(String label, String value, Color color) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: t.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(label, style: t.textTheme.labelMedium),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_over)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                children: [
                  stat('doğru', '$_score', c.green),
                  stat('yanlış', '$_wrong', c.bole),
                  stat('rekor', '$best', c.cobalt),
                ],
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '$seconds saniye boyunca kelimeler art arda gelir: bazen İngilizcesi, '
                'bazen Türkçesi. Doğru anlamı seç, süre bitmeden olabildiğince çok bil. '
                'Yanlışın cezası yok ama zaman akıyor!',
                style: t.textTheme.bodyMedium,
              ),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: _pool.length < 4 ? null : _start,
          icon: const Icon(Icons.bolt_rounded),
          label: Text(
            _pool.length < 4
                ? 'Önce birkaç kelime öğren'
                : _over
                ? 'Bir tur daha'
                : 'Başla',
          ),
        ),
        if (_over)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Bitir'),
          ),
        const SizedBox(height: 12),
        Text(
          'Hızlı turdaki cevaplar günlük panona sayılır; $ghostName\'nun tekrar takvimini değiştirmez.',
          textAlign: TextAlign.center,
          style: t.textTheme.bodySmall?.copyWith(
            color: t.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
