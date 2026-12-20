import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/recorded_speech.dart';
import 'pronunciation.dart';

/// İngilizce telaffuz.
///
/// Tek kelimelerde (internet açıksa) önce Wiktionary'deki gerçek insan sesi
/// kaydı çalınır; cümleler, ifadeler ve her türlü hata durumunda cihazın
/// ses motoru (TTS) kullanılır. Dilbilgisi cümlelerinin hazır doğal ses
/// kaydı uygulamanın içindedir (bkz. tool/speech_make.py). TTS'te Android'de Google motoru ve en doğal
/// İngilizce ses seçilir.
class Speech {
  static final FlutterTts _tts = FlutterTts();
  static AudioPlayer? _player;
  static SharedPreferences? _prefs;

  static const _kAccent = 'speech_accent';
  static const _kSlow = 'speech_slow';
  static const _kRec = 'speech_recordings';
  static const _kVoice = 'speech_voice';
  static const googleEngine = 'com.google.android.tts';

  static String _accent = 'us';
  static bool _slow = false;
  static bool _useRecordings = true;
  static String? _voiceName;

  static bool _engineChecked = false;
  static bool _configured = false;
  static bool _lastOnline = true;
  static List<Map<String, String>>? _allVoices;
  static int _gen = 0;

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // ---------------------------------------------------------------- ayarlar

  static Future<void> init(SharedPreferences prefs) async {
    _prefs = prefs;
    _accent = prefs.getString(_kAccent) == 'uk' ? 'uk' : 'us';
    _slow = prefs.getBool(_kSlow) ?? false;
    _useRecordings = prefs.getBool(_kRec) ?? true;
    _voiceName = prefs.getString(_kVoice);
    _configured = false;
  }

  static Future<SharedPreferences?> _ensurePrefs() async {
    if (_prefs != null) return _prefs;
    try {
      await init(await SharedPreferences.getInstance());
    } catch (e) {
      debugPrint('speech prefs: $e');
    }
    return _prefs;
  }

  /// 'us' veya 'uk'.
  static String get accent => _accent;
  static set accent(String v) {
    final a = v == 'uk' ? 'uk' : 'us';
    if (a == _accent) return;
    _accent = a;
    // Seçili ses diğer aksana aitse otomatiğe dön.
    _voiceName = null;
    _prefs?.remove(_kVoice);
    _prefs?.setString(_kAccent, a);
    _configured = false;
  }

  static bool get slow => _slow;
  static set slow(bool v) {
    _slow = v;
    _prefs?.setBool(_kSlow, v);
    _configured = false;
  }

  static bool get useRecordings => _useRecordings;
  static set useRecordings(bool v) {
    _useRecordings = v;
    _prefs?.setBool(_kRec, v);
  }

  /// Kullanıcının seçtiği ses adı; null = otomatik (en iyi ses).
  static String? get voiceName => _voiceName;
  static set voiceName(String? v) {
    _voiceName = (v == null || v.isEmpty) ? null : v;
    if (_voiceName == null) {
      _prefs?.remove(_kVoice);
    } else {
      _prefs?.setString(_kVoice, _voiceName!);
    }
    _configured = false;
  }

  static String get _localeTag => _accent == 'uk' ? 'en-GB' : 'en-US';

  // ------------------------------------------------------------- konuşma

  /// Tek kelimede (ve [online] açıksa) önce gerçek kayıt, olmazsa TTS.
  static Future<void> say(String text, {bool online = true}) async {
    _lastOnline = online;
    final t = text.trim();
    if (t.isEmpty) return;
    final gen = ++_gen;
    await _stopAll();
    final prefs = await _ensurePrefs();
    // Hazır kaydı olan cümleler (dilbilgisi) uygulamanın içinden çalınır.
    final recorded = recordedSpeech[t];
    if (recorded != null) {
      final ok = await _play(
        AssetSource('speech/$_accent/$recorded.mp3'),
        gen,
        rate: _slow ? 0.8 : 1,
      );
      if (ok || gen != _gen) return;
    }
    if (online && _useRecordings && Pronunciation.isSingleWord(t)) {
      try {
        final url = await Pronunciation.urlFor(t, _accent, prefs: prefs);
        if (gen != _gen) return; // bu arada başka bir şey çalındı
        if (url != null && await _playUrl(url, gen)) return;
      } catch (e) {
        debugPrint('recording: $e');
      }
      if (gen != _gen) return;
    }
    await _speakTts(t);
  }

