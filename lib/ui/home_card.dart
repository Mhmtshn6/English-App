import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/groups.dart';
import '../logic/srs.dart';
import '../models/word.dart';
import 'common.dart';

/// Ana sayfadaki kelime kartı: "Başla" yok, kart doğrudan açık. Üstteki gruba
/// (Yeni, Zorlandıklarım, Tekrar) göre sıradaki kelime gelir; dokununca anlamı
/// açılır, kendini puanlayınca sıradaki kelimeye geçer.
class HomeCard extends StatefulWidget {
  const HomeCard({super.key});
  @override
  State<HomeCard> createState() => _HomeCardState();
}

class _HomeCardState extends State<HomeCard> {
  bool _revealed = false;
  String? _lastId;

  void _grade(AppState s, Word w, Grade g) {
    final events = s.answer(w.id, g);
    showEvents(context, events);
    showConfusionTip(context, s.takeConfusion());
    HapticFeedback.selectionClick();
    setState(() {
      _lastId = w.id;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final group = s.studyGroup;
    final list = s.groupWords(group);
    Word? w;
    for (final x in list) {
      if (x.id != _lastId) {
        w = x;
        break;
      }
    }
    w ??= list.isEmpty ? null : list.first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Kelime kartı',
                    style: t.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${list.length} kelime',
                  style: t.textTheme.bodySmall?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Tek satır: kart ilk bakışta görünsün, gruplar yana kayar.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final g in WordGroup.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${g.title} (${s.groupWords(g).length})'),
                        selected: g == group,
                        onSelected: (_) {
                          setState(() => _revealed = false);
                          s.updateSettings((x) => x.studyGroup = g.id);
                        },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (w == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Bu grupta şu an kelime yok. Başka bir grup seç.',
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else ...[
              TileFrame(
                onTap: _revealed ? null : () => setState(() => _revealed = true),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                  child: WordFace(word: w, revealed: _revealed),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 72,
                child: _revealed
                    ? GradeButtons(onGrade: (g) => _grade(s, w!, g))
                    : FilledButton(
                        onPressed: () => setState(() => _revealed = true),
                        child: const Text('Anlamını göster'),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
