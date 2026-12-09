import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/journey.dart';
import '../logic/picker.dart';
import '../models/word.dart';
import 'common.dart';
import 'ghost.dart';

/// Şehri geçmek için mini sınav: 3 kelime (zor şehirde 4); seviye şehirler
/// geçildikçe yükselir, yazmak yok, yalnızca şık seçmek. Yanlış kelime sona
/// eklenir; üçünü de bilince şehir geçilir.
class CityQuizScreen extends StatefulWidget {
  const CityQuizScreen({super.key});
  @override
  State<CityQuizScreen> createState() => _CityQuizScreenState();
}

class _CityQuizScreenState extends State<CityQuizScreen> {
  final _rng = math.Random();
  late final List<Word> _queue;
  int _known = 0;
  late final int _total;
  List<Word> _options = [];
  String? _picked;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    final s = AppScope.read(context);
    _queue = s.journeyQuizWords();
    _total = _queue.length;
    _next();
  }

  Word? get _q => _queue.isEmpty ? null : _queue.first;

  void _next() {
    final s = AppScope.read(context);
    final w = _q;
    if (w == null) return;
    _options = [w, ...pickDistractors(w, s.optionPool, 3, rng: _rng)]
      ..shuffle(_rng);
    _picked = null;
  }

  Future<void> _pick(Word o) async {
    if (_picked != null || _q == null) return;
    final w = _q!;
    final ok = o.id == w.id;
    final s = AppScope.read(context);
    s.quickAnswer(ok);
    setState(() => _picked = o.id);
    if (ok) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.heavyImpact();
    }
    await Future<void>.delayed(Duration(milliseconds: ok ? 450 : 1500));
    if (!mounted) return;
    if (ok) {
      _queue.removeAt(0);
      _known++;
    } else {
      _queue
        ..removeAt(0)
        ..add(w);
    }
    if (_queue.isEmpty) {
      await s.passJourneyCity();
      if (mounted) setState(() => _done = true);
    } else {
      setState(_next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final plate = s.journeyPlate;
    final total = _total;
    return Scaffold(
      appBar: AppBar(
        title: Text('${cityName(plate)} sınavı'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_done ? total : _known} / $total',
                style: t.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
              ] else if (_q == null) ...[
                const Text('Bugün için soru bulunamadı.'),
              ] else ...[
                GhostSays(
                  _picked == null
                      ? '$_total soru, ${cityName(plate)} senin olsun!${s.journeyHardToday ? ' Zor şehir, dikkat!' : ''}'
                      : _picked == _q!.id
                      ? 'Bildin!'
                      : 'Olsun, doğrusu: ${_q!.tr}. Birazdan tekrar soracağım.',
                  size: 56,
                  mood: _picked != null && _picked != _q!.id
                      ? GhostMood.sad
                      : GhostMood.happy,
                ),
                const SizedBox(height: 14),
                TileFrame(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 26,
                      horizontal: 20,
                    ),
                    child: Text(
                      _q!.en,
                      textAlign: TextAlign.center,
                      style: headword(context, size: 34),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final o in _options) ...[
                  _option(context, o, c),
                  const SizedBox(height: 8),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _option(BuildContext context, Word o, Cini c) {
    final t = Theme.of(context);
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
        o.tr,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: t.textTheme.titleMedium,
      ),
    );
  }
}
