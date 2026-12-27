import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../app_state.dart';
import 'ghost.dart';

/// Bubu'nun tanıtım kartı: ekran buğulanır, Bubu aşağıdan uçarak gelir.
/// Ana düğme true, "geç" düğmesi ya da dışarı dokunma false/null döner.
Future<bool?> showBubuIntro(
  BuildContext context, {
  required String title,
  required String text,
  List<(IconData, String)> points = const [],
  String button = 'Anladım',
  String? skip,
  GhostMood mood = GhostMood.party,
}) {
  final still = MediaQuery.of(context).disableAnimations;
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Kapat',
    barrierColor: Colors.black54,
    transitionDuration: Duration(milliseconds: still ? 0 : 750),
    transitionBuilder: (c, a, _, child) {
      final fly = CurvedAnimation(parent: a, curve: Curves.easeOutBack);
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8 * a.value, sigmaY: 8 * a.value),
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(fly),
          child: child,
        ),
      );
    },
    pageBuilder: (c, _, _) {
      final t = Theme.of(c);
      return SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Ghost.of(c, size: 130, mood: mood),
                  const SizedBox(height: 12),
                  Material(
                    color: t.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: t.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            text,
                            textAlign: TextAlign.center,
                            style: t.textTheme.bodyLarge?.copyWith(height: 1.4),
                          ),
                          for (final p in points)
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor:
                                        t.colorScheme.primaryContainer,
                                    child: Icon(
                                      p.$1,
                                      size: 20,
                                      color: t.colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(p.$2)),
                                ],
                              ),
                            ),
                          const SizedBox(height: 18),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            onPressed: () => Navigator.pop(c, true),
                            child: Text(button),
                          ),
                          if (skip != null)
                            TextButton(
                              onPressed: () => Navigator.pop(c, false),
                              child: Text(skip),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Bölüm tanıtımları: her biri ilk girişte bir kez gösterilir.
const _intros = <String, (String, String, List<(IconData, String)>)>{
  'games': (
    'Oyun alanına hoş geldin!',
    'Kelimeleri burada oynayarak pekiştiriyoruz.',
    [
      (Icons.bolt_rounded, 'Kelimeler senin seviyene göre gelir.'),
      (
        Icons.group_rounded,
        'Arkadaşınla kapış: biriniz oda kursun, öteki odaya katılsın.',
      ),
      (Icons.flag_rounded, 'Bilemediklerin Zorlandıklarım listene düşer.'),
    ],
  ),
  'notes': (
    'Burası not defterin',
    'Aklında tutmak istediğin her şeyi buraya bırak.',
    [
      (Icons.edit_rounded, 'Kelime ya da cümle yaz.'),
      (Icons.draw_rounded, 'Resim ekle, istersen kalemle çiz.'),
      (Icons.lock_rounded, 'Notların yalnızca bu telefonda kalır.'),
    ],
  ),
  'house': (
    'Evime hoş geldin!',
    'Burayı bildiğin kelimelerle birlikte döşeyeceğiz.',
    [
      (
        Icons.grid_view_rounded,
        'Günün görevinde bildiğin her kelime bir çini olur.',
      ),
      (Icons.door_front_door_rounded, 'Bir oda dolunca sıradaki açılır.'),
      (Icons.bar_chart_rounded, 'İlerlemen ve istatistiklerin de burada.'),
    ],
  ),
  'settings': (
    'Ayarlar',
    'Uygulamayı kendine göre ayarla.',
    [
      (Icons.school_rounded, 'Kelime seviyeni ve günlük hedefini seç.'),
      (Icons.palette_rounded, 'Tema, kilit ekranı ve bildirimler.'),
      (Icons.mail_rounded, 'Bir sorun ya da fikrin varsa Bize yaz.'),
    ],
  ),
  'grammar': (
    'Dilbilgisi evrenine hoş geldin!',
    'Konuları ada ada, küçük adımlarla geçiyoruz.',
    [
      (Icons.menu_book_rounded, 'Her adada önce konuyu anlatırım.'),
      (Icons.quiz_rounded, 'Sonra farklı sorularla birlikte deneriz.'),
      (Icons.favorite_rounded, 'Yanlış cevap can götürür, dikkatli ol.'),
    ],
  ),
};

/// [id] bölümüne ilk girişse Bubu tanıtır. Gösterdiyse true döner.
Future<bool> maybeIntro(BuildContext context, String id) async {
  final s = AppScope.read(context);
  final intro = _intros[id];
  if (intro == null || s.settings.seenIntros.contains(id)) return false;
  await s.updateSettings((x) => x.seenIntros.add(id));
  if (!context.mounted) return false;
  await showBubuIntro(
    context,
    title: intro.$1,
    text: intro.$2,
    points: intro.$3,
    button: 'Hadi bakalım',
  );
  return true;
}
