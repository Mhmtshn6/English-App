import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/journey.dart';
import 'common.dart';
import 'ghost.dart';
import 'city_quiz_screen.dart';
import 'route_screen.dart';
import '../services/speech.dart';

/// Uygulama günde ilk açıldığında: çerçeveli Türkiye haritası bugünün
/// şehrine yakınlaşır, şehirle ilgili kısa bilgi gösterilir. Günün görevini
/// bitirince şehir geçilir; ertesi gün plakadaki bir sonraki şehre gidilir.
class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});
  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  JourneyData? _data;

  @override
  void initState() {
    super.initState();
    JourneyData.load().then((d) {
      if (!mounted) return;
      setState(() => _data = d);
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (mounted) _zoom.forward();
      });
    });
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  Future<void> _startTask() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CityQuizScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final plate = s.journeyPlate;
    final done = s.journeyTodayDone;
    final finished = s.journeyComplete;
    final data = _data;
    final facts = data?.facts[plate] ?? const <String>[];
    final next = s.journeyPassed < journeyTotal ? s.journeyPassed + 1 : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Türkiye turu'),
        actions: [
          IconButton(
            tooltip: 'Rotam',
            icon: const Icon(Icons.route_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RouteScreen()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${s.journeyPassed} / $journeyTotal',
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
                height: 280,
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
                    : AnimatedBuilder(
                        animation: _zoom,
                        builder: (_, _) => CustomPaint(
                          size: Size.infinite,
                          painter: JourneyMapPainter(
                            data: data,
                            passed: s.journeyPassed,
                            plate: plate,
                            t: Curves.easeInOutCubic.transform(_zoom.value),
                            passedColor: c.turquoise,
                            currentColor: done ? c.green : c.bole,
                            idleColor: t.colorScheme.surfaceContainerHighest,
                            line: c.ink,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.cobalt,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      plateText(plate),
                      style: t.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      cityName(plate),
                      style: headword(context, size: 38),
                    ),
                  ),
                  if (done || finished)
                    Icon(Icons.verified_rounded, color: c.green, size: 32),
                ],
              ),
              const SizedBox(height: 12),
              if (facts.isNotEmpty)
                GhostSays(facts.join('\n'), size: 56, mood: GhostMood.happy),
              if (data?.en[plate] != null) ...[
                const SizedBox(height: 8),
                CityEnglish(data!.en[plate]!),
              ],
              if (s.cityWordsOf(plate).isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  "Şehrin kelimeleri (Kelimeler'e eklendi)",
                  style: t.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                for (final w in s.cityWordsOf(plate))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${w.en} · ${w.tr}\n${w.ex}',
                      style: t.textTheme.bodyMedium,
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              if (finished)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Türkiye turu tamam! 81 ilin hepsini gezdin. '
                      'Harikasın!',
                      style: t.textTheme.titleMedium,
                    ),
                  ),
                )
              else if (done) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      '${cityName(plate)} geçildi! '
                      '${next == null ? '' : 'Yarın yeni durak: ${cityName(next)}.'}',
                      style: t.textTheme.titleMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Tamam'),
                ),
              ] else ...[
                Text(
                  '${s.journeyQuizCount} kelimeyi bil, ${cityName(plate)} şehrini geç. '
                  'Günde 1 şehir ilerlenir.${s.journeyHardToday ? '\n💪 Zor şehir: bu şehirde sorular daha zor!' : ''}\n'
                  'Şehirleri geçtikçe sorular zorlaşır. Her 5. şehir hep zordur.',
                  style: t.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                  onPressed: _startTask,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Şehri geç'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Sonra'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class JourneyMapPainter extends CustomPainter {
  final JourneyData data;
  final int passed;
  final int plate;
  final double t;
  final Color passedColor;
  final Color currentColor;
  final Color idleColor;
  final Color line;
  JourneyMapPainter({
    required this.data,
    required this.passed,
    required this.plate,
    required this.t,
    required this.passedColor,
    required this.currentColor,
    required this.idleColor,
    required this.line,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final target = data.provinces[plate]?.bounds ?? data.bounds;
    final focus = target.inflate(math.max(target.width, target.height) * 0.9);
    final view = Rect.lerp(data.bounds.inflate(24), focus, t)!;
    final scale = math.min(size.width / view.width, size.height / view.height);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-view.center.dx, -view.center.dy);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = line.withValues(alpha: 0.5)
      ..strokeWidth = 1.1 / scale;
    final fill = Paint()..style = PaintingStyle.fill;
    for (final p in data.provinces.values) {
      if (p.plate == plate) continue;
      fill.color = p.plate <= passed ? passedColor : idleColor;
      canvas.drawPath(p.path, fill);
      canvas.drawPath(p.path, stroke);
    }
    final cur = data.provinces[plate];
    if (cur != null) {
      fill.color = currentColor;
      canvas.drawPath(cur.path, fill);
      stroke
        ..color = line
        ..strokeWidth = 2.4 / scale;
      canvas.drawPath(cur.path, stroke);
    }
    canvas.restore();
  }

  /// Tam harita görünümünde dokunulan noktadaki ilin plakası (yoksa null).
  static int? hit(JourneyData data, Offset p, Size size) {
    final view = data.bounds.inflate(24);
    final scale = math.min(size.width / view.width, size.height / view.height);
    final m = Offset(
      (p.dx - size.width / 2) / scale + view.center.dx,
      (p.dy - size.height / 2) / scale + view.center.dy,
    );
    for (final pr in data.provinces.values) {
      if (pr.bounds.contains(m) && pr.path.contains(m)) return pr.plate;
    }
    return null;
  }

  @override
  bool shouldRepaint(JourneyMapPainter old) =>
      old.t != t ||
      old.plate != plate ||
      old.passed != passed ||
      old.currentColor != currentColor;
}

/// Ana sayfadaki "Türkiye yolculuğu" kartı: ekranı yeniden açar.
class JourneyCard extends StatelessWidget {
  const JourneyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final plate = s.journeyPlate;
    final done = s.journeyTodayDone;
    final String sub;
    if (s.journeyComplete) {
      sub = 'Tur tamam: 81 ilin hepsini gezdin!';
    } else if (done) {
      sub = '${cityName(plate)} geçildi ✓ Yarın: ${cityName(plate + 1)}';
    } else {
      sub = 'Bugünün şehri: ${plateText(plate)} ${cityName(plate)}';
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(Icons.map_rounded, color: c.cobalt, size: 30),
        title: Text(
          'Türkiye yolculuğu · ${s.journeyPassed}/$journeyTotal',
          style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const JourneyScreen())),
      ),
    );
  }
}

/// Günde ilk açılışta yolculuk ekranını gösterir (bir kez).
Future<void> maybeShowJourney(BuildContext context) async {
  final s = AppScope.read(context);
  if (s.journeyShownToday || s.journeyComplete) return;
  await s.markJourneyShown();
  if (!context.mounted) return;
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const JourneyScreen()));
}

/// Şehir bilgisinin basit İngilizcesi: oku, dinle.
class CityEnglish extends StatelessWidget {
  final String text;
  const CityEnglish(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'İngilizce oku',
                    style: t.textTheme.labelMedium?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(text, style: t.textTheme.bodyMedium),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Dinle',
              onPressed: () => Speech.sayTts(text),
              icon: const Icon(Icons.volume_up_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
