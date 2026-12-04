import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/pack.dart';
import 'common.dart';
import 'study_screen.dart';

class PacksScreen extends StatefulWidget {
  const PacksScreen({super.key});
  @override
  State<PacksScreen> createState() => _PacksScreenState();
}

class _PacksScreenState extends State<PacksScreen> {
  final Set<String> _busy = {};
  bool _refreshing = false;
  (int, int)? _bulk; // (biten, toplam)

  static const _groupTitles = [
    'Seviyeler',
    'Sınavlar',
    'Konuşma, iş ve kalıplar',
  ];

  /// 0 = seviye, 1 = sınav, 2 = konu paketi.
  static int _groupOf(PackInfo p) {
    if (p.id == 'business') return 2;
    return switch (p.lvl) {
      'A1' || 'A2' || 'B1' || 'B2' || 'C1' => 0,
      'YDS' || 'IELTS' => 1,
      _ => 2,
    };
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh(silent: true));
  }

  Future<void> _refresh({bool silent = false}) async {
    final s = AppScope.read(context);
    if (!s.settings.online || !s.packServerConfigured) return;
    setState(() => _refreshing = true);
    final err = await s.refreshPackIndex();
    if (!mounted) return;
    setState(() => _refreshing = false);
    if (err != null && !silent) {
      showToast(context, err, icon: Icons.cloud_off_rounded);
    }
  }

  Future<void> _download(PackInfo p) async {
    setState(() => _busy.add(p.id));
    final err = await AppScope.read(context).downloadPack(p.id);
    if (!mounted) return;
    setState(() => _busy.remove(p.id));
    showToast(
      context,
      err ?? '“${p.title}” yüklendi: ${p.count} kelime',
      icon: err == null
          ? Icons.check_circle_outline_rounded
          : Icons.cloud_off_rounded,
    );
  }

  Future<void> _downloadMany(List<PackInfo> list) async {
    if (list.isEmpty || _bulk != null) return;
    final s = AppScope.read(context);
    setState(() => _bulk = (0, list.length));
    final failed = await s.downloadPacks(
      [for (final p in list) p.id],
      onProgress: (d, t) {
        if (mounted) setState(() => _bulk = (d, t));
      },
    );
    if (!mounted) return;
    setState(() => _bulk = null);
    final words = list.fold<int>(0, (a, p) => a + p.count);
    showToast(
      context,
      failed == 0
          ? '${list.length} paket yüklendi, yaklaşık $words kelime'
          : '${list.length - failed} paket yüklendi, $failed paket indirilemedi',
      icon: failed == 0
          ? Icons.check_circle_outline_rounded
          : Icons.cloud_off_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final canDownload = s.settings.online && s.packServerConfigured;
    final missing = s.missingPacks;
    final missingWords = missing.fold<int>(0, (a, p) => a + p.count);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelime paketleri'),
        actions: [
          if (_refreshing)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              tooltip: 'Listeyi yenile',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: Readable(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Text(
              '${s.words.length} kelime yüklü',
              style: t.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Paketler bir kere indirilir, sonra internetsiz çalışır. '
              'İndirdiğin paketi “Çalış” ile tek başına çalışabilirsin.',
              style: t.textTheme.bodyMedium?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (!s.settings.online)
              const _Notice(
                'İnternet özellikleri kapalı. Ayarlar > İnternet bölümünden açabilirsin.',
              )
            else if (missing.isNotEmpty)
              _BulkCard(
                count: missing.length,
                words: missingWords,
                progress: _bulk,
                onTap: canDownload ? () => _downloadMany(missing) : null,
              )
            else
              const _Notice('Tüm paketler yüklü.'),
            for (var g = 0; g < _groupTitles.length; g++) ...[
              Builder(
                builder: (context) {
                  final miss = missing.where((p) => _groupOf(p) == g).toList();
                  return SectionTitle(
                    _groupTitles[g],
                    trailing: miss.isEmpty || _bulk != null || !canDownload
                        ? null
                        : TextButton.icon(
                            onPressed: () => _downloadMany(miss),
                            icon: const Icon(Icons.download_rounded, size: 18),
                            label: Text(
                              miss.length == 1
                                  ? 'İndir'
                                  : '${miss.length} paketi indir',
                            ),
                          ),
                  );
                },
              ),
              for (final p in s.packIndex.where((p) => _groupOf(p) == g))
                _tile(context, s, p, canDownload),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, AppState s, PackInfo p, bool canDownload) {
    final t = Theme.of(context);
    final installed = s.installedPacks.containsKey(p.id);
    final update = s.packHasUpdate(p);
    final busy =
        _busy.contains(p.id) || (_bulk != null && (!installed || update));
    final (learned, seen, total) = s.packProgress(p.id);

    Widget action;
    if (busy) {
      action = const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    } else if (!installed || update) {
      action = FilledButton.tonalIcon(
        onPressed: canDownload ? () => _download(p) : null,
        icon: Icon(update ? Icons.system_update : Icons.download_rounded),
        label: Text(update ? 'Güncelle' : 'İndir'),
      );
    } else {
      action = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => StudyScreen(
                  mode: StudyMode.cards,
                  pool: s.packWords(p.id),
                  poolTitle: p.title,
                ),
              ),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Çalış'),
          ),
          if (!p.offline)
            PopupMenuButton<String>(
              tooltip: 'Paket seçenekleri',
              onSelected: (_) async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text('“${p.title}” kaldırılsın mı?'),
                    content: const Text(
                      'Kelimelerdeki ilerlemen silinmez; paketi tekrar indirirsen kaldığın yerden devam edersin.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Vazgeç'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Kaldır'),
                      ),
                    ],
                  ),
                );
                if (ok == true) await s.removePack(p.id);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rm', child: Text('Paketi kaldır')),
              ],
            )
          else
            const SizedBox(width: 8),
        ],
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.title,
                        style: t.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          LevelChip(p.lvl),
                          Text(
                            installed
                                ? '$total kelime · $learned öğrenildi'
                                : '${p.count} kelime',
                            style: t.textTheme.labelMedium?.copyWith(
                              color: t.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                action,
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                p.desc,
                style: t.textTheme.bodySmall?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (installed && total > 0) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: learned / total,
                    minHeight: 6,
                    semanticsLabel:
                        '${p.title}: $total kelimeden $learned öğrenildi, $seen görüldü',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BulkCard extends StatelessWidget {
  final int count, words;
  final (int, int)? progress;
  final VoidCallback? onTap;
  const _BulkCard({
    required this.count,
    required this.words,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final p = progress;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.field,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            p == null
                ? 'Hepsini bir kerede indir'
                : 'İndiriliyor: ${p.$1} / ${p.$2} paket',
            style: t.textTheme.titleMedium?.copyWith(
              color: c.onField,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$count paket · yaklaşık $words kelime. Sonra internetsiz çalışır.',
            style: t.textTheme.bodyMedium?.copyWith(color: c.onFieldMuted),
          ),
          const SizedBox(height: 12),
          if (p != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: p.$2 == 0 ? null : p.$1 / p.$2,
                minHeight: 8,
                color: c.onFieldTurquoise,
                backgroundColor: c.onFieldMuted.withValues(alpha: .25),
                semanticsLabel: 'Paketler indiriliyor',
              ),
            )
          else
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: c.onField,
                foregroundColor: c.field,
              ),
              onPressed: onTap,
              icon: const Icon(Icons.download_rounded),
              label: const Text('Tümünü indir'),
            ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final String text;
  const _Notice(this.text);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(
          Icons.info_outline_rounded,
          color: Theme.of(context).colorScheme.onSecondaryContainer,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
