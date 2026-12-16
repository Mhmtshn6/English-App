import 'journey.dart';
import 'stats.dart';

class BadgeContext {
  final Stats stats;
  final int learned; // öğrenildi (ustalaşıldı) sayısı
  final int streak;
  final int customWords;
  final int journeyPassed; // Türkiye yolculuğunda geçilen il sayısı
  final int gamesPlayed; // oynanan oyun sayısı
  const BadgeContext(
    this.stats,
    this.learned,
    this.streak,
    this.customWords, {
    this.journeyPassed = 0,
    this.gamesPlayed = 0,
  });
}

class Achievement {
  final String id;
  final String emoji;
  final String title;
  final String desc;
  final bool Function(BadgeContext c) test;
  const Achievement(this.id, this.emoji, this.title, this.desc, this.test);
}

final List<Achievement> allBadges = [
  Achievement(
    'first',
    '🌱',
    'İlk Adım',
    'İlk kelimeni cevapla',
    (c) => c.stats.totalAnswers >= 1,
  ),
  Achievement(
    'goal1',
    '🎯',
    'Hedef Avcısı',
    'Günlük hedefini ilk kez tamamla',
    (c) => c.stats.goalDays.isNotEmpty,
  ),
  Achievement(
    'streak3',
    '🔥',
    'Isınma',
    '3 günlük seri yap',
    (c) => c.stats.bestStreak >= 3,
  ),
  Achievement(
    'streak7',
    '⚡',
    'Bir Hafta',
    '7 günlük seri yap',
    (c) => c.stats.bestStreak >= 7,
  ),
  Achievement(
    'streak30',
    '🏆',
    'Bir Ay',
    '30 günlük seri yap',
    (c) => c.stats.bestStreak >= 30,
  ),
  Achievement(
    'streak100',
    '👑',
    'Efsane',
    '100 günlük seri yap',
    (c) => c.stats.bestStreak >= 100,
  ),
  Achievement(
    'know10',
    '🎳',
    'Seri Bilen',
    'Art arda 10 kelime bil',
    (c) => c.stats.bestKnowStreak >= 10,
  ),
  Achievement(
    'know50',
    '🚀',
    'Durdurulamaz',
    'Art arda 50 kelime bil',
    (c) => c.stats.bestKnowStreak >= 50,
  ),
  Achievement(
    'learn25',
    '📗',
    'Çırak',
    '25 kelime öğren',
    (c) => c.learned >= 25,
  ),
  Achievement(
    'learn100',
    '📚',
    'Kitap Kurdu',
    '100 kelime öğren',
    (c) => c.learned >= 100,
  ),
  Achievement(
    'ans500',
    '💪',
    'Çalışkan',
    'Toplam 500 cevap ver',
    (c) => c.stats.totalAnswers >= 500,
  ),
  Achievement(
    'custom',
    '✍️',
    'Kendi Listem',
    'Kendi kelimeni ekle',
    (c) => c.customWords >= 1,
  ),
  Achievement(
    'lvl5',
    '⭐',
    'Seviye 5',
    '5. seviyeye ulaş',
    (c) => c.stats.level >= 5,
  ),
  Achievement(
    'play1',
    '🎮',
    'İlk Oyun',
    'Bir kelime oyunu oyna',
    (c) => c.gamesPlayed >= 1,
  ),
  Achievement(
    'play10',
    '🕹️',
    'Oyun Meraklısı',
    '10 oyun oyna',
    (c) => c.gamesPlayed >= 10,
  ),
  Achievement(
    'play50',
    '🏅',
    'Oyun Ustası',
    '50 oyun oyna',
    (c) => c.gamesPlayed >= 50,
  ),
  // Türkiye yolculuğu: her bölgeye ilk varış ve bölgeyi bitirme.
  for (final r in trRegions) ...[
    Achievement(
      'reg_${r.id}_first',
      r.emoji,
      '${r.name}\'a vardın',
      '${r.name} bölgesinde ilk ili geç',
      (c) => c.journeyPassed >= r.first,
    ),
    Achievement(
      'reg_${r.id}_done',
      r.emoji,
      '${r.name} bölgesi tamam',
      '${r.name} bölgesinin tüm illerini geç',
      (c) => c.journeyPassed >= r.last,
    ),
  ],
];
