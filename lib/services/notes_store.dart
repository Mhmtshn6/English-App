import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Not defteri: yalnızca bu cihazda saklanır, sunucuya hiçbir şey gitmez.
/// Notlar tek bir JSON listesi, resimler ayrı anahtarlarda (küçültülmüş,
/// base64) tutulur. Çizimler çizgi listesi olarak notun içindedir.
class NoteStroke {
  final int color; // ARGB
  final double width;

  /// Kalem türü: 0 tükenmez, 1 fosforlu, 2 kurşun kalem, 3 fırça.
  final int kind;
  final List<double> pts; // x0,y0,p0, x1,y1,p1... (p: kalem basıncı 0..1)
  const NoteStroke(this.color, this.width, this.pts, {this.kind = 0});

  bool get highlighter => kind == 1;
  int get count => pts.length ~/ 3;

  /// Aynı çizginin (dx, dy) kadar kaydırılmış kopyası (taşıma, yapıştırma).
  NoteStroke shifted(double dx, double dy) => NoteStroke(
    color,
    width,
    [
      for (var i = 0; i < pts.length; i++)
        i % 3 == 0 ? pts[i] + dx : (i % 3 == 1 ? pts[i] + dy : pts[i]),
    ],
    kind: kind,
  );

  /// Basınç değişiyorsa (stylus) çizgi kalınlığı değişir.
  bool get variable {
    if (count < 2) return false;
    var lo = 1.0, hi = 0.0;
    for (var i = 2; i < pts.length; i += 3) {
      lo = lo < pts[i] ? lo : pts[i];
      hi = hi > pts[i] ? hi : pts[i];
    }
    return hi - lo > 0.08;
  }

  Map<String, dynamic> toJson() => {
    'c': color,
    'w': width,
    if (kind != 0) 'k': kind,
    'p': [for (final v in pts) double.parse(v.toStringAsFixed(1))],
  };

  factory NoteStroke.fromJson(Map<String, dynamic> j) => NoteStroke(
    j['c'] as int,
    (j['w'] as num).toDouble(),
    [for (final v in j['p'] as List) (v as num).toDouble()],
    kind: (j['k'] ?? 0) as int,
  );
}

/// Çizim sayfasına yerleştirilen yazı.
class InkText {
  double x, y;
  String text;
  int color; // ARGB
  double size; // sayfa biriminde yazı boyu
  InkText(this.x, this.y, this.text, this.color, this.size);

  InkText shifted(double dx, double dy) =>
      InkText(x + dx, y + dy, text, color, size);

  Map<String, dynamic> toJson() => {
    'x': double.parse(x.toStringAsFixed(1)),
    'y': double.parse(y.toStringAsFixed(1)),
    't': text,
    'c': color,
    's': size,
  };

  factory InkText.fromJson(Map<String, dynamic> j) => InkText(
    (j['x'] as num).toDouble(),
    (j['y'] as num).toDouble(),
    (j['t'] ?? '') as String,
    (j['c'] ?? 0xFF111111) as int,
    ((j['s'] ?? 22) as num).toDouble(),
  );
}

/// Çizim sayfasına yerleştirilen resim (taşınır, boyu değişir).
class InkImage {
  final double x, y, w, h;
  final String imageId;
  const InkImage(this.x, this.y, this.w, this.h, this.imageId);

  InkImage shifted(double dx, double dy) =>
      InkImage(x + dx, y + dy, w, h, imageId);

  InkImage withWidth(double nw) =>
      InkImage(x, y, nw, nw * h / w, imageId);

  Map<String, dynamic> toJson() => {
    'x': double.parse(x.toStringAsFixed(1)),
    'y': double.parse(y.toStringAsFixed(1)),
    'w': double.parse(w.toStringAsFixed(1)),
    'h': double.parse(h.toStringAsFixed(1)),
    'i': imageId,
  };

  factory InkImage.fromJson(Map<String, dynamic> j) => InkImage(
    (j['x'] as num).toDouble(),
    (j['y'] as num).toDouble(),
    (j['w'] as num).toDouble(),
    (j['h'] as num).toDouble(),
    (j['i'] ?? '') as String,
  );
}

/// Yapılacaklar listesinde bir madde.
class TodoItem {
  String text;
  bool done;
  TodoItem([this.text = '', this.done = false]);
}

/// Bir not bloğu: yazı, resim, çizim ya da yapılacaklar listesi.
class NoteBlock {
  final String type; // 'text' | 'image' | 'draw' | 'todo'
  String text;
  String imageId;
  List<NoteStroke> strokes;
  double pageH; // bir sayfanın yüksekliği (genişlik her zaman 400 birim)
  int pages; // sayfa sayısı (en fazla 20)
  int paper; // 0 beyaz, 1 krem, 2 kareli, 3 çizgili, 4 koyu
  List<InkText> texts;
  List<InkImage> images; // çizim sayfasındaki resimler

