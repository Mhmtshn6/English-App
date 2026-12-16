import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/notes_store.dart';
import 'ink_images.dart';
import 'notes_ink.dart';

enum _Tool { pen, pencil, brush, marker, eraser, select, text, hand }

int _kindOf(_Tool t) => switch (t) {
  _Tool.marker => 1,
  _Tool.pencil => 2,
  _Tool.brush => 3,
  _ => 0,
};

/// Çizimin bir anı (geri al / yinele için). Öğeler değiştirilmez, yalnızca
/// yenisiyle değiştirilir; bu yüzden anlar öğeleri paylaşabilir.
class _Snap {
  final List<NoteStroke> strokes;
  final List<InkText> texts;
  final List<InkImage> images;
  final int pages;
  _Snap(this.strokes, this.texts, this.images, this.pages);
}

/// Kopyalanan öğeler (not defteri açık olduğu sürece başka sayfalara da
/// yapıştırılabilir).
class _Clip {
  final List<NoteStroke> strokes;
  final List<InkText> texts;
  final List<InkImage> images;
  _Clip(this.strokes, this.texts, this.images);
}

/// Tam ekran çizim: sayfa ekranı baştan sona kaplar, araçlar sağ kenardaki
/// küçük bir çıkıntıdan açılır. Aşağı doğru en fazla 20 sayfa uzar. Her
/// çizgi, yazı ve değişiklik anında [onChanged] ile kaydedilir; geri tuşuyla
/// çıkmak da kaydeder.
///
/// Araçlar: tükenmez, kurşun, fırça, fosforlu, silgi (çizgi sil ya da normal
/// silgi, boyutlu), seç (serbest daire çiz: içindekini taşı, kopyala, kes,
/// sil, yapıştır), yazı (dokun: ekle, sürükle: taşı), el (kaydır).
class DrawScreen extends StatefulWidget {
  final NoteBlock block;
  final VoidCallback onChanged;
  const DrawScreen({super.key, required this.block, required this.onChanged});
  @override
  State<DrawScreen> createState() => _DrawScreenState();
}

class _DrawScreenState extends State<DrawScreen> {
  static const maxPages = 20;
  static _Clip? _clip;

  NoteBlock get _b => widget.block;
  final _scroll = ScrollController();

  final List<_Snap> _history = [];
  final List<_Snap> _redo = [];

  List<double>? _cur;
  _Tool _tool = _Tool.pen;
  int _color = 0xFF111111;
  double _width = 4;
  double _scale = 1;
  double _viewH = 600;
  bool _stylusSeen = false;
  bool _railOpen = false;
  bool _settingsOpen = false;

  // Silgi
  bool _pixelEraser = false;
  double _eraserR = 14;
  Offset? _cursor;
  bool _erasing = false;

  // Seçim
  final Set<NoteStroke> _selS = {};
  final Set<InkText> _selT = {};
  final Set<InkImage> _selI = {};
  bool _resizing = false;
  List<Offset>? _lasso;
  bool _dragging = false;
  Offset _dragStart = Offset.zero;
  Offset _selDelta = Offset.zero;
  Offset? _downAt;
  bool _moved = false;
  InkText? _tapText;

  static const _colors = [
    0xFF111111,
    0xFF6B7280,
    0xFF1D4ED8,
    0xFF0EA5E9,
    0xFF16A34A,
    0xFFF59E0B,
    0xFFEA580C,
    0xFFDC2626,
    0xFFC026D3,
    0xFFFFFFFF,
  ];

  @override
  void initState() {
    super.initState();
    InkImageCache.instance.addListener(_imagesLoaded);
  }

