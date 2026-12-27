import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../services/usage.dart';
import '../logic/groups.dart';
import '../models/settings.dart';
import '../platform/lock_bridge.dart';
import '../services/reminders.dart';
import 'common.dart';
import 'ios_widget_guide.dart';
import 'feedback_sheet.dart';
import 'like_flow.dart';
import 'packs_screen.dart';
import 'palette_picker.dart';
import 'update_sheet.dart';
import 'words_screen.dart';
import '../services/updater.dart';
import 'voice_settings.dart';

/// Ayarlar: ana sayfada yalnızca sık kullanılanlar; ayrıntılar alt sayfalarda.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  Map<String, bool> _perms = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPerms();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPerms();
  }

  Future<void> _refreshPerms() async {
    final p = await LockBridge.permissions();
    if (mounted) setState(() => _perms = p);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final st = s.settings;
    final rt = s.reminderTime;
    final missingPerms = _perms.values.where((v) => !v).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: Readable(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // ---------------- Çalışma ----------------
            const _Header('Çalışma'),
            _Group(
              children: [
                ListTile(
                  leading: const Icon(Icons.style_outlined),
                  title: const Text('Kelimeler'),
                  subtitle: const Text('Öğrendiklerin ve kendi eklediklerin'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const WordsScreen()),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Hedefin'),
                  subtitle: Text(
                    st.goal.isEmpty
                        ? 'Seçilmedi'
                        : AppSettings.goalName(st.goal),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickGoal(context),
                ),
                ListTile(
                  leading: const Icon(Icons.today_outlined),
                  title: const Text('Günlük hedef'),
                  subtitle: Text('Günde ${st.dailyGoal} cevap'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickDailyGoal(context),
                ),
                ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: const Text('Sınav tarihi'),
                  subtitle: Text(
                    st.examDay.isEmpty
                        ? 'Yok · eklersen kalan günü görürsün'
                        : '${st.examDay.split('-').reversed.join('.')} · ${s.daysToExam ?? 0} gün kaldı',
                  ),
                  trailing: st.examDay.isEmpty
                      ? const Icon(Icons.chevron_right_rounded)
                      : IconButton(
                          tooltip: 'Tarihi kaldır',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () =>
                              s.updateSettings((x) => x.examDay = ''),
                        ),
                  onTap: () => _pickExamDay(context),
                ),
                ListTile(
                  leading: const Icon(Icons.layers_outlined),
                  title: const Text('Seviyeler ve konular'),
                  subtitle: Text(
                    st.levels.map(AppSettings.levelName).join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(context, const _LevelsPage()),
                ),
              ],
            ),

            // ---------------- Kilit ekranı ve widget ----------------
            const _Header('Kilit ekranı ve widget'),
            _Group(
              children: [
                if (LockBridge.lockScreenSupported)
                  SwitchListTile(
                    secondary: const Icon(Icons.lock_outline_rounded),
                    title: const Text('Kilit ekranında kelime'),
                    subtitle: const Text(
                      'Bildirimde bir kelime. Aşağı çekince anlamı ve '
                      'Bildim / Emin değilim / Bilemedim düğmeleri',
                    ),
                    value: st.lockEnabled,
                    onChanged: (v) async {
                      if (v && _perms['notifications'] == false) {
                        await LockBridge.request('notifications');
                      }
                      await s.updateSettings((x) => x.lockEnabled = v);
                      _refreshPerms();
                    },
                  )
                else if (LockBridge.isIOS)
                  ListTile(
                    leading: const Icon(Icons.widgets_outlined),
                    title: const Text('Widget\'ı ekle'),
                    subtitle: const Text('Kilit ekranına ve ana ekrana'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showIosWidgetGuide(context),
                  ),
                if (LockBridge.widgetSupported) ...[
                  ListTile(
                    leading: const Icon(Icons.style_outlined),
                    title: const Text('Hangi kelimeler çıksın?'),
                    subtitle: Text(_widgetGroupName(st.widgetGroup)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _pickWidgetGroup(context),
                  ),
                  if (LockBridge.lockScreenSupported)
                    const ListTile(
                      leading: Icon(Icons.repeat_rounded),
                      title: Text('Kelime ne zaman değişir?'),
                      subtitle: Text(
                        'Cevap verince. Bildirimden cevaplarsan sıradaki kelime gelir.',
                      ),
                    )
                  else
                    ListTile(
                      leading: const Icon(Icons.timer_outlined),
                      title: const Text('Kelime ne sıklıkla değişsin?'),
                      subtitle: Text(_minutesName(st.widgetMinutes)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickChoice<int>(
                        context,
                        title: 'Widget\'taki kelime değişsin',
                        value: st.widgetMinutes,
                        options: const [
                          (0, 'Cevap verince · ✓ / ✕ düğmeleriyle (önerilen)'),
                          (5, '5 dakikada bir'),
                          (15, '15 dakikada bir'),
                          (30, '30 dakikada bir'),
                        ],
                        onPick: (v) =>
                            s.updateSettings((x) => x.widgetMinutes = v),
                      ),
                    ),
                  if (LockBridge.lockScreenSupported && missingPerms > 0)
                    ListTile(
                      leading: Icon(
                        Icons.error_outline,
                        color: Cini.of(context).unsure,
                      ),
                      title: const Text('İzinleri tamamla'),
                      subtitle: Text(
                        'Bildirim izni yok, kelime kilit ekranında görünmez',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        await _open(context, const _PermissionsPage());
                        _refreshPerms();
                      },
                    ),
                ] else
                  const ListTile(
                    leading: Icon(Icons.phone_android),
                    title: Text('Telefonda çalışır'),
                    subtitle: Text(
                      'Android\'de kilit ekranı kartı, iPhone\'da kilit ekranı widget\'ı.',
                    ),
                  ),
              ],
            ),

            // ---------------- Gizlilik ----------------
            const _Header('Gizlilik'),
            _Group(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.insights_outlined),
                  title: const Text('Kullanım verisi paylaş'),
                  subtitle: const Text(
                    'Hangi bölümlerin kullanıldığı, rastgele bir numarayla. '
                    'Ad ve yazdıkların gitmez. Kapatınca sunucudaki kayıt silinir.',
                  ),
                  value: st.shareStats,
                  onChanged: (v) async {
                    await s.updateSettings((x) => x.shareStats = v);
                    await Usage.setEnabled(v, info: s.usageInfo);
                  },
                ),
              ],
            ),

            // ---------------- Ses ----------------
            const _Header('Ses'),
            _Group(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: const Text('Kelimeleri seslendir'),
                  value: st.tts,
                  onChanged: (v) => s.updateSettings((x) => x.tts = v),
                ),
                if (st.tts)
                  ListTile(
                    leading: const Icon(Icons.record_voice_over_outlined),
                    title: const Text('Ses ve aksan'),
                    subtitle: const Text('Amerikan / İngiliz, hız, ses seçimi'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _open(context, const _VoicePage()),
                  ),
              ],
            ),

            // ---------------- Hatırlatıcı ----------------
            const _Header('Hatırlatıcı'),
            _Group(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Seri hatırlatıcı'),
                  subtitle: Text(
                    Reminders.supported
                        ? "O gün çalışmadıysan ${_hhmm(rt.hour, rt.minute)}'de hatırlatır. "
                              'Pazar akşamı da haftalık rapor gelir.'
                        : 'Bildirimler telefonda çalışır',
                  ),
                  value: st.reminders,
                  onChanged: Reminders.supported
                      ? (v) async {
                          if (v) await Reminders.requestPermission();
                          await s.updateSettings((x) => x.reminders = v);
                        }
                      : null,
                ),
                if (st.reminders && Reminders.supported) ...[
                  SwitchListTile(
                    secondary: const Icon(Icons.auto_awesome_outlined),
                    title: const Text('Akıllı saat'),
                    subtitle: Text(
                      !st.smartReminder
                          ? 'Kapalı: seçtiğin saatte hatırlatır'
                          : rt.learned
                          ? 'Genelde çalıştığın saatten yarım saat önce: ${_hhmm(rt.hour, rt.minute)}'
                          : 'Birkaç gün çalışınca saatini öğrenip ona göre hatırlatırım',
                    ),
                    value: st.smartReminder,
                    onChanged: (v) =>
                        s.updateSettings((x) => x.smartReminder = v),
                  ),
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: Text(
                      st.smartReminder ? 'Saat (öğrenene kadar)' : 'Saat',
                    ),
                    trailing: Text(
                      _hhmm(st.reminderHour, st.reminderMinute),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: st.reminderHour,
                          minute: st.reminderMinute,
                        ),
                      );
                      if (picked != null) {
                        await s.updateSettings((x) {
                          x.reminderHour = picked.hour;
                          x.reminderMinute = picked.minute;
                        });
                      }
                    },
                  ),
                ],
              ],
            ),

            // ---------------- Görünüm ----------------
            const _Header('Görünüm'),
            _Group(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: PalettePicker(),
                ),
                ListTile(
                  leading: const Icon(Icons.contrast_rounded),
                  title: const Text('Açık / koyu'),
                  trailing: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('Oto'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {st.themeMode},
                    onSelectionChanged: (v) =>
                        s.updateSettings((x) => x.themeMode = v.first),
                  ),
                ),
              ],
            ),

            const _Header('Destek'),
            _Group(
              children: [
                ListTile(
                  leading: const Icon(Icons.mail_outline_rounded),
                  title: const Text('Bize yaz'),
                  subtitle: const Text(
                    'Öneri, hata, yanlış kelime. İsimsiz gider.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showFeedbackSheet(context),
                ),
                ListTile(
                  leading: const Icon(Icons.group_add_outlined),
                  title: const Text('Arkadaşlarına öner'),
                  subtitle: const Text('Bi Bak bağlantısını paylaş'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: invite,
                ),
                ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: const Text('Tanıtımı tekrar izle'),
                  subtitle: const Text('Bubu ekranları bölüm bölüm anlatır'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  // Ana sekme bunu görünce Ana sayfaya geçip tanıtımı başlatır.
                  onTap: () => s.updateSettings((x) {
                    x.tourSeen = false;
                    x.seenIntros.clear();
                  }),
                ),
                if (Updater.supported) const _UpdateTile(),
              ],
            ),

            const SizedBox(height: 12),
            _Group(
              children: [
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: const Text('Gelişmiş'),
                  subtitle: const Text('İnternet, paketler, yedek, sıfırlama'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(context, const _AdvancedPage()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Seçim pencereleri ----------------

  Future<void> _pickGoal(BuildContext context) async {
    final s = AppScope.read(context);
    final g = await showDialog<String>(
      context: context,
      builder: (c) => SimpleDialog(
        title: const Text('Ne için çalışıyorsun?'),
        children: [
          for (final (id, title, sub) in AppSettings.goals)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, id),
              child: ListTile(title: Text(title), subtitle: Text(sub)),
            ),
        ],
      ),
    );
    if (g == null) return;
    await s.updateSettings((x) {
      x.goal = g;
      final lvl = AppSettings.cefrLevels.firstWhere(
        x.levels.contains,
        orElse: () => 'B1',
      );
      x.levels.addAll(AppSettings.levelsFor(g, lvl));
    });
  }

  Future<void> _pickDailyGoal(BuildContext context) {
    final s = AppScope.read(context);
    return _pickChoice<int>(
      context,
      title: 'Günde kaç cevap?',
      value: s.settings.dailyGoal,
      options: const [
        (10, '10 · rahat'),
        (20, '20 · düzenli'),
        (40, '40 · ciddi'),
        (60, '60 · sınav modu'),
      ],
      // Yeni kelime sayısı hedefe göre kendiliğinden ayarlanır.
      onPick: (v) => s.updateSettings((x) {
        x.dailyGoal = v;
        x.newPerDay = (v ~/ 2).clamp(5, 30);
      }),
    );
  }

  Future<void> _pickExamDay(BuildContext context) async {
    final s = AppScope.read(context);
    final d = await showDatePicker(
      context: context,
      firstDate: s.now,
      lastDate: s.now.add(const Duration(days: 730)),
      initialDate: s.now.add(const Duration(days: 60)),
      helpText: 'Sınav tarihin',
    );
    if (d == null) return;
    final key =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    await s.updateSettings((x) => x.examDay = key);
  }

  Future<void> _pickWidgetGroup(BuildContext context) {
    final s = AppScope.read(context);
    return _pickChoice<String>(
      context,
      title: 'Kilit ekranında hangi kelimeler?',
      value: s.settings.widgetGroup,
      options: [
        ('auto', _widgetGroupName('auto')),
        for (final g in WordGroup.values) (g.id, _widgetGroupName(g.id)),
      ],
      onPick: (v) => s.updateSettings((x) => x.widgetGroup = v),
    );
  }

  static String _widgetGroupName(String id) => switch (WordGroup.byId(id)) {
    null => 'Karışık · tekrarı gelenler ve yeniler (önerilen)',
    WordGroup.fresh => 'Yeni kelimeler',
    WordGroup.struggling => 'Zorlandıklarım',
    WordGroup.review => 'Tekrar · gördüğüm tüm kelimeler',
  };

  static String _minutesName(int m) =>
      m <= 0 ? 'Cevap verince değişir' : '$m dakikada bir';

  static String _hhmm(int h, int m) =>
      '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

// ---------------- Ortak parçalar ----------------

Future<void> _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

Future<void> _pickChoice<T>(
  BuildContext context, {
  required String title,
  required T value,
  required List<(T, String)> options,
  required Future<void> Function(T v) onPick,
}) async {
  final v = await showDialog<T>(
    context: context,
    builder: (c) => SimpleDialog(
      title: Text(title),
      children: [
        RadioGroup<T>(
          groupValue: value,
          onChanged: (x) => Navigator.pop(c, x),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (val, label) in options)
                RadioListTile<T>(value: val, title: Text(label)),
            ],
          ),
        ),
      ],
    ),
  );
  if (v != null && v != value) await onPick(v);
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// Bir bölümün satırlarını tek kart içinde toplar.
/// Siteden kurulan Android APK'sında: yüklü sürüm ve "Güncellemeleri denetle".
class _UpdateTile extends StatefulWidget {
  const _UpdateTile();
  @override
  State<_UpdateTile> createState() => _UpdateTileState();
}

class _UpdateTileState extends State<_UpdateTile> {
  InstalledApp? _me;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Updater.installed().then((v) {
      if (mounted) setState(() => _me = v);
    });
  }

  Future<void> _check() async {
    setState(() => _busy = true);
    final m = ScaffoldMessenger.of(context);
    try {
      final u = await Updater.check();
      if (!mounted) return;
      if (u == null) {
        m.showSnackBar(
          const SnackBar(content: Text('En güncel sürümü kullanıyorsun.')),
        );
      } else {
        await showUpdateSheet(context, u);
      }
    } catch (_) {
      m.showSnackBar(
        const SnackBar(content: Text('Denetlenemedi. İnternetini kontrol et.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = _me;
    return ListTile(
      leading: const Icon(Icons.system_update_rounded),
      title: const Text('Güncellemeleri denetle'),
      subtitle: Text(
        me == null
            ? 'Sürüm bilgisi alınıyor…'
            : 'Sürüm ${me.version} (${me.build})',
      ),
      trailing: _busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.chevron_right_rounded),
      onTap: _busy ? null : _check,
    );
  }
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, w) in children.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 56),
            w,
          ],
        ],
      ),
    ),
  );
}

