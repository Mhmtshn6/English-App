/// Dilbilgisi evrenleri: her evren bir konudur, içinde adalar vardır. Her ada
/// bir alt konu ya da bir soru türüdür. Konu adalarında önce kısa bir ders,
/// sonra sorular gelir.

library;

part 'world_relatives_tags.dart';
part 'world_verb_patterns.dart';
part 'world_passive.dart';
part 'world_conditionals.dart';
part 'world_modals.dart';
part 'world_present_perfect.dart';
part 'world_comparison.dart';
part 'world_quantity.dart';
part 'world_past_continuous.dart';
part 'world_have_can.dart';
part 'world_place_time.dart';
part 'world_possessives.dart';
part 'world_nouns.dart';
part 'world_be.dart';
part 'world_future.dart';
part 'world_present_continuous.dart';
part 'world_past_simple.dart';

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

/// Ders sayfası: başlık, Türkçe anlatım, örnek cümleler (İngilizce, Türkçe),
/// isteğe bağlı dikkat notu ve Bubu'nun kısa sözü.
class LessonPage {
  final String title;
  final String body;
  final List<(String, String)> examples;
  final String? tip;
  final String say;
  const LessonPage(
    this.title,
    this.body, {
    this.examples = const [],
    this.tip,
    this.say = '',
  });
}

class GrammarIsland {
  final String name;
  final StepKind kind;

  /// Adaya girerken gösterilen kısa özet.
  final String tip;
  final List<IslandStep> steps;
  final List<LessonPage> lesson;

