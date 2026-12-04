import 'package:flutter/material.dart';

import '../app_state.dart';
import 'theme.dart';

/// iPhone'da kilit ekranı / ana ekran widget'ının nasıl ekleneceğini anlatır.
/// "Ekledim" deyince ana sayfadaki hatırlatma kartı gizlenir.
Future<void> showIosWidgetGuide(BuildContext context) {
  final s = AppScope.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final t = Theme.of(ctx);
      Widget step(int n, String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Pigment.cobalt,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$n',
                style: t.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: t.textTheme.bodyMedium?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Kilit ekranında İngilizce',
                style: t.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Telefona her baktığında bir kelime ve anlamı. '
                'Bildiysen ✓, bilmediysen ✕ bas: sıradaki kelime hemen gelir ve cevabın uygulamaya işlenir.',
                style: t.textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              step(
                1,
                'Kilit ekranına basılı tut',
                'Telefonu kilitle, ekranı aç (kilidi açma) ve boş bir yere basılı tut.',
              ),
              step(
                2,
                'Özelleştir > Kilit Ekranı',
                'Saatin altındaki widget alanına dokun.',
              ),
              step(
                3,
                '"Bi Bak"ı seç',
                'Geniş kutuyu seç: Bubu, kelime ve Türkçe anlamı görünür. '
                    'Yuvarlak olan serini ve günlük hedefini gösterir.',
              ),
              step(
                4,
                'Ana ekrana da ekleyebilirsin',
                'Ana ekranda boş yere basılı tut > sol üstte + > "Bi Bak".',
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () {
                  s.updateSettings((x) => x.lockEnabled = true);
                  Navigator.of(ctx).pop();
                },
                child: const Text('Ekledim'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Sonra'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
