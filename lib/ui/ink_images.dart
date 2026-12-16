import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../services/notes_store.dart';

/// Çizim sayfalarındaki resimlerin çözülmüş (ui.Image) hâlleri. Çözülünce
/// dinleyenler haberdar olur, çizim yeniden boyanır.
class InkImageCache extends ChangeNotifier {
  InkImageCache._();
  static final instance = InkImageCache._();

  final Map<String, ui.Image> _m = {};
  final Set<String> _loading = {};

  ui.Image? peek(String id) {
    final i = _m[id];
    if (i == null && !_loading.contains(id)) unawaited(load(id));
    return i;
  }

  Future<ui.Image?> load(String id) async {
    final have = _m[id];
    if (have != null) return have;
    _loading.add(id);
    try {
      final bytes = NotesStore.instance.imageBytes(id);
      if (bytes == null) return null;
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      _m[id] = frame.image;
      notifyListeners();
      return frame.image;
    } catch (_) {
      return null;
    } finally {
      _loading.remove(id);
    }
  }
}
