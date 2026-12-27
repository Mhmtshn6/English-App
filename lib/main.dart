import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';
import 'services/speech.dart';
import 'services/usage.dart';
import 'ui/usage_observer.dart';
import 'ui/journey_screen.dart';
import 'ui/update_sheet.dart';
import 'ui/home_screen.dart';
import 'ui/intro_screen.dart';
import 'ui/onboarding_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/theme.dart';
import 'ui/tour.dart';
import 'ui/bubu_intro.dart';
import 'logic/companion.dart';
import 'ui/stats_screen.dart';
import 'ui/games_screen.dart';
import 'ui/notes_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  await Speech.init(await SharedPreferences.getInstance());
  await Usage.start(enabled: state.settings.shareStats, info: state.usageInfo);
  _countErrors();
  runApp(KelimeApp(state: state));
}

/// Çökme ve hata sayısı: yalnızca hatanın türü gider, mesajı gitmez.
void _countErrors() {
  final old = FlutterError.onError;
  FlutterError.onError = (d) {
    Usage.event('err:${d.exception.runtimeType}');
    old?.call(d);
  };
  final dispatcher = WidgetsBinding.instance.platformDispatcher;
  final oldAsync = dispatcher.onError;
  dispatcher.onError = (e, st) {
    Usage.event('err:${e.runtimeType}');
    return oldAsync?.call(e, st) ?? false;
  };
}

class KelimeApp extends StatefulWidget {
  final AppState state;
  const KelimeApp({super.key, required this.state});
  @override
  State<KelimeApp> createState() => _KelimeAppState();
}

/// MaterialApp yalnızca tema modu veya karşılama durumu değişince yeniden kurulur;
/// her cevapta tüm ağaç baştan çizilmez (ekranlar AppScope üzerinden kendileri dinler).
class _KelimeAppState extends State<KelimeApp> {
  late ThemeMode _mode = widget.state.settings.themeMode;
  late AppPalette _palette = widget.state.palette;
  late bool _onboarded = widget.state.settings.onboarded;
  late bool _intro = widget.state.settings.introSeen;

