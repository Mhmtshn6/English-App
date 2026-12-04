import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../logic/companion.dart';

/// "Serin tehlikede" hatırlatmaları. Bugün çalışılmadıysa akşam bildirim gelir.
/// Uygulama birkaç gün açılmasa bile çalışsın diye 3 gün ilerisi planlanır.
class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'streak_reminder',
      'Seri hatırlatıcı',
      channelDescription: 'Günlük serin tehlikedeyken hatırlatır',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_stat_word',
    ),
    iOS: DarwinNotificationDetails(),
  );

  static Future<void> init() async {
    if (!supported || _ready) return;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_word'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('reminders init: $e');
    }
  }

  static Future<bool> requestPermission() async {
    if (!supported) return false;
    await init();
    try {
      final a = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (a != null) return await a.requestNotificationsPermission() ?? false;
      final i = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (i != null) {
        return await i.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
    } catch (e) {
      debugPrint('reminders permission: $e');
    }
    return false;
  }

  /// Bildirim saatlerini hesaplar (test edilebilir saf fonksiyon).
  static List<({int id, DateTime at, bool lastCall})> plan({
    required DateTime now,
    required bool studiedToday,
    required int hour,
    required int minute,
    required int streak,
  }) {
    final out = <({int id, DateTime at, bool lastCall})>[];
    final today = DateTime(now.year, now.month, now.day);
    for (var i = 0; i < 3; i++) {
      final day = today.add(Duration(days: i));
      if (i == 0 && studiedToday) continue;
      final at = DateTime(day.year, day.month, day.day, hour, minute);
      if (at.isAfter(now)) out.add((id: 100 + i, at: at, lastCall: false));
    }
    // Seri varsa ve bugün çalışılmadıysa gece son bir uyarı.
    if (!studiedToday && streak > 0) {
      final last = DateTime(today.year, today.month, today.day, 22, 30);
      final main = DateTime(today.year, today.month, today.day, hour, minute);
      if (last.isAfter(now) && last.isAfter(main)) {
        out.add((id: 110, at: last, lastCall: true));
      }
    }
    return out;
  }

  /// Bubu'nun ağzından bildirim metni. [dayOffset] 0 = bugün, 1 = yarın...
  static ({String title, String body}) message({
    required int dayOffset,
    required bool lastCall,
    required int streak,
    required bool studiedToday,
    required int missedBeforeToday,
  }) {
    if (lastCall) {
      return (
        title: '👻 Son şans! Gece yarısına az kaldı',
        body: '$streak günlük serimiz için 1 kelime yeter. Beni üzme!',
      );
    }
    // O gün geldiğinde kaç gündür hiç çalışılmamış olacak.
    final missed = studiedToday ? dayOffset - 1 : missedBeforeToday + dayOffset;
    if (missed <= 0) {
      return dayOffset == 0 && streak > 0
          ? (
              title: '👻 $ghostName: $streak günlük serimiz tehlikede!',
              body: 'Bugün henüz bakmadın. Tek bir kelime serimizi kurtarır.',
            )
          : (
              title: '👻 $ghostName seni bekliyor',
              body: 'Bugünün görevi hazır: 5 kelime, evimize 5 çini. Birlikte yapalım mı?',
            );
    }
    if (missed == 1) {
      return (
        title: '👻 $ghostName biraz soldu',
        body: 'Dün hiç uğramadın... Bir kelimeyle rengim geri gelir.',
      );
    }
    return (
      title: '👻 $ghostName kayboluyor...',
      body: '$missed gündür yoksun, seni özledim. Bir kelimeye ne dersin?',
    );
  }

  static Future<void> reschedule({
    required bool enabled,
    required bool studiedToday,
    required int streak,
    required int hour,
    required int minute,
    int missedBeforeToday = 0,
  }) async {
    if (!supported) return;
    await init();
    if (!_ready) return;
    try {
      for (final id in [100, 101, 102, 110]) {
        await _plugin.cancel(id: id);
      }
      if (!enabled) return;
      final items = plan(
        now: DateTime.now(),
        studiedToday: studiedToday,
        hour: hour,
        minute: minute,
        streak: streak,
      );
      for (final it in items) {
        final m = message(
          dayOffset: it.lastCall ? 0 : it.id - 100,
          lastCall: it.lastCall,
          streak: streak,
          studiedToday: studiedToday,
          missedBeforeToday: missedBeforeToday,
        );
        final title = m.title;
        final body = m.body;
        await _plugin.zonedSchedule(
          id: it.id,
          scheduledDate: tz.TZDateTime.from(it.at, tz.UTC),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: title,
          body: body,
        );
      }
    } catch (e) {
      debugPrint('reminders schedule: $e');
    }
  }
}
