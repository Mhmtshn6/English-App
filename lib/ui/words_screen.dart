import 'package:flutter/material.dart';

import '../logic/journey.dart';
import '../app_state.dart';
import '../logic/picker.dart';
import '../logic/srs.dart';
import '../models/settings.dart';
import '../models/word.dart';
import '../services/online.dart';
import 'common.dart';
import 'packs_screen.dart';
import 'word_details.dart';

enum _Filter { seen, struggling, learned, mine }

class WordsScreen extends StatefulWidget {
  const WordsScreen({super.key});
  @override
  State<WordsScreen> createState() => _WordsScreenState();
}

class _WordsScreenState extends State<WordsScreen> {
  String _q = '';
  _Filter _f = _Filter.seen;
  String? _lvl;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final q = _q.toLowerCase();
    bool seen(Word w) =>
        !(s.cards[w.id]?.isNew ?? true) ||
        (w.lvl == cityWordLevel && s.bonusActive(w));
    // Arama sözlük gibi tüm kelimelerde çalışır; arama yokken yalnızca
    // gördüğün kelimeler listelenir (henüz görmediklerin sürpriz kalsın).
    final searching = q.isNotEmpty;
    final mine = s.words.where(seen).toList();
    // Elle eklenenler çalışılmasa da listede görünür.
    final added = s.customWords;
    final levelsPresent = {for (final w in mine) w.lvl};
    final base = searching
        ? s.words
        : _f == _Filter.mine
        ? added
        : mine;
    final list = base.where((w) {
      final c = s.cards[w.id];
      final ok =
          searching ||
          switch (_f) {
            _Filter.seen => true,
            _Filter.struggling => c?.isStruggling ?? false,
            _Filter.learned => c?.isMastered ?? false,
            _Filter.mine => w.custom,
          };
      return ok &&
          (searching || _f == _Filter.mine || _lvl == null || w.lvl == _lvl) &&
          (!searching ||
              w.en.toLowerCase().contains(q) ||
              w.tr.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Kelimelerim (${mine.length})'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const PacksScreen())),
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Paketler'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Kelime ekle'),
      ),
      body: Readable(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Sözlükte ara (İngilizce veya Türkçe)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            if (!searching) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    for (final (f, l) in [
                      (_Filter.seen, 'Gördüklerim'),
                      (_Filter.struggling, 'Zorlandıklarım'),
                      (_Filter.learned, 'Öğrendiklerim'),
                      (_Filter.mine, 'Elle eklediklerim (${added.length})'),
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(l),
                          selected: _f == f,
                          onSelected: (_) => setState(() => _f = f),
                        ),
                      ),
                  ],
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: Row(
                  children: [
                    for (final l in [
                      null,
                      ...[
                        ...AppSettings.allLevels,
                        'GOREV',
                        'SEHIR',
                      ].where(levelsPresent.contains),
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: FilterChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            l == null
                                ? 'Tüm seviyeler'
                                : AppSettings.levelName(l),
                          ),
                          selected: _lvl == l,
                          onSelected: (_) => setState(() => _lvl = l),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            Expanded(
              child: list.isEmpty && !searching && _f == _Filter.mine
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Kendi kelimelerin',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Dizide, kitapta ya da derste gördüğün kelimeleri buraya ekle. '
                              'Yeni kelimeler çalışırken önce bunlar gelir.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: () => _addDialog(context),
                              icon: const Icon(Icons.add),
                              label: const Text('İlk kelimeni ekle'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          searching
                              ? 'Kelime bulunamadı'
                              : mine.isEmpty
                              ? 'Henüz kelime görmedin.'
                                    ' Çalıştıkça öğrendiğin kelimeler burada birikir.'
                              : 'Bu listede kelime yok',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: list.length,
                      itemBuilder: (_, i) =>
                          _tile(context, list[i], s.cards[list[i].id]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, Word w, CardState? c) {
    final t = Theme.of(context);
    // Öğrenme ilerlemesi: 5 karo (5 sırlı karo = öğrenildi)
    final filled = (c?.box ?? 0).clamp(0, Srs.masteredBox);
    final status = c == null || c.isNew
        ? 'Henüz görmedin'
        : c.isMastered
        ? 'Öğrenildi'
        : c.isStruggling
        ? 'Zorlanıyorsun'
        : 'Öğreniliyor';
    return Semantics(
      label: '${w.en}, ${w.tr}, ${AppSettings.levelName(w.lvl)}, $status',
      button: true,
      excludeSemantics: true,
      child: ListTile(
        minVerticalPadding: 10,
        title: Text(
          w.en,
          style: TextStyle(
            fontFamily: kHeadwordFont,
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: t.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(w.tr, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < Srs.masteredBox; i++) ...[
                  if (i > 0) const SizedBox(width: 2),
                  Tile(
                    size: 10,
                    glaze: i < filled
                        ? (c!.isMastered ? Pigment.green : Pigment.cobalt)
                        : null,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${AppSettings.levelName(w.lvl)} · $status',
              style: t.textTheme.labelSmall?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        onTap: () => showWordDetails(context, w),
      ),
    );
  }

  Future<void> _addDialog(BuildContext context) async {
    final s = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final added = await showDialog<int>(
      context: context,
      builder: (ctx) => _AddWordDialog(state: s),
    );
    if (added != null && added > 0 && mounted) {
      // Eklediğin kelimeyi hemen gör.
      setState(() => _f = _Filter.mine);
    }
    if (added != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            added == 0
                ? 'Eklenecek yeni kelime bulunamadı (zaten var olabilir).'
                : '$added kelime eklendi',
          ),
        ),
      );
    }
  }
}

class _AddWordDialog extends StatefulWidget {
  final AppState state;
  const _AddWordDialog({required this.state});
  @override
  State<_AddWordDialog> createState() => _AddWordDialogState();
}

class _AddWordDialogState extends State<_AddWordDialog> {
  final en = TextEditingController(),
      tr = TextEditingController(),
      ex = TextEditingController();
  final bulk = TextEditingController();
  bool _translating = false;
  String? _hint;

  @override
  void dispose() {
    for (final c in [en, tr, ex, bulk]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _autoTranslate() async {
    if (en.text.trim().isEmpty) return;
    setState(() {
      _translating = true;
      _hint = null;
    });
    final r = await Online.translate(en.text);
    if (!mounted) return;
    setState(() {
      _translating = false;
      if (r == null) {
        _hint = 'Çeviri bulunamadı (internet yok olabilir).';
      } else {
        tr.text = r.toLowerCase();
        _hint = 'Otomatik çeviri: kontrol edip düzeltebilirsin.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final online = widget.state.settings.online;
    return DefaultTabController(
      length: 2,
      child: AlertDialog(
        title: const TabBar(
          tabs: [
            Tab(text: 'Tek kelime'),
            Tab(text: 'Toplu ekle'),
          ],
        ),
        content: SizedBox(
          width: 400,
          height: 300,
          child: TabBarView(
            children: [
              ListView(
                children: [
                  TextField(
                    controller: en,
                    decoration: const InputDecoration(labelText: 'İngilizce'),
                  ),
                  TextField(
                    controller: tr,
                    decoration: InputDecoration(
                      labelText: 'Türkçe anlamı',
                      suffixIcon: online
                          ? IconButton(
                              tooltip: 'İnternetten çevir',
                              onPressed: _translating ? null : _autoTranslate,
                              icon: _translating
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.translate),
                            )
                          : null,
                    ),
                  ),
                  if (_hint != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _hint!,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  TextField(
                    controller: ex,
                    decoration: const InputDecoration(
                      labelText: 'Örnek cümle (isteğe bağlı)',
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  const Text(
                    'Her satıra bir kelime: ingilizce ; türkçe\nör.  resilient ; dayanıklı',
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: TextField(
                      controller: bulk,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () async {
              final items = <({String en, String tr, String ex})>[
                if (en.text.trim().isNotEmpty)
                  (en: en.text, tr: tr.text, ex: ex.text),
                for (final p in parseBulk(bulk.text))
                  (en: p.en, tr: p.tr, ex: ''),
              ];
              final n = await widget.state.addCustomWords(items);
              if (context.mounted) Navigator.pop(context, n);
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }
}
