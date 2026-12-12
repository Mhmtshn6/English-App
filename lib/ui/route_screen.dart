import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/journey.dart';
import 'common.dart';
import 'ghost.dart';
import 'journey_screen.dart';

/// Rotam: tüm harita, geçtiğin iller renkli. Bir ile dokununca bilgisi ve
/// kelimeleri açılır. Altta bölge ilerlemesi.
class RouteScreen extends StatefulWidget {
  const RouteScreen({super.key});
  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> {
  JourneyData? _data;
  int? _selected;

  @override
  void initState() {
    super.initState();
    JourneyData.load().then((d) {
      if (mounted) setState(() => _data = d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final data = _data;
    final sel = _selected;
    final passed = s.journeyPassed;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rotam'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '$passed / $journeyTotal',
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
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: t.colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: c.ink.withValues(alpha: 0.55),
                    width: 3,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: data == null
                    ? const SizedBox.shrink()
                    : LayoutBuilder(
                        builder: (_, box) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (d) => setState(
                            () => _selected = JourneyMapPainter.hit(
                              data,
                              d.localPosition,
                              Size(box.maxWidth, box.maxHeight),
                            ),
                          ),
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: JourneyMapPainter(
                              data: data,
                              passed: passed,
                              plate: sel ?? 0,
                              t: 0,
                              passedColor: c.turquoise,
                              currentColor: c.bole,
                              idleColor: t.colorScheme.surfaceContainerHighest,
                              line: c.ink,
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              if (sel == null)
                Text(
                  'Geçtiğin illere dokun: bilgisini ve kelimelerini görürsün.',
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                _cityPanel(context, s, data, sel),
              const SizedBox(height: 20),
              Text(
                'Bölgeler',
                style: t.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              for (final r in trRegions) _regionRow(context, r, passed),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cityPanel(BuildContext context, AppState s, JourneyData? data, int p) {
    final t = Theme.of(context);
    final unlocked = p <= s.journeyPassed;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${plateText(p)} ${cityName(p)} · ${regionOf(p).name}',
              style: t.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (!unlocked)
              Text(
                p == s.journeyPlate
                    ? 'Bugünün şehri. Sınavı geçince burası açılır.'
                    : 'Henüz gelmedin. Sıra gelince burası açılır.',
                style: t.textTheme.bodyMedium,
              )
            else ...[
              GhostSays(
                (data?.facts[p] ?? const <String>[]).join('\n'),
                size: 48,
                mood: GhostMood.happy,
              ),
              if (data?.en[p] != null) CityEnglish(data!.en[p]!),
              const SizedBox(height: 10),
              for (final w in s.cityWordsOf(p))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    '${w.en} · ${w.tr}\n${w.ex}',
                    style: t.textTheme.bodyMedium,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _regionRow(BuildContext context, TrRegion r, int passed) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final n = r.passedCount(passed);
    final done = n == r.plates.length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(r.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.name,
                  style: t.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: n / r.plates.length,
                    minHeight: 8,
                    color: done ? c.green : c.turquoise,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$n / ${r.plates.length}',
            style: t.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
