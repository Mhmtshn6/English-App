import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ghost.dart';
import 'theme.dart';

/// Bölüm bölüm tanıtım: ekran kararır, anlatılan bölüm bir kutu içinde
/// parlak kalır, Bubu yanında ne işe yaradığını söyler.
class TourStep {
  final GlobalKey target;
  final String title;
  final String text;
  final GhostMood mood;
  const TourStep(
    this.target,
    this.title,
    this.text, {
    this.mood = GhostMood.happy,
  });
}

/// Tanıtımda işaret edilen bölümlerin anahtarları.
class TourKeys {
  static final board = GlobalKey(debugLabel: 'tour-board');
  static final task = GlobalKey(debugLabel: 'tour-task');
  static final groups = GlobalKey(debugLabel: 'tour-groups');
  static final nav = GlobalKey(debugLabel: 'tour-nav');
  static final navNotes = GlobalKey(debugLabel: 'tour-nav-notes');
  static final navHouse = GlobalKey(debugLabel: 'tour-nav-house');
  static final navGames = GlobalKey(debugLabel: 'tour-nav-games');
  static final navSettings = GlobalKey(debugLabel: 'tour-nav-settings');
  static final grammar = GlobalKey(debugLabel: 'tour-grammar');
}

/// Tanıtımı gösterir; bitince ya da geçilince tamamlanır.
Future<void> runTour(BuildContext context, List<TourStep> steps) async {
  final overlay = Overlay.of(context, rootOverlay: true);
  final done = Completer<void>();
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _TourOverlay(
      steps: steps,
      onDone: () {
        entry.remove();
        if (!done.isCompleted) done.complete();
      },
    ),
  );
  overlay.insert(entry);
  return done.future;
}

class _TourOverlay extends StatefulWidget {
  final List<TourStep> steps;
  final VoidCallback onDone;
  const _TourOverlay({required this.steps, required this.onDone});
  @override
  State<_TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends State<_TourOverlay> {
  int _i = 0;
  Rect? _hole;
  bool _moving = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(0));
  }

  /// Bölümü görünür yere kaydırır ve kutunun yerini ölçer. Bulunamayan
  /// (ör. o an ekranda olmayan) bölüm atlanır.
  Future<void> _show(int i) async {
    if (!mounted) return;
    if (i >= widget.steps.length) {
      widget.onDone();
      return;
    }
    setState(() {
      _i = i;
      _moving = true;
    });
    final ctx = widget.steps[i].target.currentContext;
    if (ctx == null) return _show(i + 1);
    await Scrollable.ensureVisible(
      ctx,
      alignment: .3,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;
    final box = widget.steps[i].target.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return _show(i + 1);
    final topLeft = box.localToGlobal(Offset.zero);
    final screen = MediaQuery.sizeOf(context);
    // Ekrandan taşan uzun bölümler ekran içine kırpılır.
    final r = (topLeft & box.size).intersect(Offset.zero & screen);
    setState(() {
      _hole = r.inflate(6);
      _moving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final step = widget.steps[_i];
    final hole = _hole;
    final last = _i == widget.steps.length - 1;

    const bubbleMax = 440.0;
    const need = 210.0; // balonun sığması için gereken yükseklik
    final width = math.min(screen.width - 32, bubbleMax);
    // Balon boş alana konur: altta yer varsa alta, yoksa üste; kutu ekran
    // boyu kadar uzunsa (yandaki menü gibi) yanına, o da olmazsa en alta.
    double? left = (screen.width - width) / 2, top, bottom;
    if (hole != null) {
      final spaceBelow = screen.height - pad.bottom - hole.bottom;
      final spaceAbove = hole.top - pad.top;
      if (spaceBelow >= need) {
        top = hole.bottom + 12;
      } else if (spaceAbove >= need) {
        bottom = screen.height - hole.top + 12;
      } else if (screen.width - hole.right >= width + 32) {
        left = hole.right + 16;
        top = screen.height / 2 - need / 2;
      } else {
        bottom = pad.bottom + 12;
      }
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Karartma ve kutu (dokunuşlar alttaki ekrana geçmez).
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              // Çocuksuz CustomPaint boyutsuz kalır; tüm ekranı kaplasın.
              child: SizedBox.expand(
                child: CustomPaint(
                  painter: _HolePainter(
                    hole: _moving ? null : hole,
                    ring: Cini.of(context).onFieldTurquoise,
                  ),
                ),
              ),
            ),
          ),
          if (!_moving && hole != null)
            Positioned(
              left: left,
              width: width,
              top: top,
              bottom: bottom,
              child: _Bubble(
                step: step,
                index: _i,
                count: widget.steps.length,
                last: last,
                onNext: () => _show(_i + 1),
                onSkip: widget.onDone,
              ),
            ),
        ],
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  final Rect? hole;
  final Color ring;
  _HolePainter({required this.hole, required this.ring});

  @override
  void paint(Canvas canvas, Size size) {
    final dim = Paint()..color = Colors.black.withValues(alpha: .68);
    final h = hole;
    if (h == null) {
      canvas.drawRect(Offset.zero & size, dim);
      return;
    }
    final rr = RRect.fromRectAndRadius(h, const Radius.circular(18));
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(rr),
      ),
      dim,
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_HolePainter o) => o.hole != hole || o.ring != ring;
}

