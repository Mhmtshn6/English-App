import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Wiktionary / Wikimedia Commons'taki gerçek insan sesi kayıtları
/// (`File:En-us-<kelime>.ogg`, `En-uk-`, `En-au-`). Lisans: CC BY-SA.
///
/// Kelime başına bir kez sorgulanır; sonuç (bulunan URL'ler veya "none")
/// shared_preferences'ta `pron:<kelime>` anahtarında saklanır.
class Pronunciation {
  static const cachePrefix = 'pron:';
  static const none = 'none';
  static const lookupTimeout = Duration(seconds: 6);
  static const accents = ['us', 'uk', 'au'];

  /// Ağ hatası alınan kelimeler (bu oturumda tekrar 6 sn beklemeyelim).
  static final Set<String> _failed = {};
  static final Map<String, Future<Map<String, String>?>> _inflight = {};

  /// Bellekteki önbellek (prefs'e ek olarak).
  static final Map<String, Map<String, String>> _mem = {};

  /// Tek kelime mi (boşluk yok, harf içeriyor)?
  static bool isSingleWord(String text) {
    final t = text.trim();
    if (t.isEmpty || t.length > 40) return false;
    if (RegExp(r'\s').hasMatch(t)) return false;
    return RegExp(r"^[A-Za-z][A-Za-z'\-]*$").hasMatch(t);
  }

  /// Tercih edilen aksan önce, diğerleri sonra.
  @visibleForTesting
  static List<String> accentOrder(String preferred) {
    final p = preferred == 'uk' ? 'uk' : 'us';
    return [p, ...accents.where((a) => a != p)];
  }

  /// Aksan -> MP3 URL haritasından tercihe göre en uygununu seç.
  @visibleForTesting
  static String? pickUrl(Map<String, String> byAccent, String preferred) {
    for (final a in accentOrder(preferred)) {
      final u = byAccent[a];
      if (u != null && u.isNotEmpty) return u;
    }
    return null;
  }

  /// imageinfo URL'sinden MP3 transcode URL'si türetir:
  /// `.../wikipedia/commons/4/4c/En-us-resilient.ogg?x=1` ->
  /// `.../wikipedia/commons/transcoded/4/4c/En-us-resilient.ogg/En-us-resilient.ogg.mp3`
  @visibleForTesting
  static String? mp3FromImageInfoUrl(String url) {
    var u = url.trim();
    final q = u.indexOf('?');
    if (q >= 0) u = u.substring(0, q);
    final h = u.indexOf('#');
    if (h >= 0) u = u.substring(0, h);
    const marker = '/wikipedia/commons/';
    final i = u.indexOf(marker);
    if (i < 0) return null;
    final rest = u.substring(i + marker.length); // 4/4c/En-us-x.ogg
    if (rest.startsWith('transcoded/')) return null;
    final parts = rest.split('/');
    if (parts.length != 3 || parts[2].isEmpty) return null;
    final file = parts[2];
    return '${u.substring(0, i + marker.length)}transcoded/'
        '${parts[0]}/${parts[1]}/$file/$file.mp3';
  }

  /// `File:En-us-apple.ogg` -> 'us'
  @visibleForTesting
  static String? accentOfTitle(String title) {
    final m = RegExp(
      r'^File:En-(us|uk|au)-',
      caseSensitive: false,
    ).firstMatch(title);
    return m?.group(1)?.toLowerCase();
  }

  @visibleForTesting
  static Uri queryUri(String word) {
    final titles = <String>[];
    final variants = {word, word.toLowerCase()};
    for (final v in variants) {
      for (final a in accents) {
        titles.add('File:En-$a-$v.ogg');
      }
    }
    return Uri.parse('https://commons.wikimedia.org/w/api.php').replace(
      queryParameters: {
        'action': 'query',
        'format': 'json',
        'origin': '*',
        'prop': 'imageinfo',
        'iiprop': 'url',
        'titles': titles.join('|'),
      },
    );
  }

  /// API cevabından aksan -> MP3 URL haritası çıkarır.
  @visibleForTesting
  static Map<String, String> parseResponse(String body) {
    final out = <String, String>{};
    final j = jsonDecode(body);
    if (j is! Map) return out;
    final pages = (j['query'] as Map?)?['pages'];
    if (pages is! Map) return out;
    for (final p in pages.values) {
      if (p is! Map) continue;
      final info = p['imageinfo'];
      if (info is! List || info.isEmpty) continue;
      final url = (info.first as Map?)?['url'];
      final title = p['title'];
      if (url is! String || title is! String) continue;
      final accent = accentOfTitle(title);
      final mp3 = mp3FromImageInfoUrl(url);
      if (accent == null || mp3 == null) continue;
      out.putIfAbsent(accent, () => mp3);
    }
    return out;
  }

  static String _encode(Map<String, String> m) =>
      m.isEmpty ? none : jsonEncode(m);

  static Map<String, String>? _decode(String? s) {
    if (s == null) return null;
    if (s == none) return const {};
    try {
      return (jsonDecode(s) as Map).map(
        (k, v) => MapEntry(k as String, v as String),
      );
    } catch (_) {
      return null;
    }
  }

  /// Kelime için MP3 URL'si (tercih edilen aksan önce). Bulunamazsa veya
  /// hata olursa null döner; çağıran TTS'e düşer.
  static Future<String?> urlFor(
    String word,
    String accent, {
    SharedPreferences? prefs,
  }) async {
    final w = word.trim();
    if (!isSingleWord(w)) return null;
    final key = w.toLowerCase();
    final map = await _resolve(w, key, prefs);
    if (map == null) return null;
    return pickUrl(map, accent);
  }

  static Future<Map<String, String>?> _resolve(
    String word,
    String key,
    SharedPreferences? prefs,
  ) async {
    final mem = _mem[key];
    if (mem != null) return mem;
    final cached = _decode(prefs?.getString('$cachePrefix$key'));
    if (cached != null) {
      _mem[key] = cached;
      return cached;
    }
    if (_failed.contains(key)) return null;
    return _inflight[key] ??= _lookup(
      word,
      key,
      prefs,
    ).whenComplete(() => _inflight.remove(key));
  }

  static Future<Map<String, String>?> _lookup(
    String word,
    String key,
    SharedPreferences? prefs,
  ) async {
    try {
      final res = await http
          .get(
            queryUri(word),
            // Web'de özel başlık CORS preflight'a yol açar; yalnızca native.
            headers: kIsWeb
                ? null
                : const {
                    'Api-User-Agent': 'KelimeKilidi/1.0',
                    'User-Agent': 'KelimeKilidi/1.0',
                  },
          )
          .timeout(lookupTimeout);
      if (res.statusCode != 200) {
        _failed.add(key);
        return null;
      }
      final map = parseResponse(utf8.decode(res.bodyBytes));
      _mem[key] = map;
      await prefs?.setString('$cachePrefix$key', _encode(map));
      return map;
    } catch (e) {
      debugPrint('pronunciation $word: $e');
      _failed.add(key);
      return null;
    }
  }
}