  /// Her zaman cihazın ses motoruyla konuşur.
  static Future<void> sayTts(String text) async {
    final t = text.trim();
    if (t.isEmpty) return;
    ++_gen;
    await _stopAll();
    await _ensurePrefs();
    await _speakTts(t);
  }

  static Future<void> stop() async {
    ++_gen;
    await _stopAll();
  }

  static Future<void> _stopAll() async {
    try {
      await _player?.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
  }

  static Future<bool> _playUrl(String url, int gen) =>
      _play(UrlSource(url, mimeType: 'audio/mpeg'), gen);

  static Future<bool> _play(Source source, int gen, {double rate = 1}) async {
    try {
      final p = _player ??= AudioPlayer();
      await p.setReleaseMode(ReleaseMode.stop);
      await p.play(source).timeout(const Duration(seconds: 8));
      await p.setPlaybackRate(rate);
      if (gen != _gen) {
        await p.stop();
      }
      return true;
    } catch (e) {
      debugPrint('play $source: $e');
      try {
        await _player?.stop();
      } catch (_) {}
      return false;
    }
  }

  static Future<void> _speakTts(String text) async {
    try {
      await _configure();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('tts: $e');
    }
  }

  // -------------------------------------------------------- TTS ayarları

  static Future<void> _ensureEngine() async {
    if (_engineChecked) return;
    _engineChecked = true;
    if (!_isAndroid) return;
    try {
      final engines = await _tts.getEngines;
      final list = engines is List ? engines.map((e) => '$e').toList() : [];
      if (list.contains(googleEngine)) {
        final current = await _tts.getDefaultEngine;
        if (current != googleEngine) {
          await _tts.setEngine(googleEngine);
          _allVoices = null;
        }
      }
    } catch (e) {
      debugPrint('tts engine: $e');
    }
  }

  static Future<List<Map<String, String>>> _voices() async {
    if (_allVoices != null && _allVoices!.isNotEmpty) return _allVoices!;
    await _ensureEngine();
    try {
      final raw = await _tts.getVoices;
      final out = <Map<String, String>>[];
      if (raw is List) {
        for (final v in raw) {
          if (v is Map) {
            out.add(v.map((k, val) => MapEntry('$k', '${val ?? ''}')));
          }
        }
      }
      _allVoices = out;
      return out;
    } catch (e) {
      debugPrint('tts voices: $e');
      return const [];
    }
  }

  static Future<void> _configure() async {
    if (_configured) return;
    await _ensureEngine();
    try {
      await _tts.setLanguage(_localeTag);
    } catch (_) {}
    final ranked = rankVoices(
      await _voices(),
      accent: _accent,
      online: _lastOnline,
    );
    Map<String, String>? chosen;
    if (_voiceName != null) {
      for (final v in ranked) {
        if (v['name'] == _voiceName) chosen = v;
      }
    }
    chosen ??= ranked.isEmpty ? null : ranked.first;
    if (chosen != null) {
      try {
        await _tts.setVoice({
          'name': chosen['name'] ?? '',
          'locale': chosen['locale'] ?? _localeTag,
        });
      } catch (e) {
        debugPrint('setVoice: $e');
      }
    }
    try {
      await _tts.setSpeechRate(rateFor(slow: _slow, web: kIsWeb));
      await _tts.setPitch(1.0);
    } catch (_) {}
    // Web'de sesler geç yüklenir; liste boşsa bir sonraki seferde tekrar dene.
    _configured = ranked.isNotEmpty || !kIsWeb;
  }

  /// Sıralı İngilizce ses listesi (en iyi önce). Her öğe en az
  /// `name` ve `locale` içerir.
  static Future<List<Map<String, String>>> englishVoices() async {
    await _ensurePrefs();
    _allVoices = null; // kullanıcı yeni ses paketi indirmiş olabilir
    return rankVoices(await _voices(), accent: _accent, online: _lastOnline);
  }

  /// Cihazda kullanılabilir İngilizce ses var mı?
  static Future<bool> get hasEnglishVoice async {
    try {
      _allVoices = null;
      final all = await _voices();
      if (all.any((v) => isEnglish(v['locale'] ?? ''))) return true;
      if (kIsWeb) return false;
      final ok = await _tts.isLanguageAvailable('en-US');
      return ok == true || ok == 1;
    } catch (_) {
      return false;
    }
  }

  /// Belirli bir sesle deneme cümlesi okur (ses seçici için).
  static Future<void> preview(
    String voiceName,
    String locale, [
    String text = 'This is how I sound.',
  ]) async {
    ++_gen;
    await _stopAll();
    await _ensurePrefs();
    try {
      await _configure();
      await _tts.setVoice({'name': voiceName, 'locale': locale});
      _configured = false; // sonraki konuşmada seçili sese dön
      await _tts.speak(text);
    } catch (e) {
      debugPrint('preview: $e');
    }
  }

  // ------------------------------------------------- saf (test edilebilir)

  @visibleForTesting
  static double rateFor({required bool slow, required bool web}) =>
      web ? (slow ? 0.7 : 0.9) : (slow ? 0.32 : 0.45);

  static String _normLocale(String l) => l.replaceAll('_', '-').toLowerCase();

  @visibleForTesting
  static bool isEnglish(String locale) {
    final l = _normLocale(locale);
    return l == 'en' || l.startsWith('en-');
  }

  /// İnternet gerektiren (bulut) ses mi?
  static bool isNetworkVoice(Map<String, String> v) {
    if (v['network_required'] == '1') return true;
    final n = (v['name'] ?? '').toLowerCase();
    return n.contains('network') || n.contains('online');
  }

  /// Bir sesin kalite puanı (yüksek = daha doğal).
  @visibleForTesting
  static int voiceScore(Map<String, String> v, {required bool online}) {
    final name = (v['name'] ?? '').toLowerCase();
    final locale = _normLocale(v['locale'] ?? '');
    var s = 0;
    // Türkçe ses İngilizce okumasın.
    if (locale.startsWith('tr') ||
        name.contains('turk') ||
        name.contains('tr-tr') ||
        name.contains('tr_tr')) {
      s -= 1000;
    }
    const good = [
      'network', 'natural', 'neural', 'enhanced', 'premium', 'online', //
      'google',
    ];
    if (good.any(name.contains)) s += 20;
    switch ((v['quality'] ?? '').toLowerCase()) {
      case 'very high':
      case 'premium':
        s += 30;
      case 'high':
      case 'enhanced':
        s += 20;
      case 'normal':
      case 'default':
        s += 5;
      case 'low':
      case 'very low':
        s -= 10;
    }
    if (name.contains('legacy') || name.contains('compact')) s -= 5;
    if (!online && isNetworkVoice(v)) s -= 100;
    return s;
  }

  /// İngilizce sesleri süzer ve sıralar. Aksana (en-US / en-GB) uyanlar
  /// tutulur; hiç yoksa diğer İngilizce sesler kullanılır.
  @visibleForTesting
  static List<Map<String, String>> rankVoices(
    List<Map<String, String>> voices, {
    required String accent,
    required bool online,
  }) {
    final want = accent == 'uk' ? 'en-gb' : 'en-us';
    final english = voices
        .where((v) => (v['name'] ?? '').isNotEmpty)
        .where((v) => isEnglish(v['locale'] ?? ''))
        .toList();
    var pool = english
        .where((v) => _normLocale(v['locale'] ?? '') == want)
        .toList();
    if (pool.isEmpty) pool = english;
    final idx = {for (var i = 0; i < pool.length; i++) pool[i]: i};
    pool.sort((a, b) {
      final d = voiceScore(b, online: online) - voiceScore(a, online: online);
      if (d != 0) return d;
      // Çevrimdışıyken yerel sesler önce (puanlar eşitse de).
      if (!online) {
        final na = isNetworkVoice(a) ? 1 : 0, nb = isNetworkVoice(b) ? 1 : 0;
        if (na != nb) return na - nb;
      }
      return idx[a]! - idx[b]!;
    });
    return pool;
  }
}
