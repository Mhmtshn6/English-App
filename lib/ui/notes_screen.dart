import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../services/notes_store.dart';
import 'common.dart';
import 'draw_screen.dart';
import 'ghost.dart';
import 'note_pdf.dart';
import 'notes_ink.dart';

/// Not rengi: 0 varsayılan, 1-5 pastel tonlar (koyu temada koyu karşılıkları).
Color noteTone(BuildContext c, int i) {
  final t = Theme.of(c);
  if (i <= 0 || i > 5) return t.colorScheme.surfaceContainerHigh;
  const light = [0xFFFFF4C2, 0xFFDDF3D6, 0xFFD6E8FB, 0xFFFBDDE6, 0xFFE8DDFB];
  const dark = [0xFF4A4220, 0xFF27402A, 0xFF22384F, 0xFF4F2A38, 0xFF3A2D52];
  return Color((t.brightness == Brightness.dark ? dark : light)[i - 1]);
}

Future<bool> _askDelete(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Not silinsin mi?'),
      content: const Text('Bu not ve içindeki resimler silinir.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Sil'),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Not defterim: yazı, resim ve çizimle sayfalar. Her şey yalnızca bu
/// cihazda saklanır.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _store = NotesStore.instance;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _store.load();
    _store.addListener(_changed);
  }

  @override
  void dispose() {
    _store.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _open(Note n, {String? start}) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => NoteEditor(note: n, start: start)),
  );

  Future<void> _new() async {
    final what = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.text_fields_rounded),
              title: const Text('Yazı notu'),
              onTap: () => Navigator.pop(c, 'text'),
            ),
            ListTile(
              leading: const Icon(Icons.brush_rounded),
              title: const Text('Çizim'),
              subtitle: const Text('Kalemle ya da parmakla'),
              onTap: () => Navigator.pop(c, 'draw'),
            ),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: const Text('Resimli not'),
              onTap: () => Navigator.pop(c, 'image'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (what == null || !mounted) return;
    await _open(_store.create(), start: what == 'text' ? null : what);
  }

  bool _matches(Note n) {
    if (_q.isEmpty) return true;
    final q = _q.toLowerCase();
    return n.title.toLowerCase().contains(q) ||
        n.preview.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final all = _store.notes;
    final notes = all.where(_matches).toList();
    final left = <Note>[], right = <Note>[];
    for (var i = 0; i < notes.length; i++) {
      (i.isEven ? left : right).add(notes[i]);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Not defterim')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _new,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Yeni'),
      ),
      body: Readable(
        child: all.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(24),
                children: const [
                  SizedBox(height: 40),
                  GhostSays(
                    'Burası senin defterin. Kelimeleri, cümleleri not al, '
                    'resim ekle ya da kalemle çiz. Hepsi sadece telefonunda kalır.',
                    size: 64,
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                    child: TextField(
                      onChanged: (v) => setState(() => _q = v.trim()),
                      decoration: InputDecoration(
                        hintText: 'Notlarda ara',
                        prefixIcon: const Icon(Icons.search_rounded),
                        isDense: true,
                        filled: true,
                        fillColor: t.colorScheme.surfaceContainerHigh,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  if (notes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('Bu aramayla not bulunamadı.')),
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _column(left)),
                        Expanded(child: _column(right)),
                      ],
                    ),
                ],
              ),
      ),
    );
  }

  Widget _column(List<Note> list) =>
      Column(children: [for (final n in list) _card(n)]);

  static String _date(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String p(int v) => v.toString().padLeft(2, '0');
    return '${p(d.day)}.${p(d.month)}.${d.year}';
  }

  Widget _card(Note n) {
    final t = Theme.of(context);
    final draw = n.firstDraw;
    final img = n.firstImage;
    final bytes = img == null ? null : _store.imageBytes(img.imageId);
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: noteTone(context, n.color),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(n),
          onLongPress: () async {
            if (await _askDelete(context)) await _store.delete(n);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (draw != null)
                AspectRatio(
                  aspectRatio: 400 / draw.pageH,
                  child: DrawPreview(draw),
                )
              else if (bytes != null)
                Image.memory(
                  bytes,
                  height: 110,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (n.preview.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        n.preview,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      _date(n.updated),
                      style: t.textTheme.labelSmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bir not sayfası: başlık, ardından alt alta bloklar (yazı, resim, çizim).
class NoteEditor extends StatefulWidget {
  final Note note;

  /// Açılır açılmaz yapılacak: 'draw' çizim ekranı, 'image' resim seçici.
  final String? start;
  const NoteEditor({super.key, required this.note, this.start});
  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> with WidgetsBindingObserver {
  final _store = NotesStore.instance;
  late final Note _note = widget.note;
  final Map<NoteBlock, TextEditingController> _ctl = {};
  late final TextEditingController _title = TextEditingController(
    text: widget.note.heading,
  );
  Timer? _debounce;
  bool _deleted = false;
  final Map<NoteBlock, FocusNode> _nodes = {};
  NoteBlock? _focused;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Uygulama arka plana giderken (ya da kapanırken) not hemen kaydedilir.
    if (state != AppLifecycleState.resumed && !_deleted) {
      _debounce?.cancel();
      _flush();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.start != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.start == 'draw') {
          _addDraw();
        } else if (widget.start == 'image') {
          _addImage();
        }
      });
    }
  }

  TextEditingController _controllerFor(NoteBlock b) =>
      _ctl.putIfAbsent(b, () => TextEditingController(text: b.text));

  FocusNode _nodeFor(NoteBlock b) => _nodes.putIfAbsent(b, () {
    final n = FocusNode();
    n.addListener(() {
      if (n.hasFocus && mounted && _focused != b) {
        setState(() => _focused = b);
      }
    });
    return n;
  });

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    if (!_deleted) _flush();
    _title.dispose();
    for (final c in _ctl.values) {
      c.dispose();
    }
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _flush() {
    _note.heading = _title.text;
    for (final e in _ctl.entries) {
      e.key.text = e.value.text;
    }
    _store.save(_note);
  }

  void _touched() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _flush);
  }

  void _addTodo() {
    final b = NoteBlock.todo();
    setState(() {
      _note.blocks.add(b);
      _fresh.add(b.items.first);
    });
    _touched();
  }

  void _addText() {
    setState(() => _note.blocks.add(NoteBlock.text()));
    _touched();
  }

  Future<void> _addImage() async {
    try {
      final f = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        imageQuality: 70,
      );
      if (f == null) return;
      final id = await _store.putImage(await f.readAsBytes());
      if (!mounted) return;
      setState(() => _note.blocks.add(NoteBlock.image(id)));
      _flush();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Resim eklenemedi.')));
    }
  }

  /// Çizim ekranını açar. Her çizgi anında not içine ve diske kaydedilir;
  /// kullanıcı geri dönse bile hiçbir şey kaybolmaz.
  Future<void> _openDraw(NoteBlock b) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DrawScreen(
          block: b,
          onChanged: () {
            if (!_note.blocks.contains(b) && !b.drawEmpty) {
              _note.blocks.add(b);
            }
            _touched();
          },
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      if (b.drawEmpty) _note.blocks.remove(b);
      if (_note.blocks.isEmpty) _note.blocks.add(NoteBlock.text());
    });
    _flush();
  }

  Future<void> _addDraw() => _openDraw(NoteBlock.draw());

  Future<void> _editDraw(NoteBlock b) => _openDraw(b);

  void _remove(NoteBlock b) {
    setState(() {
      _note.blocks.remove(b);
      _ctl.remove(b)?.dispose();
      _nodes.remove(b)?.dispose();
      if (_focused == b) _focused = null;
      if (_note.blocks.isEmpty) _note.blocks.add(NoteBlock.text());
    });
    _flush();
  }

  Future<void> _pickColor() async {
    final c = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i <= 5; i++)
                GestureDetector(
                  onTap: () => Navigator.pop(ctx, i),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: noteTone(ctx, i),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _note.color == i
                            ? Theme.of(ctx).colorScheme.primary
                            : Theme.of(ctx).colorScheme.outlineVariant,
                        width: _note.color == i ? 3 : 1,
                      ),
                    ),
                    child: i == 0
                        ? const Icon(Icons.format_color_reset_outlined, size: 20)
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (c == null || !mounted) return;
    setState(() => _note.color = c);
    _flush();
  }

  /// Notu (yazı, resim, çizim) PDF yapıp paylaşım penceresini açar.
  Future<void> _sharePdf() async {
    _debounce?.cancel();
    _flush();
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('PDF hazırlanıyor...'), duration: Duration(seconds: 2)),
    );
    try {
      final bytes = await buildNotePdf(_note);
      var name = _note.title.replaceAll(RegExp(r'[^A-Za-z0-9ÇĞİÖŞÜçğıöşü _-]'), '').trim();
      if (name.isEmpty) name = 'not';
      if (name.length > 40) name = name.substring(0, 40);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/pdf', name: '$name.pdf')],
          fileNameOverrides: ['$name.pdf'],
          subject: _note.title,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('PDF hazırlanamadı.')),
      );
    }
  }

  Future<void> _delete() async {
    if (!await _askDelete(context) || !mounted) return;
    _debounce?.cancel();
    _deleted = true;
    await _store.delete(_note);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      backgroundColor: noteTone(context, _note.color),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: 'PDF olarak paylaş',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _sharePdf,
          ),
          IconButton(
            tooltip: 'Not rengi',
            icon: const Icon(Icons.palette_outlined),
            onPressed: _pickColor,
          ),
          IconButton(
            tooltip: 'Sil',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _delete,
          ),
        ],
      ),
      body: Readable(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  TextField(
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    style: t.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Başlık',
                    ),
                    onChanged: (_) => _touched(),
                  ),
                  for (final b in List.of(_note.blocks))
                    switch (b.type) {
                      'image' => _imageBlock(b),
                      'draw' => _drawBlock(b),
                      'todo' => _todoBlock(b),
                      _ => _textBlock(b),
                    },
                ],
              ),
            ),
            if (_focused != null &&
                _focused!.type == 'text' &&
                _note.blocks.contains(_focused))
              _formatBar(_focused!),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  elevation: 3,
                  color: t.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(32),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Yazı ekle',
                          icon: const Icon(Icons.text_fields_rounded),
                          onPressed: _addText,
                        ),
                        IconButton(
                          tooltip: 'Yapılacaklar listesi',
                          icon: const Icon(Icons.checklist_rounded),
                          onPressed: _addTodo,
                        ),
                        IconButton(
                          tooltip: 'Resim ekle',
                          icon: const Icon(Icons.image_outlined),
                          onPressed: _addImage,
                        ),
                        IconButton(
                          tooltip: 'Çizim ekle',
                          icon: const Icon(Icons.brush_outlined),
                          onPressed: _addDraw,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _textColors = [
    null,
    Color(0xFFDC2626),
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFEA580C),
    Color(0xFF9333EA),
  ];

  TextStyle _textStyle(NoteBlock b, ThemeData t) {
    final base =
        (switch (b.style) {
          1 => t.textTheme.headlineSmall,
          2 => t.textTheme.titleLarge,
          _ => t.textTheme.bodyLarge,
        })!;
    final mult = const [0.88, 1.0, 1.25][b.size.clamp(0, 2)];
    final heavy = b.bold || b.style == 1 || b.style == 2;
    return base.copyWith(
      fontSize: (base.fontSize ?? 16) * mult,
      fontWeight: heavy ? FontWeight.w800 : base.fontWeight,
      fontStyle: b.italic || b.style == 4 ? FontStyle.italic : null,
      color: _textColors[b.tcolor.clamp(0, 5)],
      height: 1.4,
    );
  }

  /// Madde listesi: Enter'a basınca yeni satırın başına madde işareti koyar.
  void _bullet(NoteBlock b) {
    if (b.style != 3) return;
    final c = _controllerFor(b);
    final text = c.text;
    if (text.endsWith('\n')) {
      c.text = '$text• ';
      c.selection = TextSelection.collapsed(offset: c.text.length);
    }
  }

  void _setStyle(NoteBlock b, int style) {
    final c = _controllerFor(b);
    var lines = c.text.split('\n');
    if (style == 3) {
      lines = [for (final l in lines) l.startsWith('• ') ? l : '• $l'];
    } else if (b.style == 3) {
      lines = [for (final l in lines) l.startsWith('• ') ? l.substring(2) : l];
    }
    c.text = lines.join('\n');
    c.selection = TextSelection.collapsed(offset: c.text.length);
    setState(() => b.style = style);
    _touched();
  }

  Widget _textBlock(NoteBlock b) {
    final t = Theme.of(context);
    final field = TextField(
      controller: _controllerFor(b),
      focusNode: _nodeFor(b),
      minLines: 1,
      maxLines: null,
      textCapitalization: TextCapitalization.sentences,
      style: _textStyle(b, t),
      decoration: InputDecoration(
        border: InputBorder.none,
        hintText: _note.blocks.length == 1 && b.style == 0
            ? 'Notunu yaz...'
            : null,
      ),
      onChanged: (_) {
        _bullet(b);
        _touched();
      },
    );
    if (b.style != 4) return field;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: t.colorScheme.primary, width: 3),
        ),
      ),
      child: field,
    );
  }

  Widget _formatBar(NoteBlock b) {
    final t = Theme.of(context);
    Widget chip(String label, int st) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: ChoiceChip(
        label: Text(label),
        selected: b.style == st,
        visualDensity: VisualDensity.compact,
        onSelected: (_) => _setStyle(b, st),
      ),
    );
    Widget tog(IconData i, String tip, bool on, VoidCallback f) =>
        IconButton.filledTonal(
          isSelected: on,
          tooltip: tip,
          visualDensity: VisualDensity.compact,
          onPressed: f,
          icon: Icon(i, size: 20),
        );
    return Material(
      color: t.colorScheme.surfaceContainerHigh,
      child: SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            Center(child: chip('Normal', 0)),
            Center(child: chip('Başlık', 1)),
            Center(child: chip('Alt başlık', 2)),
            Center(child: chip('• Liste', 3)),
            Center(child: chip('Alıntı', 4)),
            const SizedBox(width: 8),
            tog(Icons.format_bold_rounded, 'Kalın', b.bold, () {
              setState(() => b.bold = !b.bold);
              _touched();
            }),
            tog(Icons.format_italic_rounded, 'İtalik', b.italic, () {
              setState(() => b.italic = !b.italic);
              _touched();
            }),
            tog(Icons.text_decrease_rounded, 'Küçült', b.size == 0, () {
              setState(() => b.size = b.size > 0 ? b.size - 1 : 0);
              _touched();
            }),
            tog(Icons.text_increase_rounded, 'Büyüt', b.size == 2, () {
              setState(() => b.size = b.size < 2 ? b.size + 1 : 2);
              _touched();
            }),
            const SizedBox(width: 6),
            for (var i = 0; i < _textColors.length; i++)
              GestureDetector(
                onTap: () {
                  setState(() => b.tcolor = i);
                  _touched();
                },
                child: Container(
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
                  decoration: BoxDecoration(
                    color: _textColors[i] ?? t.colorScheme.onSurface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: b.tcolor == i
                          ? t.colorScheme.primary
                          : t.colorScheme.outlineVariant,
                      width: b.tcolor == i ? 3 : 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  final Set<TodoItem> _fresh = {};

  Widget _todoBlock(NoteBlock b) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final it in List.of(b.items))
            _TodoRow(
              key: ObjectKey(it),
              item: it,
              autofocus: _fresh.remove(it),
              onChanged: _touched,
              onToggle: () {
                setState(() => it.done = !it.done);
                _touched();
              },
              onSubmit: () {
                final i = b.items.indexOf(it);
                final n = TodoItem();
                setState(() {
                  b.items.insert(i + 1, n);
                  _fresh.add(n);
                });
                _touched();
              },
              onDelete: () {
                setState(() {
                  b.items.remove(it);
                  if (b.items.isEmpty) _note.blocks.remove(b);
                  if (_note.blocks.isEmpty) _note.blocks.add(NoteBlock.text());
                });
                _flush();
              },
            ),
          TextButton.icon(
            onPressed: () {
              final n = TodoItem();
              setState(() {
                b.items.add(n);
                _fresh.add(n);
              });
              _touched();
            },
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(
              'Madde ekle',
              style: t.textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _blockFrame(NoteBlock b, Widget child) => Stack(
    children: [
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
      Positioned(
        top: 12,
        right: 6,
        child: IconButton.filledTonal(
          tooltip: 'Kaldır',
          visualDensity: VisualDensity.compact,
          onPressed: () => _remove(b),
          icon: const Icon(Icons.close_rounded, size: 18),
        ),
      ),
    ],
  );

  Widget _imageBlock(NoteBlock b) {
    final bytes = _store.imageBytes(b.imageId);
    return _blockFrame(
      b,
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: bytes == null
            ? const SizedBox(
                height: 80,
                child: Center(child: Text('Resim bulunamadı')),
              )
            : Image.memory(bytes, fit: BoxFit.fitWidth, width: double.infinity),
      ),
    );
  }

  Widget _drawBlock(NoteBlock b) => _blockFrame(
    b,
    GestureDetector(
      onTap: () => _editDraw(b),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            AspectRatio(aspectRatio: 400 / b.pageH, child: DrawPreview(b)),
            if (b.pages > 1)
              Positioned(
                left: 8,
                bottom: 8,
                child: Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text('+${b.pages - 1} sayfa daha'),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Yapılacaklar listesinde bir satır: onay kutusu + yazı + sil.
class _TodoRow extends StatefulWidget {
  final TodoItem item;
  final bool autofocus;
  final VoidCallback onChanged;
  final VoidCallback onToggle;
  final VoidCallback onSubmit;
  final VoidCallback onDelete;
  const _TodoRow({
    super.key,
    required this.item,
    required this.autofocus,
    required this.onChanged,
    required this.onToggle,
    required this.onSubmit,
    required this.onDelete,
  });

  @override
  State<_TodoRow> createState() => _TodoRowState();
}

class _TodoRowState extends State<_TodoRow> {
  late final TextEditingController _c = TextEditingController(
    text: widget.item.text,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final done = widget.item.done;
    return Row(
      children: [
        Checkbox(value: done, onChanged: (_) => widget.onToggle()),
        Expanded(
          child: TextField(
            controller: _c,
            autofocus: widget.autofocus,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            style: t.textTheme.bodyLarge?.copyWith(
              decoration: done ? TextDecoration.lineThrough : null,
              color: done ? t.colorScheme.onSurfaceVariant : null,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              hintText: 'Madde',
            ),
            onChanged: (v) {
              widget.item.text = v;
              widget.onChanged();
            },
            onSubmitted: (_) => widget.onSubmit(),
          ),
        ),
        IconButton(
          tooltip: 'Maddeyi sil',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.close_rounded, size: 18),
          onPressed: widget.onDelete,
        ),
      ],
    );
  }
}
