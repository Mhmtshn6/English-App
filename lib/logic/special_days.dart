/// Bubu'nun özel günleri: o gün farklı bir kıyafet ve söz.
library;

/// Özel günde Bubu'nun taktığı şey (şapkanın yerine geçer ya da elinde tutar).
enum Outfit {
  /// Yılbaşı: parti şapkası.
  partyHat,

  /// Ulusal bayramlar: küçük Türk bayrağı.
  flag,

  /// Cadılar bayramı: balkabağı (hayaletin en sevdiği gün).
  pumpkin,

  /// Sevgililer günü: kalp.
  heart,

  /// Ramazan ve Kurban bayramı: bayram şekeri (fesle birlikte).
  candy,

  /// Öğretmenler günü: elma.
  apple,

  /// Sınav günü: mezuniyet kepi ve uğur.
  exam,
}

class SpecialDay {
  final String name;
  final String saying;
  final Outfit outfit;
  const SpecialDay(this.name, this.saying, this.outfit);
}

/// Ramazan Bayramı ilk günleri (Diyanet takvimi, yaklaşık; 3 gün sürer).
const _ramazan = [
  '2026-03-20',
  '2027-03-09',
  '2028-02-26',
  '2029-02-14',
  '2030-02-04',
];

/// Kurban Bayramı ilk günleri (yaklaşık; 4 gün sürer).
const _kurban = [
  '2026-05-27',
  '2027-05-16',
  '2028-05-05',
  '2029-04-24',
  '2030-04-13',
];

String _key(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

bool _inFeast(DateTime day, List<String> starts, int length) {
  for (final s in starts) {
    final start = DateTime.parse(s);
    final diff = DateTime(
      day.year,
      day.month,
      day.day,
    ).difference(start).inDays;
    if (diff >= 0 && diff < length) return true;
  }
  return false;
}

/// Bugün özel bir gün mü? Sınav günü her şeyden önce gelir.
SpecialDay? specialDayOn(DateTime now, {String examDay = ''}) {
  final d = DateTime(now.year, now.month, now.day);
  if (examDay.isNotEmpty && examDay == _key(d)) {
    return const SpecialDay(
      'Sınav günü',
      'Bugün büyük gün! Çalıştığın her kelime yanında. Başarılar, sana güveniyorum!',
      Outfit.exam,
    );
  }
  if (_inFeast(d, _ramazan, 3)) {
    return const SpecialDay(
      'Ramazan Bayramı',
      'İyi bayramlar! Şekerimi aldım, sıra bir kelimede: "feast" bayram ziyafeti demek.',
      Outfit.candy,
    );
  }
  if (_inFeast(d, _kurban, 4)) {
    return const SpecialDay(
      'Kurban Bayramı',
      'İyi bayramlar! Bayram İngilizcede "holiday" ya da "feast". Bir kelimeyle kutlayalım mı?',
      Outfit.candy,
    );
  }
  final md = d.month * 100 + d.day;
  return switch (md) {
    1231 => const SpecialDay(
      'Yılbaşı',
      'Yılın son günü! "Happy New Year" demeden önce bir kelime daha?',
      Outfit.partyHat,
    ),
    101 => const SpecialDay(
      'Yeni yıl',
      'Happy New Year! Yeni yılın ilk kelimesini birlikte öğrenelim.',
      Outfit.partyHat,
    ),
    214 => const SpecialDay(
      'Sevgililer Günü',
      'Bugün "sweetheart", "crush" ve "date" günü. En çok da İngilizceyi seviyoruz, değil mi?',
      Outfit.heart,
    ),
    423 => const SpecialDay(
      '23 Nisan',
      '23 Nisan kutlu olsun! Bugün "children" ve "sovereignty" kelimelerinin günü.',
      Outfit.flag,
    ),
    519 => const SpecialDay(
      '19 Mayıs',
      '19 Mayıs kutlu olsun! Gençliğin günü: "youth" kelimesi bugün bizden.',
      Outfit.flag,
    ),
    830 => const SpecialDay(
      '30 Ağustos',
      'Zafer Bayramı kutlu olsun! "Victory" kelimesini bugün unutmayız.',
      Outfit.flag,
    ),
    1029 => const SpecialDay(
      'Cumhuriyet Bayramı',
      'Cumhuriyet Bayramı kutlu olsun! "Republic" kelimesi bugün bayrak gibi dalgalanıyor.',
      Outfit.flag,
    ),
    1031 => const SpecialDay(
      'Cadılar Bayramı',
      'Boo! Bugün benim günüm. Halloween\'da hayaletler de kelime çalışır.',
      Outfit.pumpkin,
    ),
    1124 => const SpecialDay(
      'Öğretmenler Günü',
      'Öğretmenler Günü kutlu olsun! Bugün öğretmenine "Thank you, teacher!" de.',
      Outfit.apple,
    ),
    _ => null,
  };
}
