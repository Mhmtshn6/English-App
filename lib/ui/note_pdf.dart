import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart' show Canvas, Rect, Size;
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../services/notes_store.dart';
import 'ink_images.dart';
import 'notes_ink.dart';

/// Notu PDF'e çevirir: başlık, yazılar (biçimiyle), yapılacaklar, resimler ve
/// çizimler (her çizim sayfası ayrı bir PDF sayfası).
Future<Uint8List> buildNotePdf(Note note) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/Alegreya.ttf'));
  final doc = pw.Document(
    title: note.title,
    theme: pw.ThemeData.withFont(
      base: font,
      bold: font,
      italic: font,
      boldItalic: font,
    ),
  );

  const textColors = <int?>[
    null,
    0xFFDC2626,
    0xFF2563EB,
    0xFF16A34A,
    0xFFEA580C,
    0xFF9333EA,
  ];

  final children = <pw.Widget>[];
  if (note.heading.trim().isNotEmpty) {
    children.add(
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 10),
        child: pw.Text(
          note.heading.trim(),
          style: const pw.TextStyle(fontSize: 26),
        ),
      ),
    );
  }

  for (var bi = 0; bi < note.blocks.length; bi++) {
    final b = note.blocks[bi];
    final isLast = bi == note.blocks.length - 1;
    switch (b.type) {
      case 'text':
        if (b.isBlankText) break;
        final base = switch (b.style) {
          1 => 22.0,
          2 => 18.0,
          _ => 13.0,
        };
        final size = base * const [0.88, 1.0, 1.25][b.size.clamp(0, 2)];
        final tc = textColors[b.tcolor.clamp(0, 5)];
        final text = pw.Text(
          b.text,
          style: pw.TextStyle(
            fontSize: size,
            lineSpacing: 3,
            color: tc == null ? PdfColors.black : PdfColor.fromInt(tc),
          ),
        );
        children.add(
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            child: b.style == 4
                ? pw.Container(
                    padding: const pw.EdgeInsets.only(left: 10),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        left: pw.BorderSide(
                          color: PdfColors.blueGrey,
                          width: 2.5,
                        ),
                      ),
                    ),
                    child: text,
                  )
                : text,
          ),
        );
      case 'todo':
        for (final it in b.items) {
          if (it.text.trim().isEmpty) continue;
          children.add(
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 2),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Container(
                    width: 11,
                    height: 11,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey700),
                      color: it.done ? PdfColors.green600 : null,
                    ),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Expanded(
                    child: pw.Text(
                      it.text,
                      style: pw.TextStyle(
                        fontSize: 13,
                        color: it.done ? PdfColors.grey600 : PdfColors.black,
                        decoration: it.done
                            ? pw.TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      case 'image':
        final bytes = NotesStore.instance.imageBytes(b.imageId);
        final dim = await InkImageCache.instance.load(b.imageId);
        if (bytes == null || dim == null) break;
        final w = 480.0;
        final h = (w * dim.height / dim.width).clamp(40.0, 680.0);
        children.add(
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 6),
            child: pw.Center(
              child: pw.SizedBox(
                width: w,
                height: h,
                child: pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.contain),
              ),
            ),
          ),
        );
      case 'draw':
        if (b.drawEmpty) break;
        for (final im in b.images) {
          await InkImageCache.instance.load(im.imageId);
        }
        for (var page = 0; page < b.pages; page++) {
          final png = await _renderPage(b, page);
          final wpt = (680 * 400 / b.pageH).clamp(100.0, 500.0);
          final hpt = wpt * b.pageH / 400;
          children.add(pw.NewPage());
          children.add(
            pw.Center(
              child: pw.SizedBox(
                width: wpt,
                height: hpt,
                child: pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.contain),
              ),
            ),
          );
        }
        if (!isLast) children.add(pw.NewPage());
    }
  }

  if (children.isEmpty) {
    children.add(pw.Text('(Boş not)'));
  }

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (_) => children,
    ),
  );
  return doc.save();
}

/// Bir çizim sayfasını (kâğıt, resimler, çizgiler, yazılar) PNG'ye çevirir.
Future<Uint8List> _renderPage(NoteBlock b, int page) async {
  const scale = 2.0;
  final w = 400 * scale;
  final h = b.pageH * scale;
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec, Rect.fromLTWH(0, 0, w, h));
  canvas.clipRect(Rect.fromLTWH(0, 0, w, h));
  canvas.translate(0, -page * h);
  InkPainter(
    b.strokes,
    b.texts,
    scale,
    b.paper,
    images: b.images,
  ).paint(canvas, Size(w, h * b.pages));
  final img = await rec.endRecording().toImage(w.round(), h.round());
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}