  // Yazı biçimi (blok bazında).
  int style = 0; // 0 normal, 1 başlık, 2 alt başlık, 3 madde listesi, 4 alıntı
  bool bold = false;
  bool italic = false;
  int size = 1; // 0 küçük, 1 normal, 2 büyük
  int tcolor = 0; // 0 varsayılan, 1-5 renkler

  List<TodoItem> items;

  NoteBlock._(
    this.type, {
    this.text = '',
    this.imageId = '',
    List<NoteStroke>? strokes,
    this.pageH = 500,
    this.pages = 1,
    this.paper = 0,
    List<InkText>? texts,
    List<InkImage>? images,
    List<TodoItem>? items,
  }) : strokes = strokes ?? [],
       texts = texts ?? [],
       images = images ?? [],
       items = items ?? [];

  factory NoteBlock.text([String text = '']) =>
      NoteBlock._('text', text: text);
  factory NoteBlock.image(String id) => NoteBlock._('image', imageId: id);
  factory NoteBlock.draw({
    List<NoteStroke>? strokes,
    double pageH = 500,
    int pages = 1,
    int paper = 0,
    List<InkText>? texts,
    List<InkImage>? images,
  }) => NoteBlock._(
    'draw',
    strokes: strokes,
    pageH: pageH,
    pages: pages,
    paper: paper,
    texts: texts,
    images: images,
  );

  /// Çizim bloğu boş mu (çizgi ve yazı yok)?
  bool get drawEmpty => strokes.isEmpty && texts.isEmpty && images.isEmpty;

  double get height => pageH * pages;
  factory NoteBlock.todo() => NoteBlock._('todo', items: [TodoItem()]);

  bool get isBlankText => type == 'text' && text.trim().isEmpty;

  Map<String, dynamic> toJson() => {
    't': type,
    if (type == 'text') ...{
      'x': text,
      if (style != 0) 'st': style,
      if (bold) 'b': 1,
      if (italic) 'i': 1,
      if (size != 1) 'sz': size,
      if (tcolor != 0) 'tc': tcolor,
    },
    if (type == 'image') 'i': imageId,
    if (type == 'draw') ...{
      's': [for (final s in strokes) s.toJson()],
      'ph': pageH,
      'pg': pages,
      'pp': paper,
      if (texts.isNotEmpty) 'tx': [for (final t in texts) t.toJson()],
      if (images.isNotEmpty) 'im': [for (final i in images) i.toJson()],
    },
    if (type == 'todo')
      'td': [
        for (final it in items) {'t': it.text, 'd': it.done ? 1 : 0},
      ],
  };

  factory NoteBlock.fromJson(Map<String, dynamic> j) {
    switch (j['t']) {
      case 'image':
        return NoteBlock.image((j['i'] ?? '') as String);
      case 'draw':
        return NoteBlock.draw(
          strokes: [
            for (final s in (j['s'] as List? ?? const []))
              NoteStroke.fromJson(s as Map<String, dynamic>),
          ],
          pageH: ((j['ph'] ?? 500) as num).toDouble(),
          pages: (j['pg'] ?? 1) as int,
          paper: (j['pp'] ?? 0) as int,
          texts: [
            for (final t in (j['tx'] as List? ?? const []))
              InkText.fromJson(t as Map<String, dynamic>),
          ],
          images: [
            for (final i in (j['im'] as List? ?? const []))
              InkImage.fromJson(i as Map<String, dynamic>),
          ],
        );
      case 'todo':
        final b = NoteBlock._('todo');
        for (final e in (j['td'] as List? ?? const [])) {
          final m = e as Map<String, dynamic>;
          b.items.add(TodoItem((m['t'] ?? '') as String, m['d'] == 1));
        }
        if (b.items.isEmpty) b.items.add(TodoItem());
        return b;
      default:
        final b = NoteBlock.text((j['x'] ?? '') as String);
        b.style = (j['st'] ?? 0) as int;
        b.bold = j['b'] == 1;
        b.italic = j['i'] == 1;
        b.size = (j['sz'] ?? 1) as int;
        b.tcolor = (j['tc'] ?? 0) as int;
        return b;
    }
  }
}

class Note {
  final String id;
  int updated; // ms
  String heading;
  int color; // 0..5 (notes_screen'deki renk tonları)
  List<NoteBlock> blocks;
  Note(this.id, this.updated, this.blocks, {this.heading = '', this.color = 0});