  void _imagesLoaded() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    InkImageCache.instance.removeListener(_imagesLoaded);
    _scroll.dispose();
    super.dispose();
  }

  bool get _hasSel =>
      _selS.isNotEmpty || _selT.isNotEmpty || _selI.isNotEmpty;

  void _changed() {
    widget.onChanged();
    if (mounted) setState(() {});
  }

  // ---- Geri al / yinele ----
  _Snap _now() =>
      _Snap(List.of(_b.strokes), List.of(_b.texts), List.of(_b.images), _b.pages);

  void _push() {
    _history.add(_now());
    if (_history.length > 80) _history.removeAt(0);
    _redo.clear();
  }

  void _restore(_Snap s) {
    _b.strokes = List.of(s.strokes);
    _b.texts = List.of(s.texts);
    _b.images = List.of(s.images);
    _b.pages = s.pages;
    _selS.clear();
    _selT.clear();
    _selI.clear();
  }

  void _doUndo() {
    if (_history.isEmpty) return;
    _redo.add(_now());
    _restore(_history.removeLast());
    _changed();
  }

  void _doRedo() {
    if (_redo.isEmpty) return;
    _history.add(_now());
    _restore(_redo.removeLast());
    _changed();
  }

  // ---- Yardımcılar ----
  bool _isStylus(PointerEvent e) =>
      e.kind == PointerDeviceKind.stylus ||
      e.kind == PointerDeviceKind.invertedStylus;

  /// Parmakla kaydırma: el aracı seçiliyse ya da kalem kullanıldıysa.
  bool _scrollsFinger(PointerEvent e) =>
      _tool == _Tool.hand || (_stylusSeen && e.kind == PointerDeviceKind.touch);

  void _scrollBy(double dy) {
    if (!_scroll.hasClients) return;
    final max = _scroll.position.maxScrollExtent;
    _scroll.jumpTo((_scroll.offset + dy).clamp(0.0, max));
  }

  List<double> _point(PointerEvent e) {
    final p = e.localPosition / _scale;
    final pr = _isStylus(e) ? e.pressure.clamp(0.05, 1.0) : 1.0;
    return [p.dx, p.dy, pr.toDouble()];
  }

  Rect _textRect(InkText t) {
    final tp = inkTextPainter(t, 1);
    return Rect.fromLTWH(t.x, t.y, tp.width, tp.height).inflate(6);
  }

  Rect _strokeRect(NoteStroke s) {
    var l = double.infinity, t = double.infinity;
    var r = -double.infinity, b = -double.infinity;
    for (var i = 0; i + 2 < s.pts.length; i += 3) {
      l = math.min(l, s.pts[i]);
      r = math.max(r, s.pts[i]);
      t = math.min(t, s.pts[i + 1]);
      b = math.max(b, s.pts[i + 1]);
    }
    return Rect.fromLTRB(l, t, r, b).inflate(s.width / 2 + 2);
  }

  Rect? get _selBounds {
    Rect? r;
    for (final s in _selS) {
      final x = _strokeRect(s);
      r = r == null ? x : r.expandToInclude(x);
    }
    for (final t in _selT) {
      final x = _textRect(t);
      r = r == null ? x : r.expandToInclude(x);
    }
    for (final i in _selI) {
      final x = Rect.fromLTWH(i.x, i.y, i.w, i.h);
      r = r == null ? x : r.expandToInclude(x);
    }
    return r;
  }

  InkText? _textAtPoint(Offset p) {
    InkText? hit;
    for (final t in _b.texts) {
      if (_textRect(t).contains(p)) hit = t;
    }
    return hit;
  }

  static bool _inPoly(Offset p, List<Offset> poly) {
    var inside = false;
    for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      final a = poly[i], b = poly[j];
      if ((a.dy > p.dy) != (b.dy > p.dy) &&
          p.dx < (b.dx - a.dx) * (p.dy - a.dy) / (b.dy - a.dy) + a.dx) {
        inside = !inside;
      }
    }
    return inside;
  }

  static double _distToSeg(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
    if (len2 == 0) return (p - a).distance;
    final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / len2).clamp(0.0, 1.0);
    return (p - (a + ab * t)).distance;
  }

  // ---- Dokunma olayları ----
  void _down(PointerDownEvent e) {
    if (_isStylus(e)) _stylusSeen = true;
    _moved = false;
    _downAt = e.localPosition;
    if (_scrollsFinger(e)) return;
    final pt = _point(e);
    final p = Offset(pt[0], pt[1]);
    if (_railOpen || _settingsOpen) {
      setState(() {
        _railOpen = false;
        _settingsOpen = false;
      });
    }
    switch (_tool) {
      case _Tool.text:
        final hit = _textAtPoint(p);
        _tapText = hit;
        if (hit != null) {
          setState(() {
            _selS.clear();
            _selI.clear();
            _selT
              ..clear()
              ..add(hit);
            _dragging = true;
            _dragStart = p;
            _selDelta = Offset.zero;
          });
        }
      case _Tool.select:
        final box = _selBounds;
        if (_selI.length == 1 &&
            _selS.isEmpty &&
            _selT.isEmpty &&
            box != null &&
            (p - box.bottomRight).distance < 20) {
          // Tek resim seçiliyken köşedeki tutamaçtan boyutu değişir.
          _push();
          _resizing = true;
          _dragStart = p;
        } else if (_hasSel && box != null && box.inflate(10).contains(p)) {
          setState(() {
            _dragging = true;
            _dragStart = p;
            _selDelta = Offset.zero;
          });
        } else {
          setState(() {
            _selS.clear();
            _selT.clear();
            _selI.clear();
            _lasso = [p];
          });
        }
      case _Tool.eraser:
        _push();
        _erasing = true;
        _eraseAt(p);
      case _Tool.hand:
        break;
      default:
        setState(() => _cur = [...pt]);
    }
  }

  void _move(PointerMoveEvent e) {
    if ((e.localPosition - (_downAt ?? e.localPosition)).distance > 6) {
      _moved = true;
    }
    if (_scrollsFinger(e)) {
      _scrollBy(-e.delta.dy);
      return;
    }
    final pt = _point(e);
    final p = Offset(pt[0], pt[1]);
    if (_resizing && _selI.length == 1) {
      final old = _selI.first;
      final nw = math.max(40.0, math.min(400.0, p.dx - old.x));
      final neu = old.withWidth(nw);
      _b.images = [
        for (final i in _b.images)
          if (i == old) neu else i,
      ];
      setState(() {
        _selI
          ..clear()
          ..add(neu);
      });
      return;
    }
    if (_dragging) {
      setState(() => _selDelta = p - _dragStart);
      return;
    }
    switch (_tool) {
      case _Tool.select:
        if (_lasso != null) setState(() => _lasso!.add(p));
      case _Tool.eraser:
        if (_erasing) _eraseAt(p);
      case _Tool.text || _Tool.hand:
        break;
      default:
        if (_cur != null) setState(() => _cur!.addAll(pt));
    }
  }

  void _up(PointerEvent e) {
    if (_scrollsFinger(e)) return;
    if (_resizing) {
      _resizing = false;
      final b = _selBounds;
      if (b != null) _growToY(b.bottom);
      _changed();
      return;
    }
    if (_dragging) {
      _dragging = false;
      if (_moved && _selDelta != Offset.zero) {
        _commitMove();
      } else {
        final tapped = _tapText;
        _selDelta = Offset.zero;
        if (_tool == _Tool.text && tapped != null && e is PointerUpEvent) {
          _selT.clear();
          _textDialog(tapped.x, tapped.y, existing: tapped);
        } else {
          setState(() {});
        }
      }
      _tapText = null;
      return;
    }
    switch (_tool) {
      case _Tool.text:
        if (!_moved && e is PointerUpEvent) {
          final p = e.localPosition / _scale;
          _textDialog(p.dx, p.dy);
        }
      case _Tool.select:
        _finishLasso(e.localPosition / _scale);
      case _Tool.eraser:
        _erasing = false;
        setState(() => _cursor = null);
      case _Tool.hand:
        break;
      default:
        final c = _cur;
        if (c == null) return;
        _push();
        _b.strokes.add(NoteStroke(_color, _width, c, kind: _kindOf(_tool)));
        _cur = null;
        _growFor(c);
        _changed();
    }
  }

  // ---- Sayfa uzaması ----
  void _growFor(List<double> pts) {
    var maxY = 0.0;
    for (var i = 1; i < pts.length; i += 3) {
      if (pts[i] > maxY) maxY = pts[i];
    }
    _growToY(maxY);
  }

  void _growToY(double y) {
    while (_b.pages < maxPages && y > _b.pageH * _b.pages - _b.pageH * 0.12) {
      _b.pages++;
    }
  }

  void _addPage() {
    if (_b.pages >= maxPages) return;
    _push();
    setState(() => _b.pages++);
    widget.onChanged();
  }

  // ---- Silgi ----
  void _eraseAt(Offset c) {
    _cursor = c;
    var changed = false;
    final r = _eraserR;
    final out = <NoteStroke>[];
    for (final s in _b.strokes) {
      final n = s.count;
      bool near(int i) => (Offset(s.pts[i * 3], s.pts[i * 3 + 1]) - c).distance <
          r + s.width / 2;
      var hit = false;
      for (var i = 0; i < n && !hit; i++) {
        if (near(i)) hit = true;
        if (!hit && i > 0) {
          final d = _distToSeg(
            c,
            Offset(s.pts[(i - 1) * 3], s.pts[(i - 1) * 3 + 1]),
            Offset(s.pts[i * 3], s.pts[i * 3 + 1]),
          );
          if (d < r + s.width / 2) hit = true;
        }
      }
      if (!hit) {
        out.add(s);
        continue;
      }
      changed = true;
      if (!_pixelEraser) continue; // çizgi silgisi: tamamını sil
      // Normal silgi: dokunulan kısmı kes, kalanları ayrı çizgiler yap.
      var run = <double>[];
      void flush() {
        if (run.length >= 6) {
          out.add(NoteStroke(s.color, s.width, run, kind: s.kind));
        } else if (run.length == 3) {
          out.add(NoteStroke(s.color, s.width, run, kind: s.kind));
        }
        run = <double>[];
      }

      for (var i = 0; i < n; i++) {
        if (near(i)) {
          flush();
          continue;
        }
        if (run.isNotEmpty && i > 0) {
          final d = _distToSeg(
            c,
            Offset(s.pts[(i - 1) * 3], s.pts[(i - 1) * 3 + 1]),
            Offset(s.pts[i * 3], s.pts[i * 3 + 1]),
          );
          if (d < r + s.width / 2) flush();
        }
        run.addAll([s.pts[i * 3], s.pts[i * 3 + 1], s.pts[i * 3 + 2]]);
      }
      flush();
    }
    if (changed) _b.strokes = out;
    final before = _b.texts.length;
    _b.texts.removeWhere((t) => _textRect(t).contains(c));
    if (_b.texts.length != before) changed = true;
    if (changed) {
      _changed();
    } else {
      setState(() {});
    }
  }

  // ---- Seçim ----
  void _finishLasso(Offset end) {
    final poly = _lasso;
    _lasso = null;
    if (poly == null) {
      setState(() {});
      return;
    }
    final w = poly.map((p) => p.dx);
    final h = poly.map((p) => p.dy);
    final small =
        (w.reduce(math.max) - w.reduce(math.min)) < 10 &&
        (h.reduce(math.max) - h.reduce(math.min)) < 10;
    _selS.clear();
    _selT.clear();
    _selI.clear();
    if (small) {
      // Dokunuş: tek öğe seç (yazı, yakındaki çizgi ya da resim).
      final t = _textAtPoint(end);
      if (t != null) {
        _selT.add(t);
      } else {
        NoteStroke? best;
        var bd = 14.0;
        for (final s in _b.strokes) {
          for (var i = 1; i < s.count; i++) {
            final d = _distToSeg(
              end,
              Offset(s.pts[(i - 1) * 3], s.pts[(i - 1) * 3 + 1]),
              Offset(s.pts[i * 3], s.pts[i * 3 + 1]),
            );
            if (d < bd) {
              bd = d;
              best = s;
            }
          }
        }
        if (best != null) {
          _selS.add(best);
        } else {
          for (final im in _b.images) {
            if (Rect.fromLTWH(im.x, im.y, im.w, im.h).contains(end)) {
              _selI
                ..clear()
                ..add(im);
            }
          }
        }
      }
    } else {
      for (final s in _b.strokes) {
        var inside = 0;
        for (var i = 0; i < s.count; i++) {
          if (_inPoly(Offset(s.pts[i * 3], s.pts[i * 3 + 1]), poly)) inside++;
        }
        if (s.count > 0 && inside * 2 >= s.count) _selS.add(s);
      }
      for (final t in _b.texts) {
        if (_inPoly(_textRect(t).center, poly)) _selT.add(t);
      }
      for (final im in _b.images) {
        if (_inPoly(Rect.fromLTWH(im.x, im.y, im.w, im.h).center, poly)) {
          _selI.add(im);
        }
      }
    }
    setState(() {});
  }

  /// Sürüklemeyi bitir: seçili öğeler yeni konumlarına taşınır.
  void _commitMove() {
    _push();
    final d = _selDelta;
    final newS = <NoteStroke>{};
    final newT = <InkText>{};
    final newI = <InkImage>{};
    _b.images = [
      for (final im in _b.images)
        if (_selI.contains(im))
          (() {
            final n = im.shifted(d.dx, d.dy);
            newI.add(n);
            return n;
          })()
        else
          im,
    ];
    _b.strokes = [
      for (final s in _b.strokes)
        if (_selS.contains(s))
          (() {
            final n = s.shifted(d.dx, d.dy);
            newS.add(n);
            return n;
          })()
        else
          s,
    ];
    _b.texts = [
      for (final t in _b.texts)
        if (_selT.contains(t))
          (() {
            final n = t.shifted(d.dx, d.dy);
            newT.add(n);
            return n;
          })()
        else
          t,
    ];
    _selS
      ..clear()
      ..addAll(newS);
    _selT
      ..clear()
      ..addAll(newT);
    _selI
      ..clear()
      ..addAll(newI);
    _selDelta = Offset.zero;
    final b = _selBounds;
    if (b != null) _growToY(b.bottom);
    _changed();
  }

  void _copySel() {
    if (!_hasSel) return;
    _clip = _Clip(List.of(_selS), List.of(_selT), List.of(_selI));
    setState(() {});
  }

  void _deleteSel() {
    if (!_hasSel) return;
    _push();
    _b.strokes = [
      for (final s in _b.strokes)
        if (!_selS.contains(s)) s,
    ];
    _b.texts = [
      for (final t in _b.texts)
        if (!_selT.contains(t)) t,
    ];
    _b.images = [
      for (final i in _b.images)
        if (!_selI.contains(i)) i,
    ];
    _selS.clear();
    _selT.clear();
    _selI.clear();
    _changed();
  }

  void _cutSel() {
    _copySel();
    _deleteSel();
  }

  /// Kopyalananları görünen sayfanın sol üstüne yapıştırır ve seçili bırakır
  /// (hemen sürükleyip taşıyabilirsin).
  void _paste() {
    final c = _clip;
    if (c == null) return;
    Rect? box;
    for (final s in c.strokes) {
      final r = _strokeRect(s);
      box = box == null ? r : box.expandToInclude(r);
    }
    for (final t in c.texts) {
      final r = _textRect(t);
      box = box == null ? r : box.expandToInclude(r);
    }
    for (final i in c.images) {
      final r = Rect.fromLTWH(i.x, i.y, i.w, i.h);
      box = box == null ? r : box.expandToInclude(r);
    }
    if (box == null) return;
    final viewTop = _scroll.hasClients ? _scroll.offset / _scale : 0.0;
    final dx = 24 - box.left;
    final dy = viewTop + 70 - box.top;
    _push();
    final ns = [for (final s in c.strokes) s.shifted(dx, dy)];
    final nt = [for (final t in c.texts) t.shifted(dx, dy)];
    final ni = [for (final i in c.images) i.shifted(dx, dy)];
    _b.strokes = [..._b.strokes, ...ns];
    _b.texts = [..._b.texts, ...nt];
    _b.images = [..._b.images, ...ni];
    _selS
      ..clear()
      ..addAll(ns);
    _selT
      ..clear()
      ..addAll(nt);
    _selI
      ..clear()
      ..addAll(ni);
    final b = _selBounds;
    if (b != null) _growToY(b.bottom);
    _changed();
  }

  /// Galeriden resim seçip görünen sayfaya koyar; seçili bırakır, hemen
  /// sürüklenip büyütülebilir. Üstüne yazı yazılabilir, çizilebilir.
  Future<void> _addImage() async {
    try {
      final f = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        imageQuality: 70,
      );
      if (f == null || !mounted) return;
      final id = await NotesStore.instance.putImage(await f.readAsBytes());
      final img = await InkImageCache.instance.load(id);
      if (img == null || !mounted) return;
      final w = math.min(220.0, 360.0);
      final h = w * img.height / img.width;
      final viewTop = _scroll.hasClients ? _scroll.offset / _scale : 0.0;
      final ni = InkImage((400 - w) / 2, viewTop + 70, w, h, id);
      _push();
      _b.images = [..._b.images, ni];
      _tool = _Tool.select;
      _selS.clear();
      _selT.clear();
      _selI
        ..clear()
        ..add(ni);
      _growToY(ni.y + ni.h);
      _changed();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Resim eklenemedi.')));
    }
  }

  // ---- Yazı ----
  static const _deleteMark = '#sil#';

  Future<void> _textDialog(double x, double y, {InkText? existing}) async {
    final ctl = TextEditingController(text: existing?.text ?? '');
    var size = existing?.size ?? 22.0;
    final result = await showDialog<String>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setD) => AlertDialog(
          title: Text(existing == null ? 'Yazı ekle' : 'Yazıyı düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctl,
                autofocus: true,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Yazı'),
              ),
              const SizedBox(height: 12),
              SegmentedButton<double>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 15, label: Text('Küçük')),
                  ButtonSegment(value: 22, label: Text('Orta')),
                  ButtonSegment(value: 34, label: Text('Büyük')),
                ],
                selected: {size},
                onSelectionChanged: (v) => setD(() => size = v.first),
              ),
            ],
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () => Navigator.pop(c, _deleteMark),
                child: const Text('Sil'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, ctl.text),
              child: const Text('Tamam'),
            ),
          ],
        ),
      ),
    );
    ctl.dispose();
    if (result == null || !mounted) return;
    if (result == _deleteMark) {
      _push();
      _b.texts = [
        for (final t in _b.texts)
          if (t != existing) t,
      ];
      _changed();
      return;
    }
    final text = result.trim();
    if (text.isEmpty) return;
    _push();
    final nt = InkText(
      existing?.x ?? x,
      existing?.y ?? y,
      text,
      existing?.color ?? _color,
      size,
    );
    _b.texts = [
      for (final t in _b.texts)
        if (t != existing) t,
      nt,
    ];
    if (existing == null) _growToY(y + size * 2);
    _changed();
  }

  Future<void> _pickPaper() async {
    final p = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < paperNames.length; i++)
              ListTile(
                leading: Icon(
                  _b.paper == i
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(paperNames[i]),
                onTap: () => Navigator.pop(c, i),
              ),
          ],
        ),
      ),
    );
    if (p == null || !mounted) return;
    _b.paper = p;
    // Koyu kâğıtta siyah kalem görünmez: otomatik beyaza geç (ve tersi).
    if (p == 4 && _color == 0xFF111111) _color = 0xFFFFFFFF;
    if (p != 4 && _color == 0xFFFFFFFF) _color = 0xFF111111;
    _changed();
  }

  // ---- Arayüz ----
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cur = _cur;
    final liveStrokes = cur == null
        ? _b.strokes
        : [..._b.strokes, NoteStroke(_color, _width, cur, kind: _kindOf(_tool))];
    final selBounds = _selBounds;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // ---- Sayfa: ekranı baştan sona kaplar ----
            Positioned.fill(
              child: ColoredBox(
                color: t.colorScheme.surfaceContainerLowest,
                child: LayoutBuilder(
                  builder: (_, box) {
                    _scale = box.maxWidth / 400;
                    _viewH = box.maxHeight;
                    // Boş çizimde sayfa yüksekliği ekran oranından alınır.
                    if (_b.drawEmpty && _b.pages == 1) {
                      _b.pageH = box.maxHeight / _scale;
                    }
                    final totalH = _b.pageH * _b.pages * _scale;
                    return Listener(
                      onPointerSignal: (e) {
                        if (e is PointerScrollEvent) {
                          _scrollBy(e.scrollDelta.dy);
                        }
                      },
                      child: SingleChildScrollView(
                        controller: _scroll,
                        physics: const NeverScrollableScrollPhysics(),
                        child: SizedBox(
                          width: box.maxWidth,
                          height: totalH,
                          child: Listener(
                            behavior: HitTestBehavior.opaque,
                            onPointerDown: _down,
                            onPointerMove: _move,
                            onPointerUp: _up,
                            onPointerCancel: _up,
                            child: CustomPaint(
                              size: Size(box.maxWidth, totalH),
                              painter: InkPainter(
                                liveStrokes,
                                _b.texts,
                                _scale,
                                _b.paper,
                                pageH: _b.pageH,
                                selStrokes: _selS,
                                selTexts: _selT,
                                selImages: _selI,
                                images: _b.images,
                                selDelta: _selDelta,
                                selRect: selBounds,
                                lasso: _lasso,
                                cursor: _tool == _Tool.eraser ? _cursor : null,
                                cursorR: _eraserR,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // ---- Köşelerde küçük geri ve bitti ----
            Positioned(
              top: 6,
              left: 6,
              child: _fab(
                Icons.arrow_back_rounded,
                'Kaydet ve kapat',
                () => Navigator.pop(context),
              ),
            ),
            Positioned(
              top: 6,
              left: 0,
              right: 0,
              child: Center(child: _pageChip(t)),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: _fab(
                Icons.check_rounded,
                'Bitti',
                () => Navigator.pop(context),
              ),
            ),
            // ---- Seçim işlemleri ----
            if (_tool == _Tool.select && (_hasSel || _clip != null))
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: Center(child: _selectionBar(t)),
              ),
            // ---- Yandaki çıkıntı ve araç şeridi ----
            if (_settingsOpen) _settingsPanel(t),
            if (_railOpen) _rail(t) else _handle(t),
          ],
        ),
      ),
    );
  }

  Widget _selectionBar(ThemeData t) => Material(
    color: t.colorScheme.surface.withValues(alpha: .95),
    elevation: 4,
    borderRadius: BorderRadius.circular(24),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_hasSel) ...[
            TextButton.icon(
              onPressed: _copySel,
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Kopyala'),
            ),
            TextButton.icon(
              onPressed: _cutSel,
              icon: const Icon(Icons.content_cut_rounded, size: 18),
              label: const Text('Kes'),
            ),
            TextButton.icon(
              onPressed: _deleteSel,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('Sil'),
            ),
          ],
          if (_clip != null)
            TextButton.icon(
              onPressed: _paste,
              icon: const Icon(Icons.content_paste_rounded, size: 18),
              label: const Text('Yapıştır'),
            ),
        ],
      ),
    ),
  );

  Widget _fab(IconData icon, String tip, VoidCallback f) => Material(
    color: Theme.of(context).colorScheme.surface.withValues(alpha: .82),
    shape: const CircleBorder(),
    elevation: 2,
    child: IconButton(
      tooltip: tip,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 22),
      onPressed: f,
    ),
  );

  Widget _pageChip(ThemeData t) => AnimatedBuilder(
    animation: _scroll,
    builder: (_, _) {
      final off = _scroll.hasClients ? _scroll.offset : 0.0;
      final per = _b.pageH * _scale;
      final page = per <= 0
          ? 1
          : ((off + _viewH / 2) / per).floor().clamp(0, _b.pages - 1) + 1;
      return Material(
        color: t.colorScheme.surface.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(14),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(
            'Sayfa $page / ${_b.pages}',
            style: t.textTheme.labelMedium,
          ),
        ),
      );
    },
  );

  IconData _toolIcon(_Tool x) => switch (x) {
    _Tool.pen => Icons.edit_rounded,
    _Tool.pencil => Icons.create_rounded,
    _Tool.brush => Icons.brush_rounded,
    _Tool.marker => Icons.highlight_rounded,
    _Tool.eraser => Icons.auto_fix_normal_rounded,
    _Tool.select => Icons.gesture_rounded,
    _Tool.text => Icons.text_fields_rounded,
    _Tool.hand => Icons.pan_tool_alt_rounded,
  };

  String _toolName(_Tool x) => switch (x) {
    _Tool.pen => 'Tükenmez',
    _Tool.pencil => 'Kurşun kalem',
    _Tool.brush => 'Fırça',
    _Tool.marker => 'Fosforlu',
    _Tool.eraser => 'Silgi',
    _Tool.select => 'Seç (daire çiz, taşı, kopyala)',
    _Tool.text => 'Yazı (dokun: ekle, sürükle: taşı)',
    _Tool.hand => 'Kaydır',
  };

  /// Kapalıyken: sağ kenarda küçük bir çıkıntı (şu anki aracı gösterir).
  Widget _handle(ThemeData t) => Positioned(
    right: 0,
    top: 0,
    bottom: 0,
    child: Center(
      child: Material(
        color: t.colorScheme.surface.withValues(alpha: .9),
        elevation: 3,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(18)),
        child: InkWell(
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(18),
          ),
          onTap: () => setState(() => _railOpen = true),
          child: SizedBox(
            width: 38,
            height: 84,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_toolIcon(_tool), size: 20),
                const SizedBox(height: 4),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Color(_color),
                    shape: BoxShape.circle,
                    border: Border.all(color: t.colorScheme.outlineVariant),
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _railButton(
    IconData icon,
    String tip,
    VoidCallback? f, {
    bool selected = false,
  }) => IconButton(
    tooltip: tip,
    visualDensity: VisualDensity.compact,
    isSelected: selected,
    style: IconButton.styleFrom(
      backgroundColor: selected
          ? Theme.of(context).colorScheme.primaryContainer
          : null,
    ),
    onPressed: f,
    icon: Icon(icon, size: 22),
  );

  /// Açıkken: sağda dikey araç şeridi (sayfanın üstüne biner, küçük).
  Widget _rail(ThemeData t) => Positioned(
    right: 0,
    top: 54,
    bottom: 8,
    child: Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: t.colorScheme.surface.withValues(alpha: .94),
        elevation: 4,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(18)),
        child: SizedBox(
          width: 52,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _railButton(
                  Icons.chevron_right_rounded,
                  'Araçları gizle',
                  () => setState(() {
                    _railOpen = false;
                    _settingsOpen = false;
                  }),
                ),
                for (final x in _Tool.values)
                  _railButton(
                    _toolIcon(x),
                    _toolName(x),
                    () => setState(() {
                      _tool = x;
                      if (x != _Tool.select) {
                        _selS.clear();
                        _selT.clear();
                        _selI.clear();
                      }
                      // Silgiyi seçince boyut/tür paneli açılır.
                      _settingsOpen = x == _Tool.eraser;
                    }),
                    selected: _tool == x,
                  ),
                _railButton(
                  Icons.add_photo_alternate_outlined,
                  'Resim ekle',
                  () {
                    setState(() {
                      _railOpen = false;
                      _settingsOpen = false;
                    });
                    _addImage();
                  },
                ),
                const Divider(height: 8),
                // Renk ve kalınlık
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _settingsOpen = !_settingsOpen),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Color(_color),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: t.colorScheme.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
                _railButton(
                  Icons.undo_rounded,
                  'Geri al',
                  _history.isEmpty ? null : _doUndo,
                ),
                _railButton(
                  Icons.redo_rounded,
                  'Yinele',
                  _redo.isEmpty ? null : _doRedo,
                ),
                _railButton(Icons.grid_on_rounded, 'Kâğıt türü', _pickPaper),
                _railButton(
                  Icons.note_add_outlined,
                  _b.pages >= maxPages
                      ? 'En fazla $maxPages sayfa'
                      : 'Sayfa ekle',
                  _b.pages >= maxPages ? null : _addPage,
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  /// Renk ve kalınlık (silgideyken: silgi türü ve boyutu): şeridin soluna
  /// açılan küçük panel.
  Widget _settingsPanel(ThemeData t) => Positioned(
    right: 58,
    top: 70,
    child: Material(
      color: t.colorScheme.surface.withValues(alpha: .96),
      elevation: 4,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: 220,
          child: _tool == _Tool.eraser ? _eraserSettings(t) : _penSettings(t),
        ),
      ),
    ),
  );

  Widget _eraserSettings(ThemeData t) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: false, label: Text('Çizgiyi sil')),
          ButtonSegment(value: true, label: Text('Normal silgi')),
        ],
        selected: {_pixelEraser},
        onSelectionChanged: (v) => setState(() => _pixelEraser = v.first),
      ),
      const SizedBox(height: 6),
      Text(
        _pixelEraser
            ? 'Dokunduğun yeri siler, çizginin geri kalanı durur.'
            : 'Dokunduğun çizgiyi baştan sona siler.',
        style: t.textTheme.bodySmall,
      ),
      Row(
        children: [
          Expanded(
            child: Slider(
              min: 5,
              max: 45,
              value: _eraserR,
              onChanged: (v) => setState(() => _eraserR = v),
            ),
          ),
          SizedBox(
            width: 34,
            height: 34,
            child: Center(
              child: Container(
                width: (_eraserR * 0.75).clamp(6, 34),
                height: (_eraserR * 0.75).clamp(6, 34),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: t.colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _penSettings(ThemeData t) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final c in _colors)
            GestureDetector(
              onTap: () => setState(() {
                _color = c;
                if (_tool == _Tool.hand || _tool == _Tool.select) {
                  _tool = _Tool.pen;
                }
              }),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: Color(c),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _color == c
                        ? t.colorScheme.primary
                        : t.colorScheme.outlineVariant,
                    width: _color == c ? 3 : 1,
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Slider(
              min: 1.5,
              max: 18,
              value: _width,
              onChanged: (v) => setState(() => _width = v),
            ),
          ),
          SizedBox(
            width: 28,
            height: 28,
            child: Center(
              child: Container(
                width: _width.clamp(3, 26),
                height: _width.clamp(3, 26),
                decoration: BoxDecoration(
                  color: Color(_color),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
