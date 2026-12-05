import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import '../models/word.dart';

/// Kilit ekranı (Android) ve widget'lar (Android + iOS) ile köprü.
///
/// Flutter tarafı sıradaki kelimeleri `lock_queue` anahtarına yazar; native
/// taraf (kilit ekranı kartı / widget) bunları okur. Kilit ekranında verilen
/// cevaplar `lock_answers` anahtarında birikir ve uygulama açılınca işlenir.
class LockBridge {
  static const _ch = MethodChannel('kelime_kilidi/lock');
  static const iosAppGroup = 'group.com.mehmetsahin.english';
  static const iosWidgetName = 'WordWidget';
  static const androidWidget =
      'com.kelimekilit.kelime_kilidi.WordWidgetProvider';

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  static bool get lockScreenSupported => isAndroid;
  static bool get widgetSupported => isAndroid || isIOS;

  static Future<void> init() async {
    if (isIOS) {
      try {
        await HomeWidget.setAppGroupId(iosAppGroup);
      } catch (e) {
        debugPrint('setAppGroupId: $e');
      }
    }
  }

  static Future<void> pushQueue(
    List<Word> queue, {
    required int streak,
    required int todayCount,
    required int goal,
    int intervalMinutes = 0,
    int ghostVitality = 100,
    int widgetField = 0x17337C,
    int widgetAccent = 0x7FD6D6,
    Map<String, String> specialDays = const {},
    String? lastActiveDay,
  }) async {
    if (!widgetSupported) return;
    try {
      final data = jsonEncode([
        for (final w in queue)
          {
            'id': w.id,
            'en': w.en,
            'tr': w.tr,
            'pos': w.posLabel,
            'lvl': w.lvl,
            'ex': w.ex,
            'exTr': w.exTr,
          },
      ]);
      await HomeWidget.saveWidgetData<String>('lock_queue', data);
      await HomeWidget.saveWidgetData<int>('streak', streak);
      await HomeWidget.saveWidgetData<int>('today_count', todayCount);
      await HomeWidget.saveWidgetData<int>('daily_goal', goal);
      await HomeWidget.saveWidgetData<int>('widget_minutes', intervalMinutes);
      // Yeni sıra geldi: widget sıranın başındaki kelimeden başlasın.
      await HomeWidget.saveWidgetData<int>('widget_offset', 0);
      await HomeWidget.saveWidgetData<int>('ghost_vitality', ghostVitality);
      await HomeWidget.saveWidgetData<int>('widget_field', widgetField);
      await HomeWidget.saveWidgetData<int>('widget_accent', widgetAccent);
      // Önümüzdeki günlerin özel gün kıyafetleri (widget'taki Bubu giyer).
      await HomeWidget.saveWidgetData<String>(
        'special_days',
        jsonEncode(specialDays),
      );
      if (lastActiveDay != null) {
        await HomeWidget.saveWidgetData<String>(
          'last_active_day',
          lastActiveDay,
        );
      }
      await HomeWidget.updateWidget(
        iOSName: iosWidgetName,
        qualifiedAndroidName: androidWidget,
      );
      // Android: kilit ekranı bildirimindeki kelimeyi de tazele.
      if (isAndroid) await _ch.invokeMethod('refresh');
    } catch (e) {
      debugPrint('pushQueue: $e');
    }
  }

  /// Kilit ekranında verilen cevapları okur ve kuyruğu temizler.
  static Future<List<({String id, int grade, int at})>> takeAnswers() async {
    if (!widgetSupported) return const [];
    try {
      final raw = await HomeWidget.getWidgetData<String>('lock_answers');
      if (raw == null || raw.isEmpty || raw == '[]') return const [];
      await HomeWidget.saveWidgetData<String>('lock_answers', '[]');
      final list = jsonDecode(raw) as List;
      return [
        for (final e in list.cast<Map>())
          (
            id: e['id'] as String,
            grade: (e['g'] as num).toInt(),
            at: (e['t'] as num).toInt(),
          ),
      ];
    } catch (e) {
      debugPrint('takeAnswers: $e');
      return const [];
    }
  }

  /// Android kilit ekranı bildirimini açar / kapatır. Kelime yalnızca
  /// bildirimdeki Bildim / Emin değilim / Bilemedim düğmeleriyle değişir.
  static Future<void> configureLock({required bool enabled}) async {
    if (!lockScreenSupported) return;
    try {
      await _ch.invokeMethod(enabled ? 'start' : 'stop');
    } catch (e) {
      debugPrint('configureLock: $e');
    }
  }

  static Future<Map<String, bool>> permissions() async {
    if (!lockScreenSupported) return const {};
    try {
      final r = await _ch.invokeMapMethod<String, bool>('permissions');
      return r ?? const {};
    } catch (e) {
      debugPrint('permissions: $e');
      return const {};
    }
  }

  /// Telefonun "Metin okuma (TTS)" ayarlarını açar (yalnızca Android).
  static Future<void> openTtsSettings() async {
    if (!isAndroid) return;
    try {
      await _ch.invokeMethod('openTtsSettings');
    } catch (e) {
      debugPrint('openTtsSettings: $e');
    }
  }

  /// 'notifications' | 'appSettings'
  static Future<void> request(String what) async {
    if (!lockScreenSupported) return;
    try {
      await _ch.invokeMethod('request', what);
    } catch (e) {
      debugPrint('request $what: $e');
    }
  }
}
