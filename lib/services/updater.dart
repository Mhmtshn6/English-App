import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import 'online.dart';

/// Siteden kurulan Android APK'sı için güncelleme denetimi.
///
/// Sitede `packs/app.json` durur: `{"build": 2, "version": "1.0.1",
/// "notes": "...", "apk": "../kelime-kilidi-apk.bin"}`. Sitedeki derleme
/// numarası telefondakinden büyükse yeni APK indirilir ve Android'in kurulum
/// ekranı açılır. Play Store sürümünde (`--dart-define=PLAY_STORE=true`)
/// kapalıdır; mağaza dışından güncelleme orada yasak.
class UpdateInfo {
  final int build;
  final String version;
  final String notes;
  final Uri apk;
  const UpdateInfo(this.build, this.version, this.notes, this.apk);

  static UpdateInfo? parse(Map<String, dynamic> j, Uri base) {
    final b = j['build'];
    if (b is! int) return null;
    return UpdateInfo(
      b,
      (j['version'] ?? '') as String,
      (j['notes'] ?? '') as String,
      base.resolve((j['apk'] ?? '../kelime-kilidi-apk.bin') as String),
    );
  }
}

class InstalledApp {
  final int build;
  final String version;
  const InstalledApp(this.build, this.version);
}

class Updater {
  static const _ch = MethodChannel('kelime_kilidi/lock');
  static const _playStore = bool.fromEnvironment('PLAY_STORE');
  static const infoUrl = '${siteUrl}packs/app.json';

  /// Yalnızca siteden kurulan Android sürümünde.
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android && !_playStore;

  static InstalledApp? _installed;

  static Future<InstalledApp?> installed() async {
    if (!supported) return null;
    if (_installed != null) return _installed;
    try {
      final m = await _ch.invokeMapMethod<String, dynamic>('appInfo');
      if (m == null) return null;
      return _installed = InstalledApp(
        (m['build'] as num).toInt(),
        (m['name'] ?? '') as String,
      );
    } catch (_) {
      return null;
    }
  }

  /// Yeni sürüm varsa bilgisini, yoksa null döner. İnternet yoksa hata fırlatır.
  static Future<UpdateInfo?> check() async {
    final me = await installed();
    if (me == null) return null;
    final j = await Online.fetchJson(
      '$infoUrl?t=${DateTime.now().millisecondsSinceEpoch}',
    );
    final u = UpdateInfo.parse(j, Uri.parse(infoUrl));
    if (u == null || u.build <= me.build) return null;
    return u;
  }

  /// APK'yı indirir; [progress] 0..1 arası ilerleme verir. Dosya yolunu döner.
  static Future<String> download(
    UpdateInfo u,
    void Function(double) progress,
  ) async {
    final dir = await _ch.invokeMethod<String>('updateDir');
    final f = File('$dir/bibak-${u.build}.apk');
    final client = http.Client();
    try {
      final r = await client.send(http.Request('GET', u.apk));
      if (r.statusCode != 200) {
        throw Exception('Sunucu ${r.statusCode} döndürdü');
      }
      final total = r.contentLength ?? 0;
      var got = 0;
      final sink = f.openWrite();
      await for (final chunk in r.stream) {
        sink.add(chunk);
        got += chunk.length;
        if (total > 0) progress(got / total);
      }
      await sink.close();
      // Yarım kalan ya da hata sayfası inen dosyayı kurmaya çalışma.
      if (got < 1000000 || (total > 0 && got != total)) {
        throw Exception('İndirme yarım kaldı');
      }
      return f.path;
    } finally {
      client.close();
    }
  }

  /// Kurulum ekranını açar. İlk seferde Android "bilinmeyen uygulamaları
  /// yükle" iznini ister; o zaman `false` döner, izin verip tekrar denenir.
  static Future<bool> install(String path) async {
    final r = await _ch.invokeMethod<String>('installApk', path);
    return r == 'ok';
  }
}