// ---------------- Alt sayfalar ----------------

class _LevelsPage extends StatelessWidget {
  const _LevelsPage();
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final st = s.settings;
    final t = Theme.of(context);
    Widget chips(List<String> codes) => Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final l in codes)
          FilterChip(
            label: Text('${AppSettings.levelName(l)} · ${s.countForLevel(l)}'),
            selected: st.levels.contains(l),
            onSelected: (v) => s.updateSettings((x) {
              if (v) {
                x.levels.add(l);
              } else if (x.levels.length > 1) {
                x.levels.remove(l);
              }
            }),
          ),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Seviyeler ve konular')),
      body: Readable(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Yeni kelimeler seçtiğin seviyelerden gelir.',
              style: t.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Text('Seviye', style: t.textTheme.titleSmall),
            const SizedBox(height: 8),
            chips(AppSettings.cefrLevels),
            const SizedBox(height: 20),
            Text('Konu', style: t.textTheme.titleSmall),
            const SizedBox(height: 8),
            chips(AppSettings.topicLevels),
            const SizedBox(height: 20),
            Text(
              'Sayı 0 ise o paketi henüz indirmedin.',
              style: t.textTheme.bodySmall?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _open(context, const PacksScreen()),
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('Kelime paketleri'),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoicePage extends StatelessWidget {
  const _VoicePage();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context).settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Ses ve aksan')),
      body: Readable(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [VoiceSettingsSection(online: st.online)],
        ),
      ),
    );
  }
}

