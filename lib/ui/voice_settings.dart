import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../platform/lock_bridge.dart';
import '../services/speech.dart';

/// Ayarlar ekranına eklenecek "Ses ve telaffuz" bölümü.
///
/// Tamamen [Speech] statiklerini kullanır; dışarıdan parametre gerekmez.
/// [online] verilirse "Dene" düğmesindeki kelime kaydı bu ayara uyar.
class VoiceSettingsSection extends StatefulWidget {
  const VoiceSettingsSection({super.key, this.online = true});

  /// Uygulamanın "İnternet özellikleri" ayarı (isteğe bağlı).
  final bool online;

  @override
  State<VoiceSettingsSection> createState() => _VoiceSettingsSectionState();
}

class _VoiceSettingsSectionState extends State<VoiceSettingsSection>
    with WidgetsBindingObserver {
  static const _sample = 'The quick brown fox jumps over the lazy dog.';
  static const _sampleWord = 'resilient';

  bool? _hasEnglish;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Kullanıcı telefonun ses ayarlarından dönünce tekrar kontrol et.
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final ok = await Speech.hasEnglishVoice;
    if (mounted) setState(() => _hasEnglish = ok);
  }

  String _prettyVoice(Map<String, String> v) {
    final name = v['name'] ?? '';
    final locale = (v['locale'] ?? '').replaceAll('_', '-');
    return locale.isEmpty ? name : '$name ($locale)';
  }

  String _voiceTags(Map<String, String> v) {
    final tags = <String>[];
    tags.add(Speech.isNetworkVoice(v) ? 'İnternet gerekir' : 'Cihazda');
    final q = (v['quality'] ?? '').toLowerCase();
    if (q == 'very high' || q == 'premium') tags.add('çok yüksek kalite');
    if (q == 'high' || q == 'enhanced') tags.add('yüksek kalite');
    return tags.join(' · ');
  }

  Future<void> _pickVoice() async {
    final voices = await Speech.englishVoices();
    if (!mounted) return;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        final t = Theme.of(ctx);
        final current = Speech.voiceName;
        Widget mark(bool sel) => Icon(
          sel ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: sel ? t.colorScheme.primary : t.colorScheme.outline,
        );
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.75,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    'İngilizce ses seç',
                    style: t.textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: mark(current == null),
                  title: const Text('Otomatik (en iyi ses)'),
                  subtitle: const Text('Telefondaki en doğal İngilizce ses'),
                  onTap: () => Navigator.pop(ctx, ''),
                ),
                if (voices.isEmpty)
                  const ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('İngilizce ses bulunamadı'),
                    subtitle: Text(
                      'Telefonun ses ayarlarından İngilizce ses paketini indir.',
                    ),
                  ),
                for (final v in voices)
                  ListTile(
                    leading: mark(current == v['name']),
                    title: Text(_prettyVoice(v)),
                    subtitle: Text(_voiceTags(v)),
                    trailing: IconButton(
                      tooltip: 'Dinle',
                      icon: const Icon(Icons.play_arrow),
                      onPressed: () =>
                          Speech.preview(v['name'] ?? '', v['locale'] ?? ''),
                    ),
                    onTap: () => Navigator.pop(ctx, v['name'] ?? ''),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null) return;
    setState(() => Speech.voiceName = picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final showInstall =
        !kIsWeb && (LockBridge.isAndroid || _hasEnglish == false);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(
            'Ses ve telaffuz',
            style: t.textTheme.titleSmall?.copyWith(
              color: t.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.record_voice_over_outlined),
          title: const Text('Aksan'),
          trailing: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'us', label: Text('Amerikan')),
              ButtonSegment(value: 'uk', label: Text('İngiliz')),
            ],
            selected: {Speech.accent},
            showSelectedIcon: false,
            onSelectionChanged: (v) => setState(() => Speech.accent = v.first),
          ),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.graphic_eq),
          title: const Text('Gerçek insan sesi (kelimeler için)'),
          subtitle: const Text('İnternetten, Wiktionary kayıtları'),
          value: Speech.useRecordings,
          onChanged: (v) => setState(() => Speech.useRecordings = v),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.slow_motion_video),
          title: const Text('Yavaş konuş'),
          value: Speech.slow,
          onChanged: (v) => setState(() => Speech.slow = v),
        ),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text('Ses'),
          subtitle: Text(Speech.voiceName ?? 'Otomatik (en iyi ses)'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _pickVoice,
        ),
        ListTile(
          leading: const Icon(Icons.play_circle_outline),
          title: const Text('Dene'),
          subtitle: const Text(_sample),
          onTap: () => Speech.sayTts(_sample),
          trailing: ActionChip(
            avatar: const Icon(Icons.volume_up, size: 18),
            label: const Text(_sampleWord),
            onPressed: () => Speech.say(_sampleWord, online: widget.online),
          ),
        ),
        if (showInstall)
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('İngilizce ses paketini yükle'),
            subtitle: const Text(
              'Telefonun ses ayarlarında Google\'ın İngilizce sesini indir; '
              'telaffuz çok daha doğal olur',
            ),
            trailing: const Icon(Icons.open_in_new),
            onTap: LockBridge.openTtsSettings,
          ),
      ],
    );
  }
}
