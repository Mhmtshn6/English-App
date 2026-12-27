import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kelime_kilidi/config.dart';
import 'package:kelime_kilidi/logic/grammar_world.dart';
import 'package:kelime_kilidi/services/usage.dart';
import 'package:kelime_kilidi/ui/island_game.dart';
import 'package:kelime_kilidi/ui/usage_observer.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sürüm numarası pubspec ile aynı', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('version: $appVersion+'));
  });

  test('ekran adları', () {
    final w = grammarWorlds.first;
    expect(screenName(IslandGame(w, 0)), 'island:${w.id}_1');
    expect(screenName(const SizedBox()), 'other');
  });

  test('süre ve olay birikir, gönderilir; kapatınca silme istenir', () async {
    SharedPreferences.setMockInitialValues({});
    final sent = <(String, Map<String, dynamic>)>[];
    var now = DateTime(2026, 12, 27, 14);
    final client = MockClient((r) async {
      sent.add((r.url.path, jsonDecode(r.body) as Map<String, dynamic>));
      return http.Response('', 204);
    });
    Map<String, dynamic> info() => {'learned': 3};
    await Usage.start(
      enabled: true,
      info: info,
      client: client,
      base: 'http://t',
      clock: () => now,
    );
    Usage.screen('study');
    now = now.add(const Duration(seconds: 40));
    Usage.event('ans.no');
    Usage.event('w.no:apple');
    Usage.screen('tab.home');
    await Usage.flush();
    final (path, body) = sent.single;
    expect(path, '/olcum');
    expect(body['id'], matches(RegExp(r'^[0-9a-f]{32}$')));
    final day = (body['days'] as Map)['2026-12-27'] as Map;
    expect(day['sec'], {'study': 40});
    expect(day['open'], {'study': 1, 'tab.home': 1});
    expect(day['ev'], {'ans.no': 1, 'w.no:apple': 1});
    expect(day['trail'], [
      ['14:00', 'study', '40'],
    ]);

    await Usage.setEnabled(false, info: info);
    expect(sent.last.$1, '/olcum/sil');
    expect(sent.last.$2['id'], body['id']);
    expect(Usage.active, false);
    Usage.event('ans.ok');
    expect(sent.length, 2);
  });
}
