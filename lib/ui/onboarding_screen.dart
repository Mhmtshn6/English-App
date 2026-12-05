import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/settings.dart';
import 'common.dart';
import 'ghost.dart';
import 'placement_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _level = 'A1';
  int _goal = 20;
  String _aim = 'genel';

  static const _levels = [
    ('A1', 'Yeni başlıyorum', 'Temel kelimeler: ev, su, gitmek'),
    ('A2', 'Biraz biliyorum', 'Günlük konuşma: ödünç almak, tatil'),
    ('B1', 'Orta seviye', 'Fırsat, deneyim, phrasal verb’ler'),
    ('B2', 'İyi seviye', 'Kaçınılmaz, vurgulamak, sınav kelimeleri'),
    ('C1', 'İleri seviye', 'YDS / IELTS: titiz, yaygın, hafifletmek'),
  ];

  Future<void> _start() async {
    final app = AppScope.read(context);
    await app.updateSettings((s) {
      // Hedefe uygun seviye ve konu kodları açılır.
      s.goal = _aim;
      s.levels = AppSettings.levelsFor(_aim, _level);
      s.dailyGoal = _goal;
      // Hedefin yarısı yeni kelime: tekrarlarla birlikte hedef dolar.
      s.newPerDay = (_goal ~/ 2).clamp(5, 30);
      s.onboarded = true;
    });
    // Önerilen paketler arka planda indirilir (internet varsa).
    if (app.settings.online && app.packServerConfigured) {
      await app.refreshPackIndex();
      final ids = app.missingRecommended;
      if (ids.isNotEmpty) await app.downloadPacks(ids);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              color: c.field,
              child: SafeArea(
                bottom: false,
                child: Readable(
                  max: 560,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const GhostSays(
                          'Seni biraz tanıyayım, sana uygun kelimeleri seçeyim. '
                          'Üç kısa soru!',
                          size: 76,
                          mood: GhostMood.happy,
                          onField: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SafeArea(
              top: false,
              child: Readable(
                max: 560,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle('Ne için çalışıyorsun?'),
                      RadioGroup<String>(
                        groupValue: _aim,
                        onChanged: (v) => setState(() => _aim = v ?? _aim),
                        child: Card(
                          child: Column(
                            children: [
                              for (final (i, (id, title, sub))
                                  in AppSettings.goals.indexed) ...[
                                if (i > 0) const Divider(indent: 16),
                                RadioListTile<String>(
                                  value: id,
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  title: Text(
                                    title,
                                    style: t.textTheme.titleMedium,
                                  ),
                                  subtitle: Text(sub),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SectionTitle('İngilizcen ne durumda?'),
                      RadioGroup<String>(
                        groupValue: _level,
                        onChanged: (v) => setState(() => _level = v ?? _level),
                        child: Card(
                          child: Column(
                            children: [
                              for (final (i, (code, title, sub))
                                  in _levels.indexed) ...[
                                if (i > 0) const Divider(indent: 72),
                                RadioListTile<String>(
                                  value: code,
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  secondary: SizedBox(
                                    width: 36,
                                    child: Text(
                                      code,
                                      style: t.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: levelColor(context, code),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    title,
                                    style: t.textTheme.titleMedium,
                                  ),
                                  subtitle: Text(sub),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () async {
                          final lvl = await Navigator.of(context).push<String>(
                            MaterialPageRoute(
                              builder: (_) => const PlacementScreen(),
                            ),
                          );
                          if (lvl != null && mounted) {
                            setState(() => _level = lvl);
                          }
                        },
                        icon: const Icon(Icons.quiz_outlined),
                        label: const Text(
                          'Emin değilim, 2 dakikalık testle bulalım',
                        ),
                      ),
                      const SectionTitle('Günde kaç cevap?'),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 10, label: Text('10')),
                          ButtonSegment(value: 20, label: Text('20')),
                          ButtonSegment(value: 40, label: Text('40')),
                          ButtonSegment(value: 60, label: Text('60')),
                        ],
                        selected: {_goal},
                        showSelectedIcon: false,
                        onSelectionChanged: (v) =>
                            setState(() => _goal = v.first),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        switch (_goal) {
                          10 =>
                            'Rahat: günde yaklaşık 2 dakika, 5 yeni kelime.',
                          20 => 'Normal: günde yaklaşık 4 dakika, 10 yeni kelime. Çoğu kişi için en iyisi.',
                          40 =>
                            'Ciddi: günde yaklaşık 8 dakika, 20 yeni kelime.',
                          _ => 'Yoğun: günde yaklaşık 12 dakika, 30 yeni kelime. Sınav öncesi için.',
                        },
                        style: t.textTheme.bodyMedium?.copyWith(
                          color: t.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 28),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(60),
                        ),
                        onPressed: _start,
                        child: const Text('Başlayalım'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