  /// Listede görünen başlık: yazılan başlık, yoksa ilk dolu yazı satırı.
  String get title {
    if (heading.trim().isNotEmpty) return heading.trim();
    for (final b in blocks) {
      if (b.type == 'text') {
        final line = b.text
            .split('\n')
            .map((e) => e.trim())
            .firstWhere((e) => e.isNotEmpty, orElse: () => '');
        if (line.isNotEmpty) return line;
      }
    }
    for (final b in blocks) {
      if (b.type == 'todo') {
        final first = b.items.map((e) => e.text.trim()).firstWhere(
          (e) => e.isNotEmpty,
          orElse: () => '',
        );
        if (first.isNotEmpty) return first;
        return 'Yapılacaklar';
      }
    }
    if (blocks.any((b) => b.type == 'draw')) return 'Çizim';
    if (blocks.any((b) => b.type == 'image')) return 'Resim';
    return 'Boş not';
  }

  /// Yazılı kısım (başlık hariç), listede özet için.
  String get preview {
    final texts = [
      for (final b in blocks)
        if (b.type == 'text') b.text.trim(),
    ].where((e) => e.isNotEmpty).join('\n');
    final todos = [
      for (final b in blocks)
        if (b.type == 'todo')
          for (final it in b.items)
            if (it.text.trim().isNotEmpty)
              '${it.done ? '✓' : '○'} ${it.text.trim()}',
    ].join('  ');
    if (todos.isNotEmpty && texts.isEmpty) {
      return heading.trim().isNotEmpty
          ? todos
          : todos.split('  ').skip(1).join('  ');
    }
    if (heading.trim().isNotEmpty) return texts.replaceAll('\n', ' ');
    final lines = texts.split('\n');
    return lines.length > 1 ? lines.skip(1).join(' ').trim() : '';
  }

  NoteBlock? get firstDraw {
    for (final b in blocks) {
      if (b.type == 'draw' && !b.drawEmpty) return b;
    }
    return null;
  }

  NoteBlock? get firstImage {
    for (final b in blocks) {
      if (b.type == 'image') return b;
    }
    return null;
  }

  bool get isEmpty =>
      heading.trim().isEmpty &&
      blocks.every(
        (b) =>
            b.isBlankText ||
            (b.type == 'draw' && b.drawEmpty) ||
            (b.type == 'todo' && b.items.every((i) => i.text.trim().isEmpty)),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'u': updated,
    if (heading.isNotEmpty) 'hd': heading,
    if (color != 0) 'cl': color,
    'b': [for (final b in blocks) b.toJson()],
  };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
    j['id'] as String,
    (j['u'] ?? 0) as int,
    [
      for (final b in (j['b'] as List? ?? const []))
        NoteBlock.fromJson(b as Map<String, dynamic>),
    ],
    heading: (j['hd'] ?? '') as String,
    color: (j['cl'] ?? 0) as int,
  );
}

class NotesStore extends ChangeNotifier {
  NotesStore._();
  static final NotesStore instance = NotesStore._();

  static const _key = 'notes_v2';
  List<Note> notes = [];
  bool _loaded = false;
  SharedPreferences? _prefs;
  final Map<String, Uint8List> _imgCache = {};

  Future<void> load() async {
    if (_loaded) return;
    final p = _prefs = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        notes = [
          for (final e in jsonDecode(raw) as List)
            Note.fromJson(e as Map<String, dynamic>),
        ];
        notes.sort((a, b) => b.updated.compareTo(a.updated));
      } catch (e) {
        debugPrint('notes: $e');
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Note create() {
    final n = Note(
      'n${DateTime.now().microsecondsSinceEpoch}',
      DateTime.now().millisecondsSinceEpoch,
      [NoteBlock.text()],
    );
    return n;
  }

  /// Notu kaydeder; boşsa listeden kaldırır.
  Future<void> save(Note n) async {
    n.updated = DateTime.now().millisecondsSinceEpoch;
    notes.removeWhere((x) => x.id == n.id);
    if (!n.isEmpty) notes.insert(0, n);
    await _persist();
    notifyListeners();
  }

  Future<void> delete(Note n) async {
    notes.removeWhere((x) => x.id == n.id);
    for (final b in n.blocks) {
      final ids = [
        if (b.type == 'image') b.imageId,
        if (b.type == 'draw') for (final i in b.images) i.imageId,
      ];
      for (final id in ids) {
        await _prefs?.remove('note_img:$id');
        _imgCache.remove(id);
      }
    }
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _prefs?.setString(
      _key,
      jsonEncode([for (final n in notes) n.toJson()]),
    );
  }

  Future<String> putImage(Uint8List bytes) async {
    final id = 'i${DateTime.now().microsecondsSinceEpoch}';
    _imgCache[id] = bytes;
    await _prefs?.setString('note_img:$id', base64Encode(bytes));
    return id;
  }

  Uint8List? imageBytes(String id) {
    final c = _imgCache[id];
    if (c != null) return c;
    final raw = _prefs?.getString('note_img:$id');
    if (raw == null) return null;
    return _imgCache[id] = base64Decode(raw);
  }
}