class _PermissionsPage extends StatefulWidget {
  const _PermissionsPage();
  @override
  State<_PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<_PermissionsPage>
    with WidgetsBindingObserver {
  Map<String, bool> _perms = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final p = await LockBridge.permissions();
    if (mounted) setState(() => _perms = p);
  }

  Widget _perm(String key, String title, String sub) {
    final granted = _perms[key];
    if (granted == null) return const SizedBox.shrink();
    final c = Cini.of(context);
    return ListTile(
      leading: Icon(
        granted ? Icons.check_circle : Icons.error_outline,
        color: granted ? c.green : c.unsure,
      ),
      title: Text(title),
      subtitle: Text(sub),
      trailing: granted ? null : const Text('İzin ver'),
      onTap: granted ? null : () => LockBridge.request(key),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kilit ekranı izinleri')),
    body: Readable(
      child: ListView(
        children: [
          _perm(
            'notifications',
            'Bildirim izni',
            'Kelimenin kilit ekranında görünmesi için',
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Kilit ekranında görünmüyorsa'),
            subtitle: const Text(
              'Telefon ayarları > Bildirimler > Kilit ekranı bildirimleri: '
              '"Tüm içeriği göster" seçili olmalı. Uygulamanın bildirim '
              'ayarlarında "Kilit ekranında kelime" kanalı açık olsun.',
            ),
            onTap: () => LockBridge.request('appSettings'),
          ),
        ],
      ),
    ),
  );
}

class _AdvancedPage extends StatelessWidget {
  const _AdvancedPage();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final st = s.settings;
    final t = Theme.of(context);
    void toast(String m) =>
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

