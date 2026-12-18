/// Dilbilgisi evrenleri: her evren bir konudur, içinde adalar vardır. Her ada
/// bir alt konu ya da bir soru türüdür.
enum StepKind { choice, listen, write, order }

/// Bir adadaki tek soru.
class IslandStep {
  final StepKind kind;

  /// choice: soru ("___" boşluklu). listen: duyulacak cümle.
  /// write: soru ("___" boşluklu). order: sıralanacak cümle.
  final String text;

  /// choice ve listen: ilk şık doğrudur (ekranda karıştırılır).
  final List<String> opts;

  /// write: kabul edilen cevaplar.
  final List<String> answers;

  /// Türkçe ipucu (isteğe bağlı).
  final String? tr;
  const IslandStep(
    this.kind,
    this.text, {
    this.opts = const [],
    this.answers = const [],
    this.tr,
  });
}

IslandStep _c(String q, List<String> o) =>
    IslandStep(StepKind.choice, q, opts: o);
IslandStep _l(String s, List<String> o) =>
    IslandStep(StepKind.listen, s, opts: o);
IslandStep _w(String q, List<String> a, {String? tr}) =>
    IslandStep(StepKind.write, q, answers: a, tr: tr);
IslandStep _o(String s, String tr) => IslandStep(StepKind.order, s, tr: tr);

class GrammarIsland {
  final String name;
  final StepKind kind;

  /// Adaya girerken gösterilen kısa bilgi.
  final String tip;
  final List<IslandStep> steps;

  /// Final adası: diğer adalardan karışık soru çeker.
  final bool finale;
  const GrammarIsland(
    this.name,
    this.kind,
    this.tip,
    this.steps, {
    this.finale = false,
  });
}

class GrammarWorld {
  final String id;
  final String title;
  final String blurb;
  final List<GrammarIsland> islands;
  const GrammarWorld(this.id, this.title, this.blurb, this.islands);

  String key(int i) => 'wi_${id}_${i + 1}';
}

final grammarWorlds = <GrammarWorld>[presentSimpleWorld];

