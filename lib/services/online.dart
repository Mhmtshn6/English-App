import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// İnternetten ek bilgi: İngilizce sözlük (dictionaryapi.dev) ve otomatik çeviri (MyMemory).
/// İkisi de ücretsiz, anahtar gerektirmez. İnternet yoksa sessizce null döner.
class DictSense {
  final String pos;
  final String definition;
  final String? example;
  const DictSense(this.pos, this.definition, this.example);
}

class DictEntry {
  final String word;
  final String? phonetic;
  final List<DictSense> senses;
  final List<String> synonyms;
  final List<String> antonyms;
  const DictEntry(
    this.word,
    this.phonetic,
    this.senses,
    this.synonyms,
    this.antonyms,
  );
}

class ExampleSentence {
  final String en;
  final String tr;
  const ExampleSentence(this.en, this.tr);
}

class Online {
  static const _timeout = Duration(seconds: 10);
  static final Map<String, DictEntry?> _dictCache = {};

  static DictEntry? parseDictionary(String body) {
    final list = jsonDecode(body);
    if (list is! List || list.isEmpty) return null;
    String? phonetic;
    final senses = <DictSense>[];
    final syn = <String>{}, ant = <String>{};
    for (final e in list.cast<Map<String, dynamic>>()) {
      phonetic ??= e['phonetic'] as String?;
      for (final p in (e['phonetics'] as List? ?? []).cast<Map>()) {
        final t = p['text'] as String?;
        if (phonetic == null && t != null && t.isNotEmpty) phonetic = t;
      }
      for (final m
          in (e['meanings'] as List? ?? []).cast<Map<String, dynamic>>()) {
        final pos = (m['partOfSpeech'] ?? '') as String;
        syn.addAll((m['synonyms'] as List? ?? []).cast<String>());
        ant.addAll((m['antonyms'] as List? ?? []).cast<String>());
        for (final d
            in (m['definitions'] as List? ?? []).cast<Map<String, dynamic>>()) {
          if (senses.length < 5) {
            senses.add(
              DictSense(
                pos,
                d['definition'] as String,
                d['example'] as String?,
              ),
            );
          }
          syn.addAll((d['synonyms'] as List? ?? []).cast<String>());
          ant.addAll((d['antonyms'] as List? ?? []).cast<String>());
        }
      }
    }
    return DictEntry(
      list.first['word'] as String,
      phonetic,
      senses,
      syn.take(8).toList(),
      ant.take(6).toList(),
    );
  }

  static Future<DictEntry?> lookup(String word) async {
    final w = word.trim().toLowerCase();
    if (_dictCache.containsKey(w)) return _dictCache[w];
    try {
      final r = await http
          .get(Uri.https('api.dictionaryapi.dev', '/api/v2/entries/en/$w'))
          .timeout(_timeout);
      final e = r.statusCode == 200 ? parseDictionary(r.body) : null;
      _dictCache[w] = e;
      return e;
    } catch (e) {
      debugPrint('lookup: $e');
      return null;
    }
  }

  /// İngilizce -> Türkçe çeviri önerisi.
  static Future<String?> translate(
    String text, {
    String from = 'en',
    String to = 'tr',
  }) async {
    final q = text.trim();
    if (q.isEmpty) return null;
    try {
      final r = await http
          .get(
            Uri.https('api.mymemory.translated.net', '/get', {
              'q': q,
              'langpair': '$from|$to',
            }),
          )
          .timeout(_timeout);
      if (r.statusCode != 200) return null;
      final j = jsonDecode(r.body) as Map<String, dynamic>;
      final t = (j['responseData']?['translatedText'] as String?)?.trim();
      if (t == null ||
          t.isEmpty ||
          t.toUpperCase().contains('MYMEMORY WARNING')) {
        return null;
      }
      return t;
    } catch (e) {
      debugPrint('translate: $e');
      return null;
    }
  }

  static final Map<String, List<ExampleSentence>> _exCache = {};

  /// Tatoeba'dan gerçek İngilizce cümleler + Türkçe çevirileri (CC BY 2.0 FR, ücretsiz, anahtarsız).
  static List<ExampleSentence> parseTatoeba(String body, {int max = 5}) {
    final j = jsonDecode(body);
    final out = <ExampleSentence>[];
    for (final s
        in ((j is Map ? j['data'] : null) as List? ?? [])
            .cast<Map<String, dynamic>>()) {
      final tr = (s['translations'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .where((t) => t['lang'] == 'tur')
          .map((t) => t['text'] as String)
          .toList();
      if (tr.isEmpty) continue;
      out.add(ExampleSentence(s['text'] as String, tr.first));
      if (out.length >= max) break;
    }
    return out;
  }

  static Future<List<ExampleSentence>> examples(String word) async {
    final w = word.trim().toLowerCase();
    if (_exCache.containsKey(w)) return _exCache[w]!;
    try {
      final r = await http
          .get(
            Uri.https('api.tatoeba.org', '/unstable/sentences', {
              'lang': 'eng',
              'q': w.contains(' ') ? '"$w"' : '=$w',
              'trans:lang': 'tur',
              'showtrans': 'matching',
              'sort': 'relevance',
              'limit': '8',
            }),
          )
          .timeout(_timeout);
      final list = r.statusCode == 200
          ? parseTatoeba(utf8.decode(r.bodyBytes))
          : <ExampleSentence>[];
      _exCache[w] = list;
      return list;
    } catch (e) {
      debugPrint('examples: $e');
      return const [];
    }
  }

  /// Paket sunucusundan JSON indirir.
  static Future<Map<String, dynamic>> fetchJson(String url) async {
    final r = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) {
      throw Exception('Sunucu ${r.statusCode} döndürdü');
    }
    return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
  }
}
