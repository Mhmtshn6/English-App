import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/updater.dart';
import 'ghost.dart';

/// Uygulama açılınca sessizce bakar; yeni sürüm varsa bir kez sorar.
/// "Sonra" denilen sürüm için bir daha kendiliğinden sormaz (ayarlardan
/// her zaman güncellenebilir).
Future<void> maybeOfferUpdate(BuildContext context) async {
  if (!Updater.supported) return;
  try {
    final u = await Updater.check();
    if (u == null || !context.mounted) return;
    final p = await SharedPreferences.getInstance();
    if (p.getInt('update_skipped') == u.build || !context.mounted) return;
    final later = await showUpdateSheet(context, u);
    if (later) await p.setInt('update_skipped', u.build);
  } catch (_) {
    // İnternet yoksa sessizce geç.
  }
}

/// Yeni sürümü anlatır, indirip kurulum ekranını açar.
/// "Sonra" seçilirse true döner.
Future<bool> showUpdateSheet(BuildContext context, UpdateInfo u) async {
  final r = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _UpdateSheet(u),
  );
  return r ?? true;
}

class _UpdateSheet extends StatefulWidget {
  final UpdateInfo u;
  const _UpdateSheet(this.u);
  @override
  State<_UpdateSheet> createState() => _UpdateSheetState();
}

class _UpdateSheetState extends State<_UpdateSheet> {
  double? _progress;
  String? _path;
  String? _error;
  bool _needPermission = false;

  Future<void> _go() async {
    setState(() {
      _error = null;
      _progress ??= 0;
    });
    try {
      _path ??= await Updater.download(
        widget.u,
        (v) => mounted ? setState(() => _progress = v) : null,
      );
      final ok = await Updater.install(_path!);
      if (!mounted) return;
      setState(() {
        _progress = 1;
        _needPermission = !ok;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _progress = null;
        _error = 'İndirilemedi. İnternetini kontrol edip tekrar dene.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final u = widget.u;
    final busy = _progress != null && _path == null;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GhostSays(
              u.version.isEmpty
                  ? 'Yeni sürüm hazır!'
                  : 'Yeni sürüm hazır: ${u.version}',
              size: 56,
              mood: GhostMood.party,
            ),
            if (u.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(u.notes, style: t.textTheme.bodyMedium),
            ],
            const SizedBox(height: 16),
            if (busy) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progress == 0 ? null : _progress,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'İniyor… %${((_progress ?? 0) * 100).round()}',
                textAlign: TextAlign.center,
                style: t.textTheme.labelMedium,
              ),
            ] else ...[
              if (_needPermission)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Açılan ekranda "Bu kaynaktan izin ver"i aç, sonra geri '
                    'gelip "Kur"a bas. Bu yalnızca ilk seferde gerekir.',
                    style: t.textTheme.bodyMedium,
                  ),
                ),
              if (_path != null && !_needPermission)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Açılan ekranda "Yükle"ye bas. Kelimelerin ve ilerlemen '
                    'olduğu gibi kalır.',
                    style: t.textTheme.bodyMedium,
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    _error!,
                    style: t.textTheme.bodyMedium?.copyWith(
                      color: t.colorScheme.error,
                    ),
                  ),
                ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _go,
                icon: const Icon(Icons.system_update_rounded),
                label: Text(_path == null ? 'Güncelle' : 'Kur'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Sonra'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
