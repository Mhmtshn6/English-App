import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class RoomException implements Exception {
  final String message;
  const RoomException(this.message);
  @override
  String toString() => message;
}

class RoomState {
  final bool joined, closed;
  final int seed, idle;
  final List<String> words;
  final List<(int, String)> moves;
  final String typing;
  const RoomState({
    this.joined = false,
    this.closed = false,
    this.seed = 0,
    this.idle = 0,
    this.words = const [],
    this.moves = const [],
    this.typing = '',
  });

  factory RoomState.fromJson(Map<String, dynamic> j) => RoomState(
    joined: j['joined'] == true,
    closed: j['closed'] == true,
    seed: (j['seed'] ?? 0) as int,
    idle: (j['idle'] ?? 0) as int,
    words: [for (final w in (j['words'] as List? ?? [])) w as String],
    moves: [
      for (final m in (j['moves'] as List? ?? []))
        ((m as Map)['p'] as int, m['m'] as String),
    ],
    typing: (j['typing'] ?? '') as String,
  );
}

/// Oda sunucusuyla konuşur (server/BiBakOda).
class RoomClient {
  final String code, token;
  final int player;
  final http.Client _http;
  final String base;
  RoomClient(
    this.code,
    this.token,
    this.player, {
    http.Client? client,
    this.base = roomUrl,
  }) : _http = client ?? http.Client();

  static const _wait = Duration(seconds: 8);
  static const _offline = 'Sunucuya ulaşılamadı. İnternetini kontrol et.';

  static Future<RoomClient> _enter(
    String path,
    Object body, {
    http.Client? client,
    String base = roomUrl,
  }) async {
    final c = client ?? http.Client();
    final http.Response r;
    try {
      r = await c
          .post(
            Uri.parse('$base$path'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_wait);
    } catch (_) {
      throw const RoomException(_offline);
    }
    if (r.statusCode != 200) {
      throw RoomException(switch (r.statusCode) {
        404 => 'Böyle bir oda yok.',
        409 => 'Oda dolu.',
        429 => 'Çok sık denedin. Bir dakika bekle.',
        _ => 'Oda açılamadı (${r.statusCode}).',
      });
    }
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    return RoomClient(
      j['code'] as String,
      j['token'] as String,
      j['player'] as int,
      client: c,
      base: base,
    );
  }

  static Future<RoomClient> create(
    int seed,
    List<String> words, {
    http.Client? client,
    String base = roomUrl,
  }) => _enter(
    '/oda',
    {'seed': seed, 'words': words},
    client: client,
    base: base,
  );

  static Future<RoomClient> join(
    String code, {
    http.Client? client,
    String base = roomUrl,
  }) => _enter('/oda/$code/katil', {}, client: client, base: base);

  Uri _uri(String path) => Uri.parse('$base/oda/$code$path');

  Future<http.Response> _post(String path, Map<String, Object> body) => _http
      .post(
        _uri(path),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({'token': token, ...body}),
      )
      .timeout(_wait);

  /// Oda silinmişse kapalı sayılır; geçici ağ hatasında null döner.
  Future<RoomState?> state() async {
    try {
      final r = await _http.get(_uri('?token=$token')).timeout(_wait);
      if (r.statusCode == 404) return const RoomState(closed: true);
      if (r.statusCode != 200) return null;
      return RoomState.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// [seq]: bildiğim hamle sayısı. Sunucu daha ilerideyse (409) hamle
  /// reddedilir ve güncel durum döner.
  Future<RoomState?> send(int seq, String move) async {
    try {
      final r = await _post('/hamle', {'seq': seq, 'move': move});
      if (r.statusCode != 200 && r.statusCode != 409) return null;
      return RoomState.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> type(String text) async {
    try {
      await _post('/yaz', {'text': text});
    } catch (_) {}
  }

  Future<void> leave() async {
    try {
      await _post('/cik', {});
    } catch (_) {}
  }
}
