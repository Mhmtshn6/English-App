/// Tek bir kelime kaydı. Hem paket içi (assets) hem kullanıcının eklediği
/// kelimeler bu modeli kullanır.
class Word {
  final String id;
  final String en;
  final String tr;
  final String pos; // n, v, adj, adv, phr, conj
  final String lvl; // A1, A2, B1, B2, C1, MY (kullanıcı)
  final String ex;
  final String exTr;
  final bool custom;

  const Word({
    required this.id,
    required this.en,
    required this.tr,
    this.pos = '',
    this.lvl = 'MY',
    this.ex = '',
    this.exTr = '',
    this.custom = false,
  });

  factory Word.fromJson(Map<String, dynamic> j, {bool custom = false}) => Word(
    id: j['id'] as String,
    en: j['en'] as String,
    tr: j['tr'] as String,
    pos: (j['pos'] ?? '') as String,
    lvl: (j['lvl'] ?? 'MY') as String,
    ex: (j['ex'] ?? '') as String,
    exTr: (j['exTr'] ?? '') as String,
    custom: custom || (j['custom'] ?? false) as bool,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'en': en,
    'tr': tr,
    'pos': pos,
    'lvl': lvl,
    'ex': ex,
    'exTr': exTr,
    if (custom) 'custom': true,
  };

  String get posLabel => switch (pos) {
    'n' => 'isim',
    'v' => 'fiil',
    'adj' => 'sıfat',
    'adv' => 'zarf',
    'phr' => 'deyim / phrasal verb',
    'conj' => 'bağlaç',
    'prep' => 'edat',
    _ => '',
  };
}
