import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

/// İsimsiz kullanım ölçümü: hangi ekranda ne kadar kalındı, nerede takılındı.
///
/// Cihaz, uygulamanın ürettiği rastgele bir numarayla tanınır. Ad, e-posta,
/// cihaz kimliği ve kullanıcının yazdığı hiçbir metin gönderilmez. Ayarlardan
/// kapatılınca sunucudaki kayıt da silinir.
///
/// Veriler telefonda gün gün birikir; gönderilen gün, sunucudaki aynı günün
/// yerine geçer (iki kez gönderilse de sayılar şişmez).
class Usage with WidgetsBindingObserver {
  Usage._(this._prefs, this._http, this._base, this._clock);

  static Usage? _it;
  static const _key = 'usage_v1';
  static const _keepDays = 14;

  final SharedPreferences _prefs;
  final http.Client _http;
  final String _base;
  final DateTime Function() _clock;

  Map<String, dynamic> _data = {};
  Map<String, dynamic> Function()? _info;
  String _screen = 'root';
  DateTime? _since;
  DateTime? _pausedAt;
  Timer? _timer;
  bool _sending = false;
  int _rev = 0;

  /// Yalnızca gerçek uygulamada çağrılır; testlerde ölçüm kapalı kalır.
  static Future<void> start({
    required bool enabled,
    required Map<String, dynamic> Function() info,
    http.Client? client,
    String base = roomUrl,
    DateTime Function()? clock,
  }) async {
    stop();
    final prefs = await SharedPreferences.getInstance();
    final u = Usage._(
      prefs,
      client ?? http.Client(),
      base,
      clock ?? DateTime.now,
    );
    u._data = _read(prefs);
    if (!enabled) {
      // Kapalıyken internetsiz kalındıysa silme isteği şimdi yinelenir.
      if (u._data['delete'] != null) unawaited(u._delete());
      return;
    }
    _it = u;
    u._info = info;
    u._data.remove('delete');
    u._data['id'] ??= _newId();
    u._data['first'] ??= _day(u._clock());
    u._session();
    u._since = u._clock();
    WidgetsBinding.instance.addObserver(u);
    u._timer = Timer.periodic(const Duration(seconds: 60), (_) => flush());
    unawaited(Future<void>.delayed(const Duration(seconds: 5), flush));
  }

  static void stop() {
    final u = _it;
    if (u == null) return;
    u._timer?.cancel();
    WidgetsBinding.instance.removeObserver(u);
    _it = null;
  }

  /// Ayarlardaki düğme. Kapatınca telefondaki ve sunucudaki kayıt silinir.
  static Future<void> setEnabled(
    bool on, {
    required Map<String, dynamic> Function() info,
  }) async {
    if (on) {
      if (_it == null) await start(enabled: true, info: info);
      return;
    }
    final u = _it;
    if (u == null) return;
    stop();
    final id = u._data['id'];
    u._data = {'delete': ?id};
    await u._save();
    await u._delete();
  }

  static bool get active => _it != null;