  final _usage = UsageObserver();

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_sync);
  }

  @override
  void dispose() {
    widget.state.removeListener(_sync);
    super.dispose();
  }

  void _sync() {
    final st = widget.state.settings;
    if (st.themeMode != _mode ||
        widget.state.palette != _palette ||
        st.onboarded != _onboarded ||
        st.introSeen != _intro) {
      setState(() {
        _mode = st.themeMode;
        _palette = widget.state.palette;
        _onboarded = st.onboarded;
        _intro = st.introSeen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_intro) {
      UsageObserver.root = 'intro';
    } else if (!_onboarded) {
      UsageObserver.root = 'onboarding';
    }
    return AppScope(
      state: widget.state,
      child: MaterialApp(
        title: 'Bi Bak',
        debugShowCheckedModeBanner: false,
        navigatorObservers: [_usage],
        themeMode: _mode,
        theme: themeFor(_palette, Brightness.light),
        darkTheme: themeFor(_palette, Brightness.dark),
        home: !_intro
            ? const IntroScreen()
            : _onboarded
            ? const RootShell()
            : const OnboardingScreen(),
      ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});
  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> with WidgetsBindingObserver {
  int _tab = 0;
  bool _touring = false;
  late final AppState _state = AppScope.read(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _state.addListener(_maybeTour);
      _maybeTour();
      // Günde ilk açılışta Türkiye yolculuğu: bugünün şehri (tanıtım sürerken değil)
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (mounted && _state.settings.tourSeen && !_touring) {
          maybeShowJourney(context);
        }
      });
      // Siteden kurulan Android sürümünde yeni APK var mı? (tanıtımı bölmez)
      Future<void>.delayed(const Duration(seconds: 3), () {
        if (mounted && _state.settings.tourSeen && !_touring) {
          maybeOfferUpdate(context);
        }
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state.removeListener(_maybeTour);
    super.dispose();
  }

  /// İlk açılışta (ya da ayarlardan "Tanıtımı tekrar izle" denince) Bubu
  /// ana sayfadaki bölümleri sırayla anlatır.
  void _maybeTour() {
    if (_touring || _state.settings.tourSeen || !mounted) return;
    _touring = true;
    setState(() => _tab = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      final go = await showBubuIntro(
        context,
        title: 'Merhaba, ben $ghostName!',
        text:
            'Kelimeleri birlikte öğreneceğiz. Sana yarım dakikada etrafı '
            'gezdireyim mi?',
        button: 'Gezdir beni',
        skip: 'Kendim bakarım',
      );
      if (go == true && mounted) {
        await runTour(context, homeTourSteps(ghostName));
        if (!mounted) return;
        await showBubuIntro(
          context,
          title: 'Hazırsın!',
          text:
              'Her gün birkaç dakika yeter. Ben buradayım, sen geldikçe '
              'büyürüm.',
          button: 'Başlayalım',
        );
      }
      // Tanıtım sayfayı aşağı kaydırır; bitince en üste dön.
      final top = TourKeys.board.currentContext;
      if (top != null && top.mounted) await Scrollable.ensureVisible(top);
      await _state.updateSettings((x) => x.tourSeen = true);
      _touring = false;
      if (mounted) maybeShowJourney(context);
    });
  }

  /// Sekme değiştirir; bölüme ilk girişse Bubu tanıtır.
  void _select(int i) {
    setState(() => _tab = i);
    const ids = {1: 'notes', 2: 'house', 3: 'games', 4: 'settings'};
    final id = ids[i];
    if (id != null && !_touring) maybeIntro(context, id);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) async {
    if (s == AppLifecycleState.resumed) {
      final n = await AppScope.read(context).syncFromLockScreen();
      if (n > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kilit ekranından $n cevap işlendi')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(openGames: () => _select(3)),
      const NotesScreen(),
      const StatsScreen(),
      const GamesScreen(),
      const SettingsScreen(),
    ];
    UsageObserver.root = const [
      'tab.home',
      'tab.notes',
      'tab.house',
      'tab.games',
      'tab.settings',
    ][_tab];
    const dests = [
      (Icons.home_outlined, Icons.home_rounded, 'Ana sayfa'),
      (Icons.edit_note_outlined, Icons.edit_note_rounded, 'Notlarım'),
      (Icons.home_work_outlined, Icons.home_work_rounded, 'Bubu evi'),
      (Icons.sports_esports_outlined, Icons.sports_esports_rounded, 'Oyunlar'),
      (Icons.tune_outlined, Icons.tune_rounded, 'Ayarlar'),
    ];
    final body = IndexedStack(index: _tab, children: pages);
    final wide = MediaQuery.sizeOf(context).width >= 600;
    // Sistem Geri tuşu önce Ana sayfa sekmesine döner, sonra uygulamadan çıkar.
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: wide ? _railLayout(dests, body) : _barLayout(dests, body),
    );
  }

  Widget _railLayout(List<(IconData, IconData, String)> dests, Widget body) {
    {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              key: TourKeys.nav,
              selectedIndex: _tab,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in dests)
                  NavigationRailDestination(
                    icon: Icon(d.$1),
                    selectedIcon: Icon(d.$2),
                    label: Text(d.$3),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
  }

  Widget _barLayout(List<(IconData, IconData, String)> dests, Widget body) {
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        key: TourKeys.nav,
        selectedIndex: _tab,
        onDestinationSelected: _select,
        destinations: [
          for (var i = 0; i < dests.length; i++)
            NavigationDestination(
              icon: Icon(dests[i].$1),
              selectedIcon: Icon(dests[i].$2),
              label: dests[i].$3,
            ),
        ],
      ),
    );
  }
}