  /// Final adası: diğer adalardan karışık soru çeker.
  final bool finale;
  const GrammarIsland(
    this.name,
    this.kind,
    this.tip,
    this.steps, {
    this.lesson = const [],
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

final grammarWorlds = <GrammarWorld>[
  beWorld,
  presentSimpleWorld,
  nounsWorld,
  possessivesWorld,
  placeTimeWorld,
  haveCanWorld,
  presentContinuousWorld,
  pastSimpleWorld,
  pastContinuousWorld,
  futureWorld,
  quantityWorld,
  comparisonWorld,
  presentPerfectWorld,
  modalsWorld,
  conditionalsWorld,
  passiveWorld,
  verbPatternsWorld,
  relativesTagsWorld,
];

final presentSimpleWorld = GrammarWorld(
  'present_simple',
  'Present Simple: Verbs',
  'Alışkanlıklar ve genel doğrular: I work, she works.',
  [
    GrammarIsland(
      'Introduction',
      StepKind.choice,
      'Geniş zaman nedir, ne için kullanılır, nasıl kurulur? Önce kısa bir tur atalım.',
      [
        _c('I ___ up at seven every day.', ['get', 'gets', 'getting']),
        _c('The sun ___ in the east.', ['rises', 'rise', 'rising']),
        _c('She ___ in a bank.', ['works', 'work', 'working']),
        _c('We ___ English on Mondays.', ['have', 'has', 'having']),
        _c('They ___ tea in the evening.', ['drink', 'drinks', 'drinking']),
        _c('My dog ___ every morning.', ['barks', 'bark', 'barking']),
      ],
      lesson: [
        LessonPage(
          'Geniş zaman nedir?',
          'Geniş zaman (present simple), sürekli tekrar eden işleri, alışkanlıkları ve hep doğru olan şeyleri anlatır. Türkçedeki -r / -ir / -er biçimine (çalışır, giderim, içer) çok benzer.',
          examples: [
            ('I get up at seven.', 'Saat yedide kalkarım.'),
            ('She works in a bank.', 'O bankada çalışır.'),
            ('The sun rises in the east.', 'Güneş doğudan doğar.'),
          ],
          say: 'Hadi başlayalım!',
        ),
        LessonPage(
          'Cümle nasıl kurulur?',
          'Özne + fiil. Fiil sözlükteki haliyle yazılır. Tek istisna: he, she, it öznelerinde fiilin sonuna -s gelir.',
          examples: [
            ('I play football.', 'Ben futbol oynarım.'),
            ('You play football.', 'Sen futbol oynarsın.'),
            ('We play football.', 'Biz futbol oynarız.'),
            ('They play football.', 'Onlar futbol oynar.'),
            ('He plays football.', 'O futbol oynar.'),
          ],
          tip: 'he, she, it → fiil + s. Diğer tüm öznelerde fiil aynı kalır.',
          say: 'Çok kolay, bak!',
        ),
        LessonPage(
          'Ne zaman kullanılır?',
          'Şu kelimeler geniş zamanın ipucudur: every day (her gün), always (her zaman), usually (genellikle), often (sık sık), sometimes (bazen), never (hiçbir zaman), on Mondays (pazartesileri).',
          examples: [
            ('I drink tea every day.', 'Her gün çay içerim.'),
            ('He never eats fish.', 'O hiç balık yemez.'),
            ('We go to school on weekdays.', 'Hafta içi okula gideriz.'),
          ],
          say: 'Bu kelimeleri görünce geniş zamanı hatırla.',
        ),
        LessonPage(
          'Şu anda olanlar için değil',
          'Şu anda olan işler için geniş zaman değil, şimdiki zaman (-ing) kullanılır. Geniş zaman rutini anlatır.',
          examples: [
            ('I read books.', 'Kitap okurum. (genelde)'),
            ('I am reading a book.', 'Şu an kitap okuyorum.'),
          ],
          tip: 'now ya da right now görürsen geniş zaman kullanma.',
          say: 'Sıra sorularda!',
        ),
      ],
    ),
    GrammarIsland(
      'I, You, We, They',
      StepKind.choice,
      'Bu öznelerde fiile hiçbir şey eklenmez.',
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
      lesson: [
        LessonPage(
          'Fiil değişmez',
          'I, you, we, they öznelerinde fiile hiçbir şey eklenmez. Fiili sözlükte gördüğün gibi yaz.',
          examples: [
            ('I live in Izmir.', "İzmir'de yaşarım."),
            ('You speak English.', 'İngilizce konuşursun.'),
            ('We have lunch at one.', 'Saat birde öğle yemeği yeriz.'),
            ('They study every day.', 'Her gün ders çalışırlar.'),
          ],
          tip: 'Türkçede çalışırlar gibi çoğul eki var ama İngilizcede they work yazılır, fiil aynı kalır.',
          say: 'Bu öznelerde iş çok kolay.',
        ),
        LessonPage(
          'Sık kullanılan fiiller',
          'Bu fiilleri tanı: go (gitmek), play (oynamak), like (sevmek), live (yaşamak), work (çalışmak), eat (yemek), drink (içmek), read (okumak).',
          examples: [
            ('I eat breakfast at eight.', 'Sekizde kahvaltı ederim.'),
            ('They like music.', 'Müziği severler.'),
          ],
          tip: 'I plays ya da they works yanlıştır. Bu öznelerde -s yok.',
          say: 'Hazırsan sorulara geçelim.',
        ),
      ],
    ),
    GrammarIsland(
      'He, She, It',
      StepKind.choice,
      'Tek kişi ya da tek şey: fiilin sonuna -s gelir.',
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
      lesson: [
        LessonPage(
          'Fiilin sonuna -s',
          'Tek kişiyi ya da tek şeyi anlatırken (he, she, it ve Ali, my mother, the cat gibi tek isimlerde) fiile -s eklenir.',
          examples: [
            ('She drinks tea.', 'O çay içer.'),
            ('He plays the guitar.', 'O gitar çalar.'),
            ('The cat likes milk.', 'Kedi sütü sever.'),
            ('It rains a lot here.', 'Burada çok yağmur yağar.'),
          ],
          say: 'Tek kişi, tek şey: -s ekle!',
        ),
        LessonPage(
          'Kolay bir ipucu',
          'Özneyi say: tek kişi ya da tek şey mi? Evetse fiile -s ekle. Çoğulsa (they, the cats, my parents) -s yok.',
          examples: [
            ('My brother works in a bank.', 'Erkek kardeşim bankada çalışır.'),
            ('My parents work in a bank.', 'Annem babam bankada çalışır.'),
          ],
          tip: 'He play değil, he plays. Eksik -s en sık yapılan hatadır.',
          say: 'Şimdi dene bakalım.',
        ),
      ],
    ),
    GrammarIsland(
      '-es and -ies',
      StepKind.choice,
      'Bazı fiillerin sonuna -s yerine -es ya da -ies gelir.',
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
      lesson: [
        LessonPage(
          '-es alan fiiller',
          's, sh, ch, x ve o ile biten fiillere -s yerine -es eklenir.',
          examples: [
            ('She watches TV.', 'O televizyon izler.'),
            ('He washes the car.', 'O arabayı yıkar.'),
            ('My dad fixes bikes.', 'Babam bisiklet tamir eder.'),
            ('He goes to school.', 'O okula gider.'),
            ('She does her homework.', 'O ödevini yapar.'),
          ],
          say: 'Ses çıkaran harfler -es alır!',
        ),
        LessonPage(
          '-ies: ünsüz + y',
          'Fiil ünsüz harf + y ile bitiyorsa y düşer, yerine -ies gelir. Ama sesli harf + y ile biten fiillere (play, enjoy, say) sadece -s eklenir.',
          examples: [
            ('She studies English.', 'O İngilizce çalışır.'),
            ('The baby cries a lot.', 'Bebek çok ağlar.'),
            ('He plays chess.', 'O satranç oynar.'),
            ('She enjoys music.', 'O müzikten hoşlanır.'),
          ],
          tip: 'Özel fiil: have → has. He has a bike. (He haves değil.)',
          say: 'Son bir kural kaldı, o da have → has.',
        ),
      ],
    ),
    GrammarIsland(
      'Negatives',
      StepKind.choice,
      "Olumsuz için don't ve doesn't kullanılır.",
      [
        _c('I ___ drink coffee.', ["don't", "doesn't", 'am not']),
        _c('She ___ like fish.', ["doesn't", "don't", "isn't"]),
        _c('They ___ live here.', ["don't", "doesn't", "aren't"]),
        _c("He doesn't ___ English.", ['speak', 'speaks', 'speaking']),
        _c("We don't ___ TV at night.", ['watch', 'watches', 'watching']),
        _c('It ___ rain in summer here.', ["doesn't", "don't", "isn't"]),
        _c('My parents ___ work on Sundays.', ["don't", "doesn't", "aren't"]),
        _c("She doesn't ___ up early.", ['get', 'gets', 'getting']),
      ],
      lesson: [
        LessonPage(
          "don't ve doesn't",
          "Olumsuz yapmak için fiilden önce yardımcı fiil gelir: I, you, we, they ile don't (do not); he, she, it ile doesn't (does not).",
          examples: [
            ("I don't drink coffee.", 'Kahve içmem.'),
            ("They don't live here.", 'Burada yaşamazlar.'),
            ("She doesn't like fish.", 'O balığı sevmez.'),
            ("It doesn't rain in summer.", 'Yazın yağmur yağmaz.'),
          ],
          say: 'Önce yardımcı fiil, sonra fiil.',
        ),
        LessonPage(
          "doesn't'ten sonra -s yok",
          "doesn't zaten -s işini üstlenir. Bu yüzden ondan sonra gelen fiil yalın kalır.",
          examples: [
            ('He plays football.', 'O futbol oynar.'),
            ("He doesn't play football.", 'O futbol oynamaz.'),
          ],
          tip: "Yanlış: He doesn't plays. Doğru: He doesn't play.",
          say: 'Bu hatadan kaçın!',
        ),
      ],
    ),
    GrammarIsland(
      'Questions',
      StepKind.choice,
      'Soru için cümlenin başına Do ya da Does gelir.',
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
      lesson: [
        LessonPage(
          'Do / Does başa gelir',
          'Soru yapmak için cümlenin başına Do (I, you, we, they) ya da Does (he, she, it) konur. Fiil yine yalın kalır.',
          examples: [
            ('Do you like pizza?', 'Pizza sever misin?'),
            ('Does she play tennis?', 'O tenis oynar mı?'),
            ('Do they live here?', 'Burada mı yaşıyorlar?'),
          ],
          say: 'Soruda yardımcı fiil öne geçer.',
        ),
        LessonPage(
          'Kısa cevaplar ve soru kelimeleri',
          'Evet / hayır cevabı do ya da does ile verilir. Soru kelimeleri (what, where, when, how) Do / Does kelimesinden önce gelir.',
          examples: [
            ('Do you swim? Yes, I do.', 'Yüzer misin? Evet.'),
            ("Does he swim? No, he doesn't.", 'O yüzer mi? Hayır.'),
            ('Where do you live?', 'Nerede yaşıyorsun?'),
            ('What time does the shop open?', 'Dükkân saat kaçta açılır?'),
          ],
          tip: 'Does she play? Does sonrası -s yok. (Does she plays? değil.)',
          say: 'Sorular da tamam, hadi dene.',
        ),
      ],
    ),
    GrammarIsland(
      'Adverbs of Frequency',
      StepKind.choice,
      'always, usually, never gibi kelimeler işin ne kadar sık yapıldığını söyler.',
      [
        _c('I ___ drink tea in the morning. (her sabah)', [
          'always',
          'never',
          'rarely',
        ]),
        _c('He ___ eats fish. (hiçbir zaman)', ['never', 'always', 'usually']),
        _c('They ___ play football on Sundays. (genellikle)', [
          'usually',
          'never',
          'rarely',
        ]),
        _c('We ___ go to the cinema. (bazen)', [
          'sometimes',
          'never',
          'always',
        ]),
        _c('My brother is ___ hungry. (sık sık)', ['often', 'never', 'rarely']),
        _c('He ___ watches TV. (nadiren)', ['rarely', 'always', 'usually']),
        _c('I ___ eat breakfast. (çoğu zaman)', ['usually', 'never', 'rarely']),
        _c('She is ___ at home on Sundays. (her zaman)', [
          'always',
          'never',
          'rarely',
        ]),
      ],
      lesson: [
        LessonPage(
          'Ne sıklıkla?',
          'Bir işin ne kadar sık yapıldığını söyleyen kelimeler: always (her zaman), usually (genellikle), often (sık sık), sometimes (bazen), rarely (nadiren), never (hiçbir zaman).',
          examples: [
            (
              'I always drink tea in the morning.',
              'Sabahları her zaman çay içerim.',
            ),
            ('He rarely eats fish.', 'Nadiren balık yer.'),
            (
              'We never watch TV at night.',
              'Geceleri hiç televizyon izlemeyiz.',
            ),
          ],
          say: 'Yüzde yüzden sıfıra doğru sıralanır.',
        ),
        LessonPage(
          'Cümlede nereye gelir?',
          'Çoğu fiilden önce gelir: I usually walk. Ama be fiilinden (am, is, are) sonra gelir: She is always late.',
          examples: [
            ('They often play chess.', 'Sık sık satranç oynarlar.'),
            ('She is always late.', 'O hep geç kalır.'),
          ],
          tip: 'never kendi başına olumsuzdur: I never eat fish. (don’t ile birlikte kullanılmaz.)',
          say: 'Yerini ezberlemeye gerek yok, örneklere bak.',
        ),
      ],
    ),
    GrammarIsland(
      'Listening',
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
      'Writing',
      StepKind.write,
      'Boşluğa doğru kelimeyi kendin yaz. Büyük ya da küçük harf fark etmez.',
      [
        _w('She ___ (drink) tea every morning.', [
          'drinks',
        ], tr: 'O her sabah çay içer.'),
        _w('They ___ (play) football on Sundays.', [
          'play',
        ], tr: 'Onlar pazar günleri futbol oynar.'),
        _w('He ___ (go) to school by bus.', [
          'goes',
        ], tr: 'O okula otobüsle gider.'),
        _w('My sister ___ (study) English.', [
          'studies',
        ], tr: 'Kız kardeşim İngilizce çalışır.'),
        _w('I ___ like fish. (kısa olumsuz)', [
          "don't",
          'do not',
        ], tr: 'Ben balığı sevmem.'),
        _w('She ___ (watch) TV at night.', [
          'watches',
        ], tr: 'O geceleri televizyon izler.'),
        _w('___ you like tea? (do / does)', ['do'], tr: 'Çay sever misin?'),
        _w('He ___ (have) a new phone.', [
          'has',
        ], tr: 'Onun yeni bir telefonu var.'),
      ],
    ),
    GrammarIsland(
      'Word Order',
      StepKind.order,
      'Karışık kelimelere dokunarak cümleyi doğru sıraya diz.',
      [
        _o('She drinks tea every morning', 'O her sabah çay içer.'),
        _o(
          'They play football on Sundays',
          'Onlar pazar günleri futbol oynar.',
        ),
        _o("He doesn't like fish", 'O balığı sevmez.'),
        _o('Do you live in Izmir', "İzmir'de mi yaşıyorsun?"),
        _o('My mother works in a bank', 'Annem bankada çalışır.'),
        _o('What time does the shop open', 'Dükkân saat kaçta açılır?'),
      ],
    ),
    GrammarIsland(
      'Final Test',
      StepKind.choice,
      'Evrenin son adası: bütün soru türlerinden karışık 10 soru. En az 8 doğru yapmadan evren bitmiş sayılmaz.',
      [],
      finale: true,
    ),
  ],
);
