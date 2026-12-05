import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import 'common.dart';
import 'ghost.dart';

/// Bubu'nun anlattığı tanıtım turu (bir kez gösterilir).
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pc = PageController();
  int _page = 0;
  bool _promised = false;

  static const _steps = 5;

  /// "Beni unutma" sayfası (söz verilen yer).
  static const _promisePage = 3;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  bool _busy = false;

  Future<void> _next() async {
    if (_busy) return;
    if (_page == _promisePage && !_promised) {
      _busy = true;
      setState(() => _promised = true);
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      _busy = false;
      if (!mounted) return;
    }
    if (_page < _steps - 1) {
      _pc.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await AppScope.read(context).updateSettings((x) => x.introSeen = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return Scaffold(
      backgroundColor: c.field,
      body: SafeArea(
        child: Readable(
          max: 520,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _page == _steps - 1 ? null : _finish,
                  child: Text(
                    _page == _steps - 1 ? '' : 'Geç',
                    style: TextStyle(color: c.onFieldMuted),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pc,
                  onPageChanged: (p) => setState(() => _page = p),
                  children: [
                    _Step(
                      ghost: const Ghost(size: 150, mood: GhostMood.happy),
                      title: 'Merhaba, ben $ghostName!',
                      text:
                          'İngilizce yolunda seninle beraber olacağım. Ezber yok, sıkıcı ders yok: '
                          'her gün birkaç kelime, birlikte.',
                    ),
                    _Step(
                      ghost: const Ghost(size: 110),
                      visual: const _LockPreview(),
                      title: 'Her bakışında bir kelime',
                      text:
                          'Telefonunun kilit ekranında seni beklerim. Her baktığında yeni bir kelime ve anlamı. '
                          'Günde 80 kez telefona bakıyorsun, düşünsene!',
                    ),
                    _Step(
                      ghost: const Ghost(
                        size: 110,
                        mood: GhostMood.party,
                        accessories: {Accessory.fez},
                      ),
                      visual: const _RoomPreview(),
                      title: 'Birlikte bir ev kuracağız',
                      text:
                          'Her gün zor bir görevimiz olacak: 3 kelime, 2 cümle. Her birini '
                          '${HouseRules.correctNeeded} kez bilince evime bir çini koyarız. '
                          'Oda oda döşeyeceğiz, ev de bizimle birlikte büyüyecek.',
                    ),
                    _Step(
                      ghost: Ghost(
                        size: 150,
                        mood: _promised ? GhostMood.party : GhostMood.sleepy,
                        vitality: _promised ? 1 : 0.3,
                      ),
                      title: _promised
                          ? 'Söz verdin, yaşasın!'
                          : 'Ama beni unutma...',
                      text: _promised
                          ? 'Biz bir takımız artık.'
                          : 'Girmediğin her gün biraz solarım. Bir kelime çalışınca rengim geri gelir. '
                                'Merak etme, evimiz asla bozulmaz.',
                    ),
                    const _Step(
                      ghost: Ghost(
                        size: 130,
                        mood: GhostMood.happy,
                        accessories: {Accessory.scarf},
                      ),
                      title: 'Bana da yardım et',
                      text:
                          'Bi Bak daha yeni doğdu, ben de öyle. Bir şey bozuk, eksik ya da kafa karıştırıcı '
                          'gelirse Ayarlar > Bize yaz kısmından yaz. Kim olduğunu sormuyoruz, '
                          'her mesajı okuyup uygulamayı birlikte büyütüyoruz.',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _steps; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? c.onField
                              : c.onFieldMuted.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    backgroundColor: c.onField,
                    foregroundColor: c.field,
                    textStyle: t.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: _next,
                  child: Text(switch (_page) {
                    0 => 'Merhaba $ghostName!',
                    _promisePage => 'Söz, seni unutmam!',
                    const (_steps - 1) => 'Başlayalım',
                    _ => 'Devam',
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final Widget ghost;
  final Widget? visual;
  final String title;
  final String text;
  const _Step({
    required this.ghost,
    required this.title,
    required this.text,
    this.visual,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
      child: Column(
        children: [
          if (visual == null)
            Padding(padding: const EdgeInsets.only(top: 24), child: ghost)
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ghost,
                const SizedBox(width: 8),
                Flexible(child: visual!),
              ],
            ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: t.textTheme.headlineSmall?.copyWith(
              color: c.onField,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: t.textTheme.bodyLarge?.copyWith(
              color: c.onFieldMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kilit ekranı önizlemesi: saat + kelime kutusu.
class _LockPreview extends StatelessWidget {
  const _LockPreview();
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      width: 170,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            '09:41',
            style: t.textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'opportunity',
                  style: headword(context, size: 18, color: Colors.white),
                ),
                Text(
                  'fırsat',
                  style: t.textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Oda önizlemesi: birkaç çini yerleşmiş bir duvar.
class _RoomPreview extends StatelessWidget {
  const _RoomPreview();
  @override
  Widget build(BuildContext context) {
    const glazes = [
      Pigment.cobalt,
      Pigment.turquoise,
      Pigment.bole,
      Pigment.green,
      Pigment.ochre,
      Pigment.turquoise,
      Pigment.cobalt,
    ];
    return Container(
      width: 170,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (var i = 0; i < 15; i++)
            i < glazes.length
                ? Tile(size: 26, glaze: glazes[i])
                : Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
        ],
      ),
    );
  }
}