class _Bubble extends StatelessWidget {
  final TourStep step;
  final int index;
  final int count;
  final bool last;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  const _Bubble({
    required this.step,
    required this.index,
    required this.count,
    required this.last,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      decoration: BoxDecoration(
        color: t.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Ghost(size: 52, mood: step.mood),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: t.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(step.text, style: t.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '${index + 1} / $count',
                style: t.textTheme.labelMedium?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              if (!last)
                TextButton(onPressed: onSkip, child: const Text('Geç')),
              const SizedBox(width: 4),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
                onPressed: onNext,
                child: Text(last ? 'Anladım' : 'İleri'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Ana sayfa tanıtımı: Bubu bölümleri sırayla anlatır.
List<TourStep> homeTourSteps(String ghost) => [
  TourStep(
    TourKeys.board,
    'Günlük panon',
    'Her cevap bir karoyu sırlar. Hedefi doldurunca serin büyür. '
        'Bana dokunursan gardırobumu açarım.',
  ),
  TourStep(
    TourKeys.task,
    'Bugünün yolu',
    'Her gün üç adım: Türkiye yolculuğunda bugünün şehri, günün görevi ve '
        'kelime çalışması. Altındaki düğme sıradaki adımı açar; görevi '
        'bitirince şehri geçer, evime çini koyarız.',
    mood: GhostMood.party,
  ),
  TourStep(
    TourKeys.grammar,
    'Dilbilgisi',
    'Her konu bir evren: önce kısa bir ders, sonra sorular, dinleme ve '
        'yazma. Adaları sırayla geçersin; canın biterse biraz dinlenirim.',
  ),
  TourStep(
    TourKeys.groups,
    'Diğer çalışma yolları',
    'Hızlı tur, quiz, dinleme, yazma, zorlandıkların ve kelime paketleri burada. '
        'İstediğin an buradan seçersin.',
  ),
  TourStep(
    TourKeys.navNotes,
    'Not defterim',
    'Kelimeleri ve cümleleri not al: yazı yaz, resim ekle ya da kalemle çiz. '
        'Hepsi yalnızca telefonunda kalır.',
  ),
  TourStep(
    TourKeys.navHouse,
    "$ghost'nun evi",
    'Görevde bir kelimeyi bilince o kelime bir çini olur ve odayı döşer. '
        'Oda oda ilerle; istatistiklerin de burada.',
    mood: GhostMood.party,
  ),
  TourStep(
    TourKeys.navGames,
    'Oyunlar',
    'Eşleştirme, hafıza, balon, koşu gibi küçük oyunlar. Kelimeler '
        'seviyene göre gelir; bilemediklerin Zorlandıklarım listene düşer.',
    mood: GhostMood.party,
  ),
  TourStep(
    TourKeys.navSettings,
    'Ayarlar',
    'Kelime sayısı, tema, kilit ekranı, bildirimler ve Bize yaz burada. '
        'Bu tanıtımı da buradan tekrar izleyebilirsin.',
  ),
];
