import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/picker.dart';
import '../logic/placement.dart';
import '../models/settings.dart';
import '../models/word.dart';
import 'common.dart';
import 'ghost.dart';

/// Seviye belirleme mini testi: her seviyeden 3 kelime (A1'den C1'e, 15 soru).
/// Sonuç bulunan seviyenin bir altı olarak döner (rahat başlangıç).
/// Tahmin etmesin diye "Bilmiyorum" seçeneği var.
class PlacementScreen extends StatefulWidget {
  const PlacementScreen({super.key});
  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  final _rng = math.Random();
  List<Word> _qs = [];
  int _i = 0;
  final Map<String, int> _correct = {};
  List<Word> _options = [];
  String? _picked;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_qs.isNotEmpty) return;
    final s = AppScope.read(context);
    _qs = [
      for (final l in placementLevels)
        ...(s.builtinWords.where((w) => w.lvl == l).toList()..shuffle(_rng))
            .take(placementPerLevel),
    ];
    _prepare();
  }

  void _prepare() {
    if (_i >= _qs.length) return;
    final w = _qs[_i];
    final same = AppScope.read(context).builtinWords
        .where((x) => x.lvl == w.lvl)
        .toList();
    _options = [w, ...pickDistractors(w, same, 3, rng: _rng)]..shuffle(_rng);
    _picked = null;
  }

  void _answer(String? pickedId) {
    if (_picked != null) return;
    final w = _qs[_i];
    setState(() => _picked = pickedId ?? '');
    if (pickedId == w.id) _correct[w.lvl] = (_correct[w.lvl] ?? 0) + 1;
    Future.delayed(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      setState(() {
        _i++;
        if (_i >= _qs.length) {
          _done = true;
        } else {
          _prepare();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Seviyeni bulalım')),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: _done ? _result(context) : _question(context, t),
        ),
      ),
    );
  }

  Widget _question(BuildContext context, ThemeData t) {
    final c = Cini.of(context);
    final w = _qs[_i];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const GhostSays(
          'Bildiğin anlamı seç. Bilmiyorsan "Bilmiyorum" de, tahmin etme; '
          'böylece sana en uygun kelimeler gelir.',
          size: 52,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: _i / _qs.length,
            minHeight: 8,
            color: c.turquoise,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${_i + 1} / ${_qs.length}',
          textAlign: TextAlign.end,
          style: t.textTheme.labelMedium,
        ),
        const SizedBox(height: 10),
        TileFrame(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
            child: Text(
              w.en,
              textAlign: TextAlign.center,
              style: headword(context, size: 34),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final o in _options) ...[
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(
                color: _picked == o.id
                    ? t.colorScheme.primary
                    : t.colorScheme.outlineVariant,
                width: _picked == o.id ? 2 : 1,
              ),
            ),
            onPressed: () => _answer(o.id),
            child: Text(o.tr, style: t.textTheme.titleMedium),
          ),
          const SizedBox(height: 8),
        ],
        TextButton(
          onPressed: () => _answer(null),
          child: const Text('Bilmiyorum'),
        ),
      ],
    );
  }

  Widget _result(BuildContext context) {
    final t = Theme.of(context);
    final found = placementDetected(_correct);
    final start = placementStart(found);
    final same = found == start;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      children: [
        GhostSays(
          same
              ? 'Senin için en iyisi $start: ${_levelTitle(start)}. Temelden sağlam başlayalım!'
              : 'Testte $found çıktı, harika! Rahat başlaman için $start seviyesinden '
                    'başlıyoruz; zorlandıkça seni yukarı taşırım.',
          size: 80,
          mood: GhostMood.party,
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final l in placementLevels)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 40,
                          child: Text(
                            l,
                            style: t.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: levelColor(context, l),
                            ),
                          ),
                        ),
                        for (var k = 0; k < placementPerLevel; k++)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Tile(
                              size: 18,
                              glaze: k < (_correct[l] ?? 0)
                                  ? Pigment.green
                                  : null,
                            ),
                          ),
                        const Spacer(),
                        Text(
                          '${_correct[l] ?? 0} / $placementPerLevel',
                          style: t.textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: () => Navigator.of(context).pop(start),
          child: Text('$start ile başla'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kendim seçeceğim'),
        ),
      ],
    );
  }

  static String _levelTitle(String l) => switch (l) {
    'A1' => 'yeni başlayan',
    'A2' => 'temel',
    'B1' => 'orta',
    'B2' => 'iyi',
    _ => AppSettings.levelName(l),
  };
}
