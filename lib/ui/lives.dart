import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import 'common.dart';
import 'ghost.dart';

/// Ödüllü reklam henüz uygulamada yok; bağlanınca true yapılacak.
const rewardedReady = false;

/// Dilbilgisi ekranının rota adı: can bitince buraya dönülür.
const grammarRoute = 'grammar';

/// Kalan can: kalp ve sayı.
class LivesBadge extends StatelessWidget {
  final Color? color;
  const LivesBadge({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final n = AppScope.of(context).grammarLives;
    return Semantics(
      label: '$n can',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite_rounded,
                size: 20,
                color: Cini.of(context).bole,
              ),
              const SizedBox(width: 4),
              Text(
                '$n',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Can bitti: haber verir ve dilbilgisi ekranına döndürür.
Future<void> showOutOfLives(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      icon: Center(
        heightFactor: 1,
        child: Ghost.of(c, size: 80, mood: GhostMood.sad),
      ),
      title: const Text('Canım bitti', textAlign: TextAlign.center),
      content: const Text(
        'Biraz dinlenmem lazım. Canlar dolunca kaldığımız yerden devam ederiz.',
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Tamam'),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  Navigator.of(context)
      .popUntil((r) => r.settings.name == grammarRoute || r.isFirst);
}

/// Can yokken dilbilgisi yerine gösterilen bekleme ekranı.
class LivesRest extends StatefulWidget {
  const LivesRest({super.key});
  @override
  State<LivesRest> createState() => _LivesRestState();
}

class _LivesRestState extends State<LivesRest> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final d = s.livesRefillIn;
    final mm = d.inMinutes.toString().padLeft(2, '0');
    final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Ghost.of(context, size: 130, mood: GhostMood.sad),
            const SizedBox(height: 18),
            Text(
              'Bubu dinleniyor',
              style: t.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              d > Duration.zero
                  ? 'Canlar $mm:$ss sonra dolacak.'
                  : 'Canlar doldu, girebilirsin.',
              textAlign: TextAlign.center,
              style: t.textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            if (d == Duration.zero)
              FilledButton(
                onPressed: () => s.updateSettings((x) => x.grammarLives = ''),
                child: const Text('Devam et'),
              )
            else if (s.adRefillAvailable)
              FilledButton.icon(
                onPressed: rewardedReady ? () => s.refillLivesByAd() : null,
                icon: const Icon(Icons.play_circle_rounded),
                label: const Text(
                  rewardedReady
                      ? 'Reklam izle, canları doldur'
                      : 'Reklamla doldurma yakında',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
