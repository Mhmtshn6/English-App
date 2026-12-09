import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../logic/companion.dart';

/// Haftalık Bubu raporunun verisi (son 7 gün).
class WeekReport {
  final int answers;
  final int newWords;
  final int activeDays;
  final int streak;
  final String hardest;
  final int roomsDone;
  const WeekReport({
    required this.answers,
    required this.newWords,
    required this.activeDays,
    required this.streak,
    required this.hardest,
    required this.roomsDone,
  });
}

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
    bool cityPending = false,
  }) {
    // cityPending: bugünün şehri henüz geçilmedi (çalışılmış olsa bile hatırlat).
    final out = <({int id, DateTime at, bool lastCall})>[];
    final today = DateTime(now.year, now.month, now.day);
    for (var i = 0; i < 3; i++) {
      final day = today.add(Duration(days: i));
      if (i == 0 && studiedToday && !cityPending) continue;
      final at = DateTime(day.year, day.month, day.day, hour, minute);
      if (at.isAfter(now)) out.add((id: 100 + i, at: at, lastCall: false));
    }
    // Seri varsa ve bugün çalışılmadıysa gece son bir uyarı.
    if ((!studiedToday || cityPending) && streak > 0) {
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
    String? city,
  }) {
    if (lastCall) {
      return (
        title: '👻 Son şans! Gece yarısına az kaldı',
        body: city == null
            ? '$streak günlük serimiz için 1 kelime yeter. Beni üzme!'
            : '$streak günlük serimiz için 1 kelime yeter. $city de seni bekliyor!',
      );
    }
    // O gün geldiğinde kaç gündür hiç çalışılmamış olacak.
    final missed = studiedToday ? dayOffset - 1 : missedBeforeToday + dayOffset;
    if (missed <= 0 && city != null) {
      return (
        title: '🗺️ $city seni bekliyor',
        body: '3 soruyu bil, yeni şehri aç. Türkiye yolculuğuna devam edelim!',
      );
    }
    if (missed <= 0) {
      return dayOffset == 0 && streak > 0
          ? (
              title: '👻 $ghostName: $streak günlük serimiz tehlikede!',
              body: 'Bugün henüz bakmadın. Tek bir kelime serimizi kurtarır.',
            )
          : (
              title: '👻 $ghostName seni bekliyor',
              body: 'Bugünün görevi hazır: 3 kelime, 2 cümle. Birlikte yapalım mı?',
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

  static const _weeklyDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'weekly_report',
      'Haftalık rapor',
      channelDescription: 'Pazar akşamı Bubu haftanı özetler',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: 'ic_stat_word',
      styleInformation: BigTextStyleInformation(''),
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const _weeklyId = 120;

  /// Sıradaki pazar 19:00 (pazar 19:00 geçtiyse bir sonraki hafta).
  static DateTime nextWeekly(DateTime now) {
    var d = DateTime(now.year, now.month, now.day, 19);
    final add = (DateTime.sunday - now.weekday) % 7;
    d = d.add(Duration(days: add));
    if (!d.isAfter(now)) d = d.add(const Duration(days: 7));
    return d;
  }

  /// Bubu'nun ağzından haftalık özet.
  static ({String title, String body}) weeklyMessage(WeekReport r) {
    if (r.answers == 0) {
      return (
        title: "👻 $ghostName'nun haftalık raporu",
        body:
            'Bu hafta pek görüşemedik... Seni özledim. '
            'Yeni haftaya bir kelimeyle başlayalım mı?',
      );
    }
    final parts = <String>[
      'Bu hafta ${r.answers} cevap verdin',
      if (r.newWords > 0) '${r.newWords} yeni kelime gördün',
      '${r.activeDays} gün uğradın',
    ];
    final extra = <String>[
      if (r.streak > 1) 'Serimiz ${r.streak} gün.',
      if (r.hardest.isNotEmpty) 'En çok zorlandığın: ${r.hardest}.',
    ];
    final cheer = r.activeDays >= 6
        ? 'Harika bir haftaydı!'
        : r.activeDays >= 3
        ? 'Güzel gidiyoruz!'
        : 'Gelecek hafta daha sık görüşelim mi?';
    return (
      title: "👻 $ghostName'nun haftalık raporu: $cheer",
      body: '${parts.join(', ')}. ${extra.join(' ')}'.trim(),
    );
  }

  /// Haftalık raporu planlar (hatırlatıcılar kapalıysa iptal eder).
  static Future<void> scheduleWeekly({
    required bool enabled,
    required WeekReport report,
  }) async {
    if (!supported) return;
    await init();
    if (!_ready) return;
    try {
      await _plugin.cancel(id: _weeklyId);
      if (!enabled) return;
      final m = weeklyMessage(report);
      await _plugin.zonedSchedule(
        id: _weeklyId,
        scheduledDate: tz.TZDateTime.from(nextWeekly(DateTime.now()), tz.UTC),
        notificationDetails: _weeklyDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: m.title,
        body: m.body,
      );
    } catch (e) {
      debugPrint('weekly schedule: $e');
    }
  }

  static Future<void> reschedule({
    required bool enabled,
    required bool studiedToday,
    required int streak,
    required int hour,
    required int minute,
    int missedBeforeToday = 0,
    bool cityPending = false,
    String? Function(int dayOffset)? cityFor,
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
        cityPending: cityPending,
      );
      for (final it in items) {
        final m = message(
          dayOffset: it.lastCall ? 0 : it.id - 100,
          lastCall: it.lastCall,
          streak: streak,
          studiedToday: studiedToday,
          missedBeforeToday: missedBeforeToday,
          city: cityFor?.call(it.lastCall ? 0 : it.id - 100),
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
