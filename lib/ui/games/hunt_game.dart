import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../models/word.dart';
import '../../services/speech.dart';
import '../common.dart';
import 'game_common.dart';

class _Placed {
  final Word w;
  final int r0, c0, dr, dc;
  _Placed(this.w, this.r0, this.c0, this.dr, this.dc);
}

/// Kelime avı: harf tablosunda saklı 5 kelimeyi parmağını sürükleyerek bul.
class HuntGame extends StatefulWidget {
  const HuntGame({super.key});
  @override
  State<HuntGame> createState() => _HuntGameState();
}

class _HuntGameState extends State<HuntGame> {
  static const n = 8;
  static const _dirs = [
    [0, 1], [1, 0], [1, 1], [0, -1], [-1, 0], [-1, -1], [1, -1], [-1, 1],
  ];
  static const _marks = [
    Color(0xFF3B6CF0),
    Color(0xFF0E9AA7),
    Color(0xFFE5508F),
    Color(0xFF9A4FD8),
    Color(0xFFE59A1A),
  ];
  final _rng = math.Random();
  late List<List<String>> _grid;
  List<_Placed> _placed = [];
  final Set<int> _found = {};
  int? _sr, _sc, _er, _ec; // sürükleme başı/sonu
  final _sw = Stopwatch();
  Timer? _clock;
  double _cell = 40;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      _start();
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _start() {
    final s = AppScope.read(context);
    final words = GameWords.pick(s, 5, minLen: 4, maxLen: 7);
    _grid = List.generate(n, (_) => List.filled(n, ''));
    _placed = [];
    for (final w in words) {
      for (var tries = 0; tries < 300; tries++) {
        final d = _dirs[_rng.nextInt(_dirs.length)];
        final r = _rng.nextInt(n), c = _rng.nextInt(n);
        final len = w.en.length;
        final er = r + d[0] * (len - 1), ec = c + d[1] * (len - 1);
        if (er < 0 || ec < 0 || er >= n || ec >= n) continue;
        var ok = true;
        for (var k = 0; k < len; k++) {
          final cell = _grid[r + d[0] * k][c + d[1] * k];
          if (cell.isNotEmpty && cell != w.en[k]) {
            ok = false;
            break;
          }
        }
        if (!ok) continue;
        for (var k = 0; k < len; k++) {
          _grid[r + d[0] * k][c + d[1] * k] = w.en[k];
        }
        _placed.add(_Placed(w, r, c, d[0], d[1]));
        break;
      }
    }
    const abc = 'abcdefghijklmnopqrstuvwxyz';
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (_grid[r][c].isEmpty) _grid[r][c] = abc[_rng.nextInt(26)];
      }
    }
    _found.clear();
    _sr = _sc = _er = _ec = null;
    _sw
      ..reset()
      ..stop();
    _clock?.cancel();
    setState(() {});
  }

  ({int r, int c}) _cellAt(Offset p) => (
    r: (p.dy / _cell).floor().clamp(0, n - 1),
    c: (p.dx / _cell).floor().clamp(0, n - 1),
  );

  /// Başlangıçtan parmağa en yakın 8 yönlü doğru parçasının sonu.
  ({int r, int c}) _snap(int r0, int c0, Offset p) {
    final dx = p.dx / _cell - (c0 + .5), dy = p.dy / _cell - (r0 + .5);
    if (dx.abs() < .35 && dy.abs() < .35) return (r: r0, c: c0);
    final ang = math.atan2(dy, dx);
    final step = ((ang / (math.pi / 4)).round()) % 8;
    final dirs = [
      [0, 1], [1, 1], [1, 0], [1, -1], [0, -1], [-1, -1], [-1, 0], [-1, 1],
    ];
    final d = dirs[step];
    final dist = math.max(dx.abs(), dy.abs()).round();
    var len = dist;
    while (len > 0 &&
        (r0 + d[0] * len < 0 ||
            r0 + d[0] * len >= n ||
            c0 + d[1] * len < 0 ||
            c0 + d[1] * len >= n)) {
      len--;
    }
    return (r: r0 + d[0] * len, c: c0 + d[1] * len);
  }

  void _down(Offset p) {
    final c = _cellAt(p);
    if (!_sw.isRunning) {
      _sw.start();
      _clock = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
    setState(() {
      _sr = _er = c.r;
      _sc = _ec = c.c;
    });
  }

  void _update(Offset p) {
    if (_sr == null) return;
    final e = _snap(_sr!, _sc!, p);
    if (e.r != _er || e.c != _ec) {
      HapticFeedback.selectionClick();
      setState(() {
        _er = e.r;
        _ec = e.c;
      });
    }
  }

  Future<void> _up() async {
    if (_sr == null) return;
    final r0 = _sr!, c0 = _sc!, r1 = _er!, c1 = _ec!;
    _sr = _sc = _er = _ec = null;
    final len = math.max((r1 - r0).abs(), (c1 - c0).abs()) + 1;
    final dr = (r1 - r0).sign, dc = (c1 - c0).sign;
    var s = '';
    for (var k = 0; k < len; k++) {
      s += _grid[r0 + dr * k][c0 + dc * k];
    }
    final rev = s.split('').reversed.join();
    final appState = AppScope.read(context);
    var hit = -1;
    for (var i = 0; i < _placed.length; i++) {
      if (_found.contains(i)) continue;
      if (_placed[i].w.en == s || _placed[i].w.en == rev) hit = i;
    }
    if (hit >= 0) {
      _found.add(hit);
      appState.gameCorrect();
      HapticFeedback.mediumImpact();
      Speech.say(_placed[hit].w.en, online: appState.settings.online);
      setState(() {});
      if (_found.length == _placed.length) await _finish();
    } else {
      setState(() {});
    }
  }

  Future<void> _finish() async {
    _clock?.cancel();
    _sw.stop();
    final s = AppScope.read(context);
    final secs = _sw.elapsed.inSeconds;
    final rec = await s.gameFinished('hunt', secs, higherBetter: false);
    if (!mounted) return;
    await showGameEnd(
      context,
      title: 'Hepsini buldun! $secs sn',
      line: rec ? null : 'Rekorun: ${s.gameBest('hunt')} sn',
      record: rec,
      onAgain: _start,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return GameShell(
      title: 'Kelime avı',
      trailing: '${_found.length}/${_placed.length} · ${_sw.elapsed.inSeconds} sn',
      progress: _placed.isEmpty ? 0 : _found.length / _placed.length,
      child: ListView(
        children: [
          Text(
            'Parmağını sürükleyerek saklı kelimeleri bul (düz, ters ve çapraz).',
            textAlign: TextAlign.center,
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (_, box) {
              _cell = box.maxWidth / n;
              return GestureDetector(
                onPanDown: (d) => _down(d.localPosition),
                onPanUpdate: (d) => _update(d.localPosition),
                onPanEnd: (_) => _up(),
                onPanCancel: _up,
                child: Container(
                  width: box.maxWidth,
                  height: box.maxWidth,
                  decoration: BoxDecoration(
                    color: t.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: CustomPaint(
                    painter: _HuntPainter(
                      _grid,
                      [
                        for (final i in _found)
                          (_placed[i], _marks[i % _marks.length]),
                      ],
                      _sr == null
                          ? null
                          : (_sr!, _sc!, _er!, _ec!),
                      t.colorScheme.onSurface,
                      t.colorScheme.primary,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _placed.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _found.contains(i)
                        ? c.green.withValues(alpha: .25)
                        : t.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _found.contains(i)
                          ? c.green
                          : t.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Text(
                    _found.contains(i)
                        ? '${_placed[i].w.en} ✓'
                        : _placed[i].w.tr,
                    style: t.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      decoration: _found.contains(i)
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Listedeki Türkçe anlamların İngilizcesini tabloda bul.',
            textAlign: TextAlign.center,
            style: t.textTheme.bodySmall?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HuntPainter extends CustomPainter {
  final List<List<String>> grid;
  final List<(_Placed, Color)> found;
  final (int, int, int, int)? drag;
  final Color ink;
  final Color accent;
  _HuntPainter(this.grid, this.found, this.drag, this.ink, this.accent);

  void _capsule(Canvas canvas, double cell, int r0, int c0, int r1, int c1, Color col) {
    final a = Offset((c0 + .5) * cell, (r0 + .5) * cell);
    final b = Offset((c1 + .5) * cell, (r1 + .5) * cell);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = col.withValues(alpha: .32)
        ..strokeWidth = cell * .82
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = grid.length;
    final cell = size.width / n;
    for (final (p, col) in found) {
      final len = p.w.en.length - 1;
      _capsule(canvas, cell, p.r0, p.c0, p.r0 + p.dr * len, p.c0 + p.dc * len, col);
    }
    final d = drag;
    if (d != null) _capsule(canvas, cell, d.$1, d.$2, d.$3, d.$4, accent);
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        paintCentered(
          canvas,
          grid[r][c].toUpperCase(),
          Offset((c + .5) * cell, (r + .5) * cell),
          TextStyle(color: ink, fontSize: cell * .5, fontWeight: FontWeight.w800),
          maxWidth: cell,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_HuntPainter old) => true;
}
