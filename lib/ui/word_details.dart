import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/word.dart';
import '../services/online.dart';
import '../services/speech.dart';
import 'common.dart';

/// Kelime ayrıntıları: ilerleme, internetten sözlük ve örnek cümleler.
Future<void> showWordDetails(
  BuildContext context,
  Word w, {
  bool actions = true,
}) {
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .7,
      maxChildSize: .95,
      builder: (ctx, scroll) =>
          _Details(word: w, scroll: scroll, actions: actions),
    ),
  );
}

class _Details extends StatefulWidget {
  final Word word;
  final ScrollController scroll;
  final bool actions;
  const _Details({
    required this.word,
    required this.scroll,
    required this.actions,
  });
  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  Future<DictEntry?>? _dict;

  @override
  void initState() {
    super.initState();
    final s = AppScope.read(context);
    if (s.settings.online && !widget.word.en.contains(' ')) {
      _dict = Online.lookup(widget.word.en);
    }
    if (s.settings.online) _examples = Online.examples(widget.word.en);
  }

  Future<List<ExampleSentence>>? _examples;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final w = widget.word;
    final c = s.stateOf(w.id);
    final t = Theme.of(context);

    return ListView(
      controller: widget.scroll,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        WordFace(word: w, revealed: true),
        const SizedBox(height: 12),
        if (!c.isNew)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sonraki tekrar: ${_when(DateTime.fromMillisecondsSinceEpoch(c.dueAt), s.now)}',
                  style: t.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                _ReviewLadder(box: c.box),
                const SizedBox(height: 8),
                Text(
                  'Görüldü ${c.seen} · bildin ${c.correct} · bilemedin ${c.wrong}',
                  style: t.textTheme.bodySmall?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        if (widget.actions) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.tonalIcon(
                onPressed: () {
                  s.markKnown(w.id);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.check),
                label: const Text('Zaten biliyorum'),
              ),
              if (!c.isNew)
                OutlinedButton.icon(
                  onPressed: () {
                    s.resetWord(w.id);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Sıfırla'),
                ),
              if (w.custom)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  onPressed: () {
                    s.deleteCustom(w.id);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Sil'),
                ),
            ],
          ),
        ],

        // ---- İnternetten sözlük ----
        if (_dict != null) ...[
          const _Section('İngilizce sözlük'),
          FutureBuilder<DictEntry?>(
            future: _dict,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final e = snap.data;
              if (e == null) {
                return Text(
                  'Sözlükte bulunamadı veya internet yok.',
                  style: t.textTheme.bodySmall,
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (e.phonetic != null)
                    Text(
                      'Okunuş: ${e.phonetic}',
                      style: t.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  for (final d in e.senses)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${d.pos}  ',
                              style: TextStyle(
                                color: t.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(text: d.definition),
                            if (d.example != null)
                              TextSpan(
                                text: '\n${d.example}',
                                style: const TextStyle(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (e.synonyms.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Eş anlamlılar: ${e.synonyms.join(', ')}'),
                  ],
                  if (e.antonyms.isNotEmpty)
                    Text('Zıt anlamlılar: ${e.antonyms.join(', ')}'),
                  const SizedBox(height: 4),
                  Text(
                    'Kaynak: Wiktionary (dictionaryapi.dev)',
                    style: t.textTheme.labelSmall,
                  ),
                ],
              );
            },
          ),
        ],

        // ---- Ücretsiz gerçek örnek cümleler (Tatoeba) ----
        if (_examples != null) ...[
          const _Section('Daha fazla örnek cümle'),
          FutureBuilder<List<ExampleSentence>>(
            future: _examples,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final list = snap.data ?? const [];
              if (list.isEmpty) {
                return Text(
                  'Örnek bulunamadı veya internet yok.',
                  style: t.textTheme.bodySmall,
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final e in list)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(
                        e.en,
                        style: const TextStyle(fontStyle: FontStyle.italic),
                      ),
                      subtitle: Text(e.tr),
                      trailing: IconButton(
                        icon: const Icon(Icons.volume_up_rounded),
                        onPressed: () => Speech.sayTts(e.en),
                      ),
                    ),
                  Text(
                    'Kaynak: Tatoeba.org (CC BY 2.0 FR)',
                    style: t.textTheme.labelSmall,
                  ),
                ],
              );
            },
          ),
        ],

      ],
    );
  }

  static String _when(DateTime d, DateTime now) {
    final diff = d.difference(now);
    if (diff.isNegative) return 'şimdi';
    if (diff.inHours < 1) return '${diff.inMinutes} dk sonra';
    if (diff.inDays < 1) return '${diff.inHours} saat sonra';
    return '${diff.inDays} gün sonra';
  }
}

class _Section extends StatelessWidget {
  final String text;
  const _Section(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

/// Tekrar merdiveni: her basamağın uzunluğu aralığın süresiyle orantılı (karekök ölçek).
class _ReviewLadder extends StatelessWidget {
  final int box;
  const _ReviewLadder({required this.box});
  static const _days = [1, 3, 7, 16, 35, 90];
  static const _labels = [
    '1 gün',
    '3 gün',
    '1 hafta',
    '2 hafta',
    '5 hafta',
    '3 ay',
  ];
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final step = box.clamp(1, 6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < _days.length; i++)
                Expanded(
                  flex: (math.sqrt(_days[i]) * 10).round(),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 3),
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: i < box
                            ? (box >= 5 ? c.green : c.cobalt)
                            : t.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Basamak $step / 6 · aralık ${_labels[step - 1]} · sonuncusu 3 ay',
          style: t.textTheme.labelMedium?.copyWith(
            color: t.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
