import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../config.dart';
import '../logic/companion.dart';
import '../services/review.dart';
import 'feedback_sheet.dart';
import 'ghost.dart';

/// Davet bağlantısı: Android'de Play sayfası, diğerlerinde uygulama sitesi.
String get inviteLink {
  if (kIsWeb) return siteUrl;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android =>
      'https://play.google.com/store/apps/details?id=com.msahinweb.bibak',
    TargetPlatform.iOS => 'https://apps.apple.com/app/id6842641599',
    _ => siteUrl,
  };
}

/// Mutlu bir anda (rekor, oda bitti, şehir geçildi) seyrek olarak sorulur:
/// "Bi Bak'ı beğendin mi?" Evet → puan ver, arkadaşlarına öner. Hayır → üzgün
/// Bubu neyi beğenmediğini sorar, mesaj bize e-postayla gelir.
Future<void> maybeAskLike(BuildContext context) async {
  final s = AppScope.read(context);
  if (kIsWeb || !s.canAskLike) return;
  // Aynı oturumda bir kereden fazla sorma.
  await s.markLikeAnswer(s.settings.likeAnswer);
  if (!context.mounted) return;
  final liked = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      icon: Center(
        heightFactor: 1,
        child: Ghost.of(c, size: 80, mood: GhostMood.happy),
      ),
      title: const Text('Bi Bak\'ı beğendin mi?', textAlign: TextAlign.center),
      content: Text('$ghostName merak ediyor!', textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Pek değil'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Evet, çok'),
        ),
      ],
    ),
  );
  if (liked == null || !context.mounted) return;
  await s.markLikeAnswer(liked ? 'yes' : 'no');
  if (!context.mounted) return;
  if (liked) {
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        icon: Center(
          heightFactor: 1,
          child: Ghost.of(c, size: 80, mood: GhostMood.party),
        ),
        title: const Text('Yaşasın!', textAlign: TextAlign.center),
        content: const Text(
          'Çok sevindim. Bana şöyle destek olabilirsin:',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsOverflowDirection: VerticalDirection.down,
        actions: [
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(c);
              Review.rate();
            },
            icon: const Icon(Icons.star_rounded),
            label: const Text('Puan ver'),
          ),
          FilledButton.tonalIcon(
            onPressed: () {
              Navigator.pop(c);
              invite();
            },
            icon: const Icon(Icons.group_add_rounded),
            label: const Text('Arkadaşlarına öner'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Şimdi değil'),
          ),
        ],
      ),
    );
  } else {
    await showFeedbackSheet(context, sad: true);
  }
}

/// Arkadaşa gönderilecek davet mesajı (sistem paylaşım penceresi).
Future<void> invite() async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        text:
            'İngilizce öğrenmekte zorlanıyor musun? Bi Bak: her gün bir şehir, '
            'birkaç kelime. $inviteLink',
      ),
    );
  } catch (e) {
    debugPrint('invite: $e');
  }
}