final presentSimpleWorld = GrammarWorld(
  'present_simple',
  'Geniş zaman',
  'Alışkanlıklar ve genel doğrular: I work, she works.',
  [
    GrammarIsland(
      'I, you, we, they',
      StepKind.choice,
      'I, you, we, they ile fiil yalın kalır: I work, they play.',
      [
        _c('I ___ English every day.', ['study', 'studies', 'studying']),
        _c('We ___ in a small house.', ['live', 'lives', 'living']),
        _c('They ___ football on Saturdays.', ['play', 'plays', 'playing']),
        _c('You ___ very fast.', ['run', 'runs', 'running']),
        _c('I ___ coffee in the morning.', ['drink', 'drinks', 'drinking']),
        _c('We ___ to school by bus.', ['go', 'goes', 'going']),
        _c('They ___ in a bank.', ['work', 'works', 'working']),
        _c('You ___ a lot of books.', ['read', 'reads', 'reading']),
      ],
    ),
    GrammarIsland(
      'He, she, it',
      StepKind.choice,
      'he, she, it ile fiile -s gelir: she drinks, he plays.',
      [
        _c('She ___ tea every morning.', ['drinks', 'drink', 'drinking']),
        _c('He ___ the guitar well.', ['plays', 'play', 'playing']),
        _c('My cat ___ milk.', ['likes', 'like', 'liking']),
        _c('It ___ every day in winter.', ['rains', 'rain', 'raining']),
        _c('My father ___ up at eight.', ['wakes', 'wake', 'waking']),
        _c('Ali ___ English at school.', ['learns', 'learn', 'learning']),
        _c('The shop ___ at nine.', ['opens', 'open', 'opening']),
        _c('She ___ her friends on Sundays.', ['sees', 'see', 'seeing']),
      ],
    ),
    GrammarIsland(
      '-es ve -ies',
      StepKind.choice,
      'go, watch, brush, wash gibi fiillere -es gelir. Ünsüz + y: y düşer, -ies olur (study → studies). Have özeldir: has.',
      [
        _c('He ___ to work by car.', ['goes', 'gos', 'go']),
        _c('She ___ TV in the evening.', ['watches', 'watchs', 'watch']),
        _c('My sister ___ English.', ['studies', 'studys', 'study']),
        _c('The baby ___ a lot.', ['cries', 'crys', 'cry']),
        _c('He ___ his homework after school.', ['does', 'dos', 'do']),
        _c('She ___ her teeth twice a day.', ['brushes', 'brushs', 'brush']),
        _c('He ___ a new bike.', ['has', 'haves', 'have']),
        _c('My dad ___ the car every Sunday.', ['washes', 'washs', 'wash']),
      ],
    ),
    GrammarIsland(
      'Olumsuz',
      StepKind.choice,
      "Olumsuz için don't (I, you, we, they) ya da doesn't (he, she, it) kullanılır. Sonrasında fiil yalın kalır: She doesn't like fish.",
      [
        _c('I ___ drink coffee.', ["don't", "doesn't", "am not"]),
        _c('She ___ like fish.', ["doesn't", "don't", "isn't"]),
        _c('They ___ live here.', ["don't", "doesn't", "aren't"]),
        _c("He doesn't ___ English.", ['speak', 'speaks', 'speaking']),
        _c("We don't ___ TV at night.", ['watch', 'watches', 'watching']),
        _c('It ___ rain in summer here.', ["doesn't", "don't", "isn't"]),
        _c('My parents ___ work on Sundays.', ["don't", "doesn't", "aren't"]),
        _c("She doesn't ___ up early.", ['get', 'gets', 'getting']),
      ],
    ),
    GrammarIsland(
      'Soru',
      StepKind.choice,
      'Soru için cümle başına Do (I, you, we, they) ya da Does (he, she, it) gelir. Sonrasında fiil yalın kalır: Does she like tea?',
      [
        _c('___ you like pizza?', ['Do', 'Does', 'Are']),
        _c('___ he play tennis?', ['Does', 'Do', 'Is']),
        _c('Where ___ you live?', ['do', 'does', 'are']),
        _c('What time ___ the shop open?', ['does', 'do', 'is']),
        _c('Does she ___ English?', ['speak', 'speaks', 'speaking']),
        _c('Do they ___ here?', ['work', 'works', 'working']),
        _c('How ___ your brother go to school?', ['does', 'do', 'is']),
        _c('___ your parents work on Sundays?', ['Do', 'Does', 'Are']),
      ],
    ),
    GrammarIsland(
      'Karışık şıklar',
      StepKind.choice,
      'Şimdiye kadar öğrendiklerin karışık geliyor. Özneye bak, doğru biçimi seç.',
      [
        _c('My mother ___ in a hospital.', ['works', 'work', 'working']),
        _c('We ___ not like cold weather.', ['do', 'does', 'are']),
        _c('Tom ___ breakfast at seven.', ['has', 'have', 'haves']),
        _c('___ Ali walk to school?', ['Does', 'Do', 'Is']),
        _c('Birds ___ in the sky.', ['fly', 'flies', 'flying']),
        _c('The sun ___ in the east.', ['rises', 'rise', 'rising']),
        _c('She ___ like spicy food.', ["doesn't", "don't", "isn't"]),
        _c('I ___ my friends every weekend.', ['see', 'sees', 'seeing']),
      ],
    ),
    GrammarIsland(
      'Dinleme',
      StepKind.listen,
      'Cümleyi dinle, duyduğun cümleyi seç. Tekrar dinlemek için hoparlör düğmesine bas.',
      [
        _l('She drinks tea every morning.', [
          'She drinks tea every morning.',
          'She drink tea every morning.',
          'She drinks tea every evening.',
        ]),
        _l('They play football on Sundays.', [
          'They play football on Sundays.',
          'They plays football on Sundays.',
          'They play football on Saturdays.',
        ]),
        _l("He doesn't like fish.", [
          "He doesn't like fish.",
          "He don't like fish.",
          "She doesn't like fish.",
        ]),
        _l('Do you live in Izmir?', [
          'Do you live in Izmir?',
          'Does you live in Izmir?',
          'Do you work in Izmir?',
        ]),
        _l('My brother watches TV at night.', [
          'My brother watches TV at night.',
          'My brother watch TV at night.',
          'My brothers watch TV at night.',
        ]),
        _l('We go to school by bus.', [
          'We go to school by bus.',
          'We goes to school by bus.',
          'We go to work by bus.',
        ]),
      ],
    ),
    GrammarIsland(
      'Yazma',
      StepKind.write,
      'Boşluğa doğru kelimeyi kendin yaz. Büyük ya da küçük harf fark etmez.',
      [
        _w('She ___ (drink) tea every morning.', ['drinks'], tr: 'O her sabah çay içer.'),
        _w('They ___ (play) football on Sundays.', ['play'], tr: 'Onlar pazar günleri futbol oynar.'),
        _w('He ___ (go) to school by bus.', ['goes'], tr: 'O okula otobüsle gider.'),
        _w('My sister ___ (study) English.', ['studies'], tr: 'Kız kardeşim İngilizce çalışır.'),
        _w('I ___ like fish. (kısa olumsuz)', ["don't", 'do not'], tr: 'Ben balığı sevmem.'),
        _w('She ___ (watch) TV at night.', ['watches'], tr: 'O geceleri televizyon izler.'),
        _w('___ you like tea? (do / does)', ['do'], tr: 'Çay sever misin?'),
        _w('He ___ (have) a new phone.', ['has'], tr: 'Onun yeni bir telefonu var.'),
      ],
    ),
    GrammarIsland(
      'Cümle kurma',
      StepKind.order,
      'Karışık kelimelere dokunarak cümleyi doğru sıraya diz.',
      [
        _o('She drinks tea every morning', 'O her sabah çay içer.'),
        _o('They play football on Sundays', 'Onlar pazar günleri futbol oynar.'),
        _o("He doesn't like fish", 'O balığı sevmez.'),
        _o('Do you live in Izmir', "İzmir'de mi yaşıyorsun?"),
        _o('My mother works in a bank', 'Annem bankada çalışır.'),
        _o('What time does the shop open', 'Dükkân saat kaçta açılır?'),
      ],
    ),
    GrammarIsland(
      'Final',
      StepKind.choice,
      'Evrenin son adası: bütün soru türlerinden karışık 10 soru. Başarırsan Geniş zaman evrenini tamamlarsın.',
      [],
      finale: true,
    ),
  ],
);