    return Scaffold(
      appBar: AppBar(title: const Text('Gelişmiş')),
      body: Readable(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const _Header('İnternet'),
            _Group(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.wifi_rounded),
                  title: const Text('İnternet özellikleri'),
                  subtitle: const Text(
                    'Paket indirme, gerçek ses kayıtları, örnek cümleler, sözlük. '
                    'Kapalıyken tamamen internetsiz çalışır.',
                  ),
                  value: st.online,
                  onChanged: (v) => s.updateSettings((x) => x.online = v),
                ),
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: const Text('Kelime paketleri'),
                  subtitle: Text(
                    '${s.installedPacks.length}/${s.packIndex.length} paket · ${s.words.length} kelime',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(context, const PacksScreen()),
                ),
                ListTile(
                  leading: const Icon(Icons.dns_outlined),
                  title: const Text('Paket sunucusu'),
                  subtitle: Text(
                    s.packServerConfigured ? s.packBaseUrl : 'Varsayılan',
                  ),
                  onTap: () => _editText(
                    context,
                    title: 'Paket sunucusu adresi',
                    hint: 'https://.../packs/',
                    initial: st.packBaseUrl,
                    onSave: (v) async {
                      await s.updateSettings((x) => x.packBaseUrl = v.trim());
                      final err = await s.refreshPackIndex();
                      if (context.mounted) {
                        toast(
                          err ?? 'Bağlantı başarılı, paket listesi güncellendi',
                        );
                      }
                    },
                  ),
                ),
              ],
            ),

