/// Sık karıştırılan kelime çiftleri ve Bubu'nun kısa ipucu.
/// Bir kelimede yanlış yapılınca ipucu gösterilir ve çiftin ikisi de
/// "Zorlandıklarım"a (tekrar) eklenir.
class Confusion {
  final String a;
  final String b;
  final String tip;
  const Confusion(this.a, this.b, this.tip);

  /// [word] çiftin hangisiyse diğeri.
  String partnerOf(String word) =>
      word.toLowerCase() == a.toLowerCase() ? b : a;
}

const confusions = <Confusion>[
  Confusion(
    'affect',
    'effect',
    'affect fiildir (etkilemek), effect isimdir (etki).',
  ),
  Confusion('borrow', 'lend', 'borrow: ödünç almak, lend: ödünç vermek.'),
  Confusion('accept', 'except', 'accept: kabul etmek, except: hariç.'),
  Confusion(
    'advice',
    'advise',
    'advice isimdir (tavsiye), advise fiildir (tavsiye etmek).',
  ),
  Confusion('lose', 'loose', 'lose: kaybetmek, loose: gevşek.'),
  Confusion('quiet', 'quite', 'quiet: sessiz, quite: oldukça.'),
  Confusion('then', 'than', 'then: sonra, than: -den daha (karşılaştırma).'),
  Confusion(
    'rise',
    'raise',
    'rise kendi kendine yükselir, raise bir şeyi kaldırırsın.',
  ),
  Confusion('lie', 'lay', 'lie: uzanmak, lay: bir şeyi yere koymak.'),
  Confusion(
    'say',
    'tell',
    'say bir şey söylersin, tell birine anlatırsın (tell me).',
  ),
  Confusion(
    'make',
    'do',
    'make: üretmek (make a cake), do: yapmak, iş görmek (do homework).',
  ),
  Confusion('fun', 'funny', 'fun: eğlenceli, funny: komik.'),
  Confusion('bored', 'boring', 'bored: sıkılmış (sen), boring: sıkıcı (şey).'),
  Confusion(
    'interested',
    'interesting',
    'interested: ilgilenen (sen), interesting: ilginç (şey).',
  ),
  Confusion(
    'economic',
    'economical',
    'economic: ekonomiyle ilgili, economical: tasarruflu.',
  ),
  Confusion(
    'historic',
    'historical',
    'historic: tarihi önemi olan, historical: tarihle ilgili.',
  ),
  Confusion('sensible', 'sensitive', 'sensible: mantıklı, sensitive: hassas.'),
  Confusion(
    'actually',
    'currently',
    'actually: aslında, currently: şu anda (Türkçedeki "aktüel" değil!).',
  ),
  Confusion(
    'eventually',
    'possibly',
    'eventually: sonunda, possibly: muhtemelen.',
  ),
  Confusion('remember', 'remind', 'remember: hatırlamak, remind: hatırlatmak.'),
  Confusion(
    'steal',
    'rob',
    'steal bir şeyi çalarsın, rob birini/bir yeri soyarsın.',
  ),
  Confusion(
    'win',
    'earn',
    'win: kazanmak (yarış), earn: kazanmak (para, emekle).',
  ),
  Confusion(
    'watch',
    'look',
    'watch: izlemek (bir süre), look: bakmak (bir an).',
  ),
  Confusion(
    'hear',
    'listen',
    'hear: duymak (kendiliğinden), listen: dinlemek (isteyerek).',
  ),
  Confusion(
    'travel',
    'trip',
    'travel genel olarak seyahat etmek, trip tek bir gezi.',
  ),
  Confusion(
    'job',
    'work',
    'job sayılabilir (bir iş), work sayılamaz (çalışma).',
  ),
  Confusion(
    'few',
    'little',
    'few sayılabilenler için, little sayılamayanlar için.',
  ),
  Confusion(
    'since',
    'for',
    'since bir başlangıç anı (since 2020), for bir süre (for 3 years).',
  ),
  Confusion(
    'during',
    'while',
    'during + isim (during the film), while + cümle (while I was eating).',
  ),
  Confusion('beside', 'besides', 'beside: yanında, besides: ayrıca.'),
  Confusion(
    'principal',
    'principle',
    'principal: müdür / ana, principle: ilke.',
  ),
  Confusion(
    'stationary',
    'stationery',
    'stationary: hareketsiz, stationery: kırtasiye.',
  ),
  Confusion(
    'complement',
    'compliment',
    'complement: tamamlamak, compliment: iltifat.',
  ),
  Confusion(
    'desert',
    'dessert',
    'desert: çöl, dessert: tatlı (iki s, çünkü tatlıdan iki kez istersin).',
  ),
  Confusion(
    'emigrate',
    'immigrate',
    'emigrate: ülkenden göç etmek, immigrate: bir ülkeye göç etmek.',
  ),
  Confusion(
    'ensure',
    'insure',
    'ensure: sağlamak, garantilemek; insure: sigortalamak.',
  ),
  Confusion(
    'assure',
    'ensure',
    'assure birine güvence verirsin, ensure bir şeyi garantilersin.',
  ),
  Confusion(
    'prescribe',
    'proscribe',
    'prescribe: reçete yazmak, proscribe: yasaklamak.',
  ),
  Confusion(
    'adapt',
    'adopt',
    'adapt: uyum sağlamak, adopt: evlat edinmek / benimsemek.',
  ),
  Confusion(
    'expand',
    'extend',
    'expand: genişlemek (her yöne), extend: uzatmak (süre, uzunluk).',
  ),
  Confusion('fair', 'fare', 'fair: adil, fare: bilet ücreti.'),
  Confusion(
    'weather',
    'whether',
    'weather: hava durumu, whether: -ip -mediği.',
  ),
  Confusion('cloth', 'clothes', 'cloth: kumaş, clothes: kıyafetler.'),
  Confusion(
    'lightning',
    'lightening',
    'lightning: şimşek, lightening: aydınlatmak / hafifletmek.',
  ),
  Confusion('personal', 'personnel', 'personal: kişisel, personnel: personel.'),
];

/// Kelime bir karıştırma çiftinde mi? Büyük/küçük harf önemsiz.
Confusion? confusionFor(String word) {
  final w = word.toLowerCase().trim();
  for (final c in confusions) {
    if (c.a == w || c.b == w) return c;
  }
  return null;
}
