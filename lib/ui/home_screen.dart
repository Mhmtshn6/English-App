import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/settings.dart';
import '../logic/groups.dart';
import '../platform/lock_bridge.dart';
import 'common.dart';
import 'ghost.dart';
import 'house_view.dart';
import 'speak_screen.dart';
import 'task_screen.dart';
import '../logic/companion.dart';
import 'ios_widget_guide.dart';
import 'journey_screen.dart';
import 'packs_screen.dart';
import 'quick_screen.dart';
import 'study_screen.dart';
import 'tour.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback openSettings;
  const HomeScreen({super.key, required this.openSettings});

  void _study(BuildContext context, StudyMode m, WordGroup group) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => StudyScreen(mode: m, group: group),
        ),
      );

  /// Hedefe göre modların sırası: sınava hazırlanan önce sınav tarzını görür.
  static List<(StudyMode, IconData, String, String)> _modes(String goal) {
    const cards = (
      StudyMode.cards,
      Icons.style_outlined,
      'Kartlar',
      'Gör, hatırla, kendini puanla',
    );
    const quiz = (
      StudyMode.quiz,
      Icons.checklist_rounded,
      'Quiz',
      'Dört şıktan doğru anlamı seç',
    );
    const cloze = (
      StudyMode.cloze,
      Icons.short_text_rounded,
      'Boşluk doldurma',
      'YDS tarzı: cümledeki boşluğa doğru kelime',
    );
    const listen = (
      StudyMode.listening,
      Icons.hearing_rounded,
      'Dinle ve seç',
      'Duyduğun kelimenin anlamını bul',
    );
    const reverse = (
      StudyMode.reverseQuiz,
      Icons.swap_horiz_rounded,
      'Ters quiz',
      'Türkçeden İngilizceye',
    );
    const typing = (
      StudyMode.typing,
      Icons.keyboard_outlined,
      'Yazma',
      'Kelimeyi kendin yaz',
    );
    return switch (goal) {
      'yds' => [cloze, quiz, cards, reverse, typing, listen],
      'ielts' => [listen, cloze, quiz, cards, typing, reverse],
      _ => [quiz, cards, listen, cloze, reverse, typing],
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    final goal = s.settings.dailyGoal;
    final today = s.todayCount;
    final group = s.studyGroup;
    final groupList = s.groupWords(group);
    final atRisk = s.stats.streakAtRisk(s.now);
    final exam = s.daysToExam;
    final bulk = s.bulkProgress;
    final recommended = s.settings.online && bulk == null
        ? s.missingRecommended
        : const <String>[];
    // Pano en fazla 20 karo: büyük hedeflerde her karo birden çok cevap sayar.
    final per = goal <= 20 ? 1 : (goal / 20).ceil();
    final tiles = (goal / per).ceil();
    final glazed = (today / per).floor().clamp(0, tiles);

    return Scaffold(
      backgroundColor: t.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // ---- Kobalt pano: selam, seri, bugünkü çini panosu ----
          SliverToBoxAdapter(
            child: Container(
              key: TourKeys.board,
              color: c.field,
              child: SafeArea(
                bottom: false,
                child: Readable(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                exam == 0
                                    ? 'Bugün sınav günü!'
                                    : exam != null
                                    ? '${AppSettings.goalName(s.settings.goal).split(' ').first} sınavına $exam gün'
                                          .trim()
                                    : _greeting(s.now.hour),
                                style: t.textTheme.titleMedium?.copyWith(
                                  color: c.onField,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _Counter(
                              icon: Icons.local_fire_department_rounded,
                              value: s.streak,
                              color: atRisk ? c.onFieldWarn : c.onFieldBole,
                              label: 'Günlük seri: ${s.streak} gün',
                            ),
                            const SizedBox(width: 8),
                            _Counter(
                              icon: Icons.ac_unit_rounded,
                              value: s.stats.freezes,
                              color: c.onFieldTurquoise,
                              label: 'Seri dondurucu: ${s.stats.freezes}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => showWardrobe(context),
                          child: GhostSays(
                            _bubuSays(s, atRisk),
                            size: 64,
                            onField: true,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          today >= goal
                              ? 'Bugünkü pano tamam'
                              : 'Bugün $today / $goal',
                          style: t.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: c.onField,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TilePanel(total: tiles, filled: glazed),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Readable(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ---- Paket indirme durumu / önerisi ----
                    if (bulk != null) ...[
                      _Banner(
                        icon: Icons.download_rounded,
                        title: 'Kelime paketlerin indiriliyor',
                        sub: '${bulk.$1} / ${bulk.$2} paket hazır',
                        progress: bulk.$2 == 0 ? null : bulk.$1 / bulk.$2,
                      ),
                      const SizedBox(height: 12),
                    ] else if (recommended.isNotEmpty) ...[
                      _Banner(
                        icon: Icons.inventory_2_outlined,
                        title: s.settings.goal.isEmpty
                            ? 'Daha fazla kelime indir'
                            : '${AppSettings.goalName(s.settings.goal)} paketlerin hazır değil',
                        sub:
                            '${recommended.length} paket önerildi, bir kere iner sonra internetsiz çalışır',
                        action: 'İndir',
                        onAction: () => s.downloadPacks(recommended),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // ---- Türkiye yolculuğu ----
                    const JourneyCard(),
                    const SizedBox(height: 12),

                    // ---- Günün görevi ----
                    KeyedSubtree(key: TourKeys.task, child: const TaskCard()),
                    const SizedBox(height: 20),

                    // ---- Ne çalışalım? (grup seçimi) ----
                    _GroupPicker(
                      key: TourKeys.groups,
                      selected: group,
                      counts: {
                        for (final g in WordGroup.values)
                          g: g == group
                              ? groupList.length
                              : s.groupWords(g).length,
                      },
                      onSelect: (g) =>
                          s.updateSettings((x) => x.studyGroup = g.id),
                    ),
                    const SizedBox(height: 14),

                    // ---- Seçili gruptan sıradaki kelime ----
                    if (groupList.isNotEmpty) ...[
                      TileFrame(
                        key: TourKeys.card,
                        onTap: () => _study(context, StudyMode.cards, group),
                        semanticsHint:
                            'Sıradaki kelime. Kartlarla çalışmaya başla',
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(32, 22, 24, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      groupList.first.en,
                                      style: headword(context, size: 38),
                                    ),
                                  ),
                                  SpeakButton(groupList.first.en),
                                ],
                              ),
                              const SizedBox(height: 6),
                              LevelChip(groupList.first.lvl),
                              const SizedBox(height: 8),
                              Text(
                                switch (group) {
                                  WordGroup.fresh => 'Anlamını biliyor musun?',
                                  WordGroup.struggling => 'Bunu karıştırmıştın. Şimdi hatırlıyor musun?',
                                  WordGroup.review => 'Hâlâ hatırlıyor musun?',
                                },
                                style: t.textTheme.bodyMedium?.copyWith(
                                  color: t.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(60),
                      ),
                      onPressed: groupList.isEmpty
                          ? null
                          : () => _study(
                              context,
                              _modes(s.settings.goal).first.$1 ==
                                      StudyMode.cloze
                                  ? StudyMode.cloze
                                  : StudyMode.cards,
                              group,
                            ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(
                        groupList.isEmpty
                            ? switch (group) {
                                WordGroup.fresh => 'Yeni kelime kalmadı',
                                WordGroup.struggling =>
                                  'Zorlandığın kelime yok',
                                WordGroup.review => 'Önce yeni kelime öğren',
                              }
                            : 'Başla · ${group.title}',
                      ),
                    ),

                    if ((LockBridge.lockScreenSupported || LockBridge.isIOS) &&
                        !s.settings.lockEnabled) ...[
                      const SizedBox(height: 8),
                      Card(
                        color: t.colorScheme.secondaryContainer,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: Icon(
                            Icons.lock_outline_rounded,
                            color: t.colorScheme.onSecondaryContainer,
                          ),
                          title: Text(
                            LockBridge.isIOS
                                ? 'Kilit ekranına kelime widget\'ı ekle'
                                : 'Kilit ekranında kelime göster',
                          ),
                          subtitle: Text(
                            LockBridge.isIOS
                                ? 'Telefona her baktığında bir kelime.'
                                : 'Kilit ekranı bildiriminde bir kelime, oradan cevapla.',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: LockBridge.isIOS
                              ? () => showIosWidgetGuide(context)
                              : openSettings,
                        ),
                      ),
                    ],

                    const SectionTitle('Çalışma yolları'),
                    // Sade: hızlı tur + hedefe göre ilk iki yol; gerisi tek
                    // dokunuşla açılan listede.
                    Card(
                      child: Column(
                        children: [
                          _ModeRow(
                            Icons.bolt_rounded,
                            'Hızlı tur · 30 saniye',
                            s.settings.quickBest > 0
                                ? 'Rekorun: ${s.settings.quickBest} doğru. Kırabilir misin?'
                                : 'Süre bitmeden kaç kelime bilebilirsin?',
                            () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const QuickRoundScreen(),
                              ),
                            ),
                          ),
                          for (final m in _modes(s.settings.goal).take(2)) ...[
                            const Divider(indent: 56),
                            _ModeRow(
                              m.$2,
                              m.$3,
                              m.$4,
                              () => _study(context, m.$1, s.studyGroup),
                            ),
                          ],
                          const Divider(indent: 56),
                          _ModeRow(
                            Icons.more_horiz_rounded,
                            'Tüm çalışma yolları',
                            'Dinle, yaz, ters quiz, sesli pratik ve diğerleri',
                            () => _allModes(context),
                          ),
                        ],
                      ),
                    ),

                    // ---- Bubu'nun evi ----
                    const SizedBox(height: 20),
                    KeyedSubtree(key: TourKeys.house, child: const HouseCard()),

                    // ---- Yakında ----
                    const SizedBox(height: 20),
                    const _ComingSoonCard(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Tüm çalışma yolları (ana sayfa sade kalsın diye ayrı listede).
  void _allModes(BuildContext context) {
    final s = AppScope.read(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final m in _modes(s.settings.goal))
                _ModeRow(m.$2, m.$3, m.$4, () {
                  Navigator.pop(ctx);
                  _study(context, m.$1, s.studyGroup);
                }),
              _ModeRow(
                Icons.mic_none_rounded,
                'Sesli pratik (Beta)',
                'Kelimeyi söyle, $ghostName dinlesin',
                () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SpeakScreen()),
                  );
                },
              ),
              _ModeRow(
                Icons.inventory_2_outlined,
                'Kelime paketleri',
                '${s.words.length} kelime yüklü · ${s.missingPacks.length} paket daha var',
                () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PacksScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  /// Bubu'nun o anki sözü: canlılığa, seriye ve göreve göre.
  static String _bubuSays(AppState s, bool atRisk) {
    final v = s.ghostVitality;
    final task = s.todayTask;
    if (v < 0.5) {
      return 'Çok soldum... ${s.ghostDaysMissed} gündür yoktun. Tek bir kelimeyle rengim geri gelir.';
    }
    // Özel gün (bayram, yılbaşı, sınav günü): görev bitmediyse Bubu kutlar.
    final special = s.specialDay;
    if (special != null && !task.complete) return special.saying;
    if (v < 1) return 'Biraz soldum. Hadi birlikte birkaç kelime çalışalım!';
    if (atRisk) {
      return '${s.streak} günlük serimiz tehlikede! Bugün 1 kelime bile yeter.';
    }
    if (task.complete) {
      return s.house.complete
          ? 'Bugünkü görev tamam! Sandıkta ${s.house.stored} çini yeni katı bekliyor.'
          : 'Bugünkü görev tamam! ${s.house.roomName}: ${s.house.tilesInRoom}/${HouseRules.tilesPerRoom} çini. Harikasın.';
    }
    if (task.progress == 0) {
      return 'Bugünün görevi hazır: 3 kelime, 2 cümle. Hepsini bilirsek evimize ${task.ids.length} çini. Hadi!';
    }
    return 'Görevde ${task.doneCount}/${task.ids.length} kelime çini oldu. Devam!';
  }

  static String _greeting(int h) => h < 6
      ? 'İyi geceler'
      : h < 12
      ? 'Günaydın'
      : h < 18
      ? 'İyi günler'
      : 'İyi akşamlar';
}

class _Counter extends StatelessWidget {
  final IconData icon;
  final int value;
  final Color color;
  final String label;
  const _Counter({
    required this.icon,
    required this.value,
    required this.color,
    required this.label,
  });
  @override
  Widget build(BuildContext context) {
    final c = Cini.of(context);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: c.onFieldMuted.withValues(alpha: .35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 4),
              Text(
                '$value',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: c.onField, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Üç çalışma grubu: Yeni / Zorlandıklarım / Tekrar. Seçili olan vurgulanır.
class _GroupPicker extends StatelessWidget {
  final WordGroup selected;
  final Map<WordGroup, int> counts;
  final ValueChanged<WordGroup> onSelect;
  const _GroupPicker({
    super.key,
    required this.selected,
    required this.counts,
    required this.onSelect,
  });

  static Color _pigment(WordGroup g) => switch (g) {
    WordGroup.fresh => Pigment.cobalt,
    WordGroup.struggling => Pigment.bole,
    WordGroup.review => Pigment.turquoise,
  };

  static IconData _icon(WordGroup g) => switch (g) {
    WordGroup.fresh => Icons.auto_awesome_outlined,
    WordGroup.struggling => Icons.psychology_alt_outlined,
    WordGroup.review => Icons.replay_rounded,
  };

  static String _short(WordGroup g) => switch (g) {
    WordGroup.fresh => 'Yeni',
    WordGroup.struggling => 'Zorlandıklarım',
    WordGroup.review => 'Tekrar',
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Ne çalışalım?',
            style: t.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        // Yan yana üç kutu: tek bakışta seçim, az yer.
        Row(
          children: [
            for (final (i, g) in WordGroup.values.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _tile(context, g)),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            selected.subtitle,
            style: t.textTheme.bodySmall?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, WordGroup g) {
    final t = Theme.of(context);
    final on = g == selected;
    final n = counts[g] ?? 0;
    return Semantics(
      selected: on,
      button: true,
      label: '${g.title}, $n kelime',
      child: Material(
        color: on
            ? t.colorScheme.secondaryContainer
            : t.colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: on ? _pigment(g) : t.colorScheme.outlineVariant,
            width: on ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelect(g),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
              child: Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _pigment(g),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(_icon(g), color: Colors.white, size: 19),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _short(g),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.labelLarge?.copyWith(
                      fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$n kelime',
                    style: t.textTheme.labelSmall?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeRow extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  final VoidCallback onTap;
  const _ModeRow(this.icon, this.title, this.sub, this.onTap);
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(icon, color: t.colorScheme.primary),
      title: Text(title, style: t.textTheme.titleMedium),
      subtitle: Text(sub),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

class _Banner extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  final double? progress;
  final String? action;
  final VoidCallback? onAction;
  const _Banner({
    required this.icon,
    required this.title,
    required this.sub,
    this.progress,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      color: t.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: t.colorScheme.onPrimaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.textTheme.titleSmall?.copyWith(
                          color: t.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        sub,
                        style: t.textTheme.bodySmall?.copyWith(
                          color: t.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                if (action != null)
                  FilledButton(onPressed: onAction, child: Text(action!)),
              ],
            ),
            if (progress != null || (action == null)) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  semanticsLabel: title,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ana sayfanın en altı: yolda olan özellik ("Yakında").
class _ComingSoonCard extends StatelessWidget {
  const _ComingSoonCard();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_fix_high_rounded, color: c.turquoise),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Kelime yakalama',
                    style: t.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: c.turquoise.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Yakında',
                    style: t.textTheme.labelSmall?.copyWith(
                      color: c.turquoise,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Diziden, şarkıdan ya da kitaptan bir paragraf yapıştır; '
              'bilmediğin kelimeleri $ghostName bulsun ve listene eklesin.',
              style: t.textTheme.bodyMedium?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