            const _Header('Yedek'),
            _Group(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload),
                  title: const Text('İlerlemeyi kopyala'),
                  subtitle: const Text('Yedek metni panoya kopyalanır'),
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(text: s.exportBackup()),
                    );
                    if (context.mounted) toast('Yedek panoya kopyalandı');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.download),
                  title: const Text('Yedekten geri yükle'),
                  subtitle: const Text('Panodaki yedek metni içe aktarılır'),
                  onTap: () async {
                    final d = await Clipboard.getData('text/plain');
                    final ok =
                        d?.text != null && await s.importBackup(d!.text!);
                    if (context.mounted) {
                      toast(
                        ok ? 'Yedek geri yüklendi' : 'Panoda geçerli yedek yok',
                      );
                    }
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever,
                    color: t.colorScheme.error,
                  ),
                  title: Text(
                    'Tüm ilerlemeyi sıfırla',
                    style: TextStyle(color: t.colorScheme.error),
                  ),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Emin misin?'),
                        content: const Text(
                          'Seri, rozetler ve tüm kelime ilerlemen silinir. '
                          'Kendi eklediğin kelimeler kalır.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Vazgeç'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Sıfırla'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) await s.resetAll();
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Bi Bak · ${s.words.length} kelime\n'
                'Ses kayıtları: Wikimedia Commons / Wiktionary (CC BY-SA)\n'
                'Örnek cümleler: Tatoeba (CC BY 2.0 FR)',
                textAlign: TextAlign.center,
                style: t.textTheme.labelSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editText(
    BuildContext context, {
    required String title,
    required String hint,
    required String initial,
    bool obscure = false,
    required Future<void> Function(String v) onSave,
  }) async {
    final c = TextEditingController(text: initial);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          obscureText: obscure,
          autocorrect: false,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    c.dispose();
    if (v != null) await onSave(v);
  }
}