  static Map<String, dynamic> _read(SharedPreferences p) {
    try {
      return jsonDecode(p.getString(_key) ?? '{}') as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  static String _newId() {
    final r = math.Random.secure();
    return [
      for (var i = 0; i < 16; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _day(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

  Map<String, dynamic> get _days =>
      (_data['days'] ??= <String, dynamic>{}) as Map<String, dynamic>;

  Map<String, dynamic> get _today {
    final k = _day(_clock());
    final dirty = (_data['dirty'] ??= <dynamic>[]) as List;
    if (!dirty.contains(k)) dirty.add(k);
    _rev++;
    return (_days[k] ??= <String, dynamic>{
          'sessions': 0,
          'sec': <String, dynamic>{},
          'open': <String, dynamic>{},
          'ev': <String, dynamic>{},
          'hours': <String, dynamic>{},
          'trail': <dynamic>[],
          'last': '',
        })
        as Map<String, dynamic>;
  }

  static void _add(Map<String, dynamic> day, String map, String key, int n) {
    final m = day[map] as Map<String, dynamic>;
    // Sunucu sınırları: ad en çok 120 harf, bir günde en çok 600 farklı ad.
    final k = key.length > 120 ? key.substring(0, 120) : key;
    if (!m.containsKey(k) && m.length >= 500) return;
    m[k] = ((m[k] as num?)?.toInt() ?? 0) + n;
  }

  void _session() {
    final d = _today;
    d['sessions'] = (d['sessions'] as num).toInt() + 1;
    _add(d, 'hours', _two(_clock().hour), 1);
  }

  /// Açık ekranda geçen süreyi yazar.
  void _close() {
    final since = _since;
    if (since == null) return;
    final now = _clock();
    // Açık unutulan ekran ortalamayı bozmasın.
    final sec = math.min(now.difference(since).inSeconds, 900);
    _since = now;
    if (sec <= 0) return;
    final d = _today;
    _add(d, 'sec', _screen, sec);
    final trail = d['trail'] as List;
    final at = '${_two(since.hour)}:${_two(since.minute)}';
    if (trail.isNotEmpty && (trail.last as List)[1] == _screen) {
      final last = trail.last as List;
      last[2] = '${int.parse(last[2] as String) + sec}';
    } else if (trail.length < 300) {
      trail.add([at, _screen, '$sec']);
    }
  }

  /// Görünen ekran değişti.
  static void screen(String name) {
    final u = _it;
    if (u == null || name == u._screen) return;
    u._close();
    u._screen = name;
    u._since = u._clock();
    final d = u._today;
    d['last'] = name;
    _add(d, 'open', name, 1);
    unawaited(u._save());
  }

  /// Bir olay sayacını artırır. [key] yalnızca uygulamanın kendi içeriğinden
  /// oluşur; kullanıcının yazdığı metin asla verilmez.
  static void event(String key, [int n = 1]) {
    final u = _it;
    if (u == null) return;
    _add(u._today, 'ev', key, n);
    unawaited(u._save());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (_pausedAt != null) return;
      _close();
      _since = null;
      _pausedAt = _clock();
      unawaited(flush());
    } else if (state == AppLifecycleState.resumed && _pausedAt != null) {
      if (_clock().difference(_pausedAt!).inMinutes >= 5) _session();
      _pausedAt = null;
      _since = _clock();
    }
  }

  Future<void> _save() => _prefs.setString(_key, jsonEncode(_data));

  /// Değişen günleri gönderir; olmazsa sonra yeniden dener.
  static Future<void> flush() async {
    final u = _it;
    if (u == null || u._sending) return;
    u._close();
    await u._save();
    final dirty = [...(u._data['dirty'] as List? ?? const [])];
    if (dirty.isEmpty) return;
    u._sending = true;
    final rev = u._rev;
    try {
      final r = await u._http
          .post(
            Uri.parse('${u._base}/olcum'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({
              'id': u._data['id'],
              'os': kIsWeb ? 'web' : defaultTargetPlatform.name,
              'v': appVersion,
              'first': u._data['first'],
              'info': u._info?.call() ?? const {},
              'days': {
                for (final k in dirty)
                  if (u._days[k] != null) k as String: u._days[k],
              },
            }),
          )
          .timeout(const Duration(seconds: 10));
      // Gönderirken yeni bir şey yazıldıysa günler kirli kalsın.
      if (r.statusCode == 204 && rev == u._rev) {
        u._data['dirty'] = <dynamic>[];
        final keys = u._days.keys.toList()..sort();
        for (final k in keys.take(math.max(0, keys.length - _keepDays))) {
          u._days.remove(k);
        }
        await u._save();
      }
    } catch (_) {
      // İnternet yok: sonraki denemede gider.
    } finally {
      u._sending = false;
    }
  }

  Future<void> _delete() async {
    final id = _data['delete'];
    if (id == null) return;
    try {
      final r = await _http
          .post(
            Uri.parse('$_base/olcum/sil'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({'id': id}),
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 204) {
        _data = {};
        await _save();
      }
    } catch (_) {}
  }
}
