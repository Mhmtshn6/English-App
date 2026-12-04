import 'dart:math' as math;

import 'srs.dart';

String dayKey(DateTime t) {
  final l = t.toLocal();
  return '${l.year.toString().padLeft(4, '0')}-'
      '${l.month.toString().padLeft(2, '0')}-'
      '${l.day.toString().padLeft(2, '0')}';
}

DateTime _parseDay(String k) {
  final p = k.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

String _keyOfUtc(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

int daysBetween(String a, String b) =>
    _parseDay(b).difference(_parseDay(a)).inDays;

String shiftDay(String k, int days) =>
    _keyOfUtc(_parseDay(k).add(Duration(days: days)));

/// Bir cevap kaydedildiğinde arayüzde kutlama göstermek için olaylar.
enum StatEvent { goalMet, freezeUsed, freezeEarned, newBestStreak, levelUp }

/// Günlük seri, bilme serisi, XP ve hedef takibi.
class Stats {
  Map<String, int> activeDays;
  Set<String> frozenDays;
  Set<String> goalDays;
  Set<String> badges;
  String? lastActiveDay;
  int freezes;
  int bestStreak;
  int knowStreak;
  int bestKnowStreak;
  int xp;
  int totalAnswers;
  int totalKnow;

  static const int maxFreezes = 2;

  Stats({
    Map<String, int>? activeDays,
    Set<String>? frozenDays,
    Set<String>? goalDays,
    Set<String>? badges,
    this.lastActiveDay,
    this.freezes = 0,
    this.bestStreak = 0,
    this.knowStreak = 0,
    this.bestKnowStreak = 0,
    this.xp = 0,
    this.totalAnswers = 0,
    this.totalKnow = 0,
  }) : activeDays = activeDays ?? {},
       frozenDays = frozenDays ?? {},
       goalDays = goalDays ?? {},
       badges = badges ?? {};

  factory Stats.fromJson(Map<String, dynamic> j) => Stats(
    activeDays: (j['ad'] as Map? ?? {}).map(
      (k, v) => MapEntry(k as String, v as int),
    ),
    frozenDays: {...(j['fd'] as List? ?? []).cast<String>()},
    goalDays: {...(j['gd'] as List? ?? []).cast<String>()},
    badges: {...(j['bg'] as List? ?? []).cast<String>()},
    lastActiveDay: j['la'] as String?,
    freezes: (j['fz'] ?? 0) as int,
    bestStreak: (j['bs'] ?? 0) as int,
    knowStreak: (j['ks'] ?? 0) as int,
    bestKnowStreak: (j['bks'] ?? 0) as int,
    xp: (j['xp'] ?? 0) as int,
    totalAnswers: (j['ta'] ?? 0) as int,
    totalKnow: (j['tk'] ?? 0) as int,
  );

  Map<String, dynamic> toJson() => {
    'ad': activeDays,
    'fd': frozenDays.toList(),
    'gd': goalDays.toList(),
    'bg': badges.toList(),
    'la': lastActiveDay,
    'fz': freezes,
    'bs': bestStreak,
    'ks': knowStreak,
    'bks': bestKnowStreak,
    'xp': xp,
    'ta': totalAnswers,
    'tk': totalKnow,
  };

  // ---- Seviye ----
  static int levelForXp(int xp) => (math.sqrt(xp / 100)).floor() + 1;
  static int xpForLevel(int level) => (level - 1) * (level - 1) * 100;
  int get level => levelForXp(xp);
  double get levelProgress {
    final a = xpForLevel(level), b = xpForLevel(level + 1);
    return (xp - a) / (b - a);
  }

  int answersOn(String day) => activeDays[day] ?? 0;

  /// Günlük seri: bugünden (bugün henüz çalışılmadıysa dünden) geriye doğru
  /// kesintisiz aktif gün sayısı. Dondurulmuş günler seriyi bozmaz ama sayılmaz.
  int currentStreak(DateTime now) {
    var d = dayKey(now);
    if (!activeDays.containsKey(d) && !frozenDays.contains(d)) {
      d = shiftDay(d, -1);
    }
    var n = 0;
    while (activeDays.containsKey(d) || frozenDays.contains(d)) {
      if (activeDays.containsKey(d)) n++;
      d = shiftDay(d, -1);
    }
    return n;
  }

  /// Seri bugün çalışılmazsa bozulacak mı?
  bool streakAtRisk(DateTime now) =>
      currentStreak(now) > 0 && !activeDays.containsKey(dayKey(now));

  List<StatEvent> record(Grade g, DateTime when, {required int dailyGoal}) {
    final events = <StatEvent>[];
    final day = dayKey(when);
    final levelBefore = level;
    final firstToday = !activeDays.containsKey(day);

    if (firstToday) {
      final last = lastActiveDay;
      if (last != null && daysBetween(last, day) >= 2) {
        final missed = daysBetween(last, day) - 1;
        if (missed <= freezes) {
          for (var i = 1; i <= missed; i++) {
            frozenDays.add(shiftDay(last, i));
          }
          freezes -= missed;
          events.add(StatEvent.freezeUsed);
        }
      }
      if (last == null || daysBetween(last, day) > 0) lastActiveDay = day;
    }

    activeDays[day] = (activeDays[day] ?? 0) + 1;
    totalAnswers++;

    switch (g) {
      case Grade.know:
        totalKnow++;
        knowStreak++;
        xp += 10;
      case Grade.unsure:
        xp += 5;
      case Grade.dontKnow:
        knowStreak = 0;
        xp += 2;
    }
    if (knowStreak > bestKnowStreak) bestKnowStreak = knowStreak;

    if (firstToday) {
      final s = currentStreak(when);
      if (s > bestStreak) {
        bestStreak = s;
        if (s > 1) events.add(StatEvent.newBestStreak);
      }
      if (s > 0 && s % 7 == 0 && freezes < maxFreezes) {
        freezes++;
        events.add(StatEvent.freezeEarned);
      }
    }

    if (activeDays[day] == dailyGoal && goalDays.add(day)) {
      xp += 50;
      events.add(StatEvent.goalMet);
    }
    if (level > levelBefore) events.add(StatEvent.levelUp);
    return events;
  }

  /// Son [n] günün cevap sayıları (eskiden yeniye).
  List<MapEntry<String, int>> lastDays(DateTime now, int n) {
    final today = dayKey(now);
    return [
      for (var i = n - 1; i >= 0; i--)
        MapEntry(shiftDay(today, -i), activeDays[shiftDay(today, -i)] ?? 0),
    ];
  }
}
