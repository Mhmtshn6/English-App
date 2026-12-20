part of 'grammar_world.dart';

final presentContinuousWorld = GrammarWorld(
  'present_continuous',
  'Present Continuous',
  'Şu anda olan işler: I am working, she is sleeping.',
  [
    GrammarIsland(
      'Right Now',
      StepKind.choice,
      'Present Continuous şu anda süren işi anlatır. Kısa bir tur atalım.',
      [
        _c('I ___ a book now.', ['am reading', 'read', 'reads']),
        _c('Look! It ___.', ['is raining', 'rains', 'rain']),
        _c('She ___ dinner at the moment.', ['is cooking', 'cooks', 'cook']),
        _c('Listen! The baby ___.', ['is crying', 'cries', 'cry']),
        _c('We ___ TV right now.', ['are watching', 'watch', 'watches']),
        _c('They are playing in the garden ___.', [
          'now',
          'yesterday',
          'last week',
        ]),
      ],
      lesson: [
        LessonPage(
          'Şu anda ne oluyor?',
          'Konuştuğun anda süren işleri anlatır. Türkçedeki -yor ekine benzer: okuyorum, yağıyor, uyuyorlar.',
          examples: [
            ('I am reading a book.', 'Kitap okuyorum.'),
            ('It is raining.', 'Yağmur yağıyor.'),
          ],
          say: 'Şu ana bakıyoruz!',
        ),
        LessonPage(
          'Şimdi ipuçları',
          'Şu kelimeler işin şu anda olduğunu gösterir: now (şimdi), right now (tam şu an), at the moment (şu anda), Look! (Bak!), Listen! (Dinle!).',
          examples: [
            ('Look! The dog is swimming.', 'Bak! Köpek yüzüyor.'),
            (
              'I am busy. I am working at the moment.',
              'Meşgulüm. Şu anda çalışıyorum.',
            ),
          ],
          say: 'Look ve listen görünce -ing düşün.',
        ),
      ],
    ),
    GrammarIsland(
      'Am, Is, Are',
      StepKind.choice,
      'Özneye göre am, is ya da are + fiil-ing.',
      [
        _c('I ___ studying English.', ['am', 'is', 'are']),
        _c('He ___ driving to work.', ['is', 'am', 'are']),
        _c('You ___ doing great.', ['are', 'is', 'am']),
        _c('My parents ___ having lunch.', ['are', 'is', 'am']),
        _c('The cat ___ sleeping.', ['is', 'are', 'am']),
        _c('We ___ waiting for you.', ['are', 'is', 'am']),
        _c('Ayşe and Ali ___ walking home.', ['are', 'is', 'am']),
        _c('It ___ getting dark.', ['is', 'are', 'am']),
      ],
      lesson: [
        LessonPage(
          'am / is / are + -ing',
          'İki parça gerekir: be fiili ve -ing almış fiil. I am, he/she/it is, you/we/they are.',
          examples: [
            ('I am working.', 'Çalışıyorum.'),
            ('She is working.', 'O çalışıyor.'),
            ('They are working.', 'Onlar çalışıyor.'),
          ],
          tip: 'I working yanlış. am unutulmaz: I am working.',
          say: 'İki parça: be ve -ing.',
        ),
      ],
    ),
    GrammarIsland(
      '-ing Spelling',
      StepKind.choice,
      '-ing eklerken yazım kuralları.',
      [
        _c('She is ___ a letter. (write)', ['writing', 'writeing', 'writting']),
        _c('He is ___ in the park. (run)', ['running', 'runing', 'runeing']),
        _c('They are ___ in the sea. (swim)', [
          'swimming',
          'swiming',
          'swimeing',
        ]),
        _c('I am ___ a cake. (make)', ['making', 'makeing', 'makking']),
        _c('We are ___ on the sofa. (sit)', ['sitting', 'siting', 'siteing']),
        _c('The boy is ___ down. (lie)', ['lying', 'lieing', 'liing']),
        _c('She is ___ English. (study)', ['studying', 'studing', 'studiing']),
        _c('He is ___ the door. (open)', ['opening', 'openning', 'opneing']),
      ],
      lesson: [
        LessonPage(
          'e düşer',
          'Fiil sessiz bir e ile bitiyorsa e atılır: make → making, write → writing. ie ile bitenlerde ie → y olur: lie → lying.',
          examples: [
            ('I am making tea.', 'Çay yapıyorum.'),
            ('He is lying on the sofa.', 'Kanepede uzanıyor.'),
          ],
          say: 'Sondaki e gider.',
        ),
        LessonPage(
          'Son harf çiftlenir',
          'Kısa fiillerde tek sesli + tek ünsüz varsa son harf iki kez yazılır: run → running, sit → sitting, swim → swimming.',
          examples: [
            ('She is running.', 'Koşuyor.'),
            ('We are sitting here.', 'Burada oturuyoruz.'),
          ],
          tip: 'y ile biten fiilde y kalır: studying, playing.',
          say: 'run, running: iki n!',
        ),
      ],
    ),
    GrammarIsland(
      'Not Now',
      StepKind.choice,
      'Olumsuz: am not, isn’t, aren’t.',
      [
        _c('I ___ sleeping.', ["am not", "isn't", "aren't"]),
        _c('She ___ listening to me.', ["isn't", "aren't", "don't"]),
        _c('They ___ working today.', ["aren't", "isn't", "don't"]),
        _c('It ___ raining now.', ["isn't", "aren't", "doesn't"]),
        _c('We ___ watching TV.', ["aren't", "isn't", "don't"]),
        _c("He isn't ___ his homework.", ['doing', 'do', 'does']),
        _c("You aren't ___ attention.", ['paying', 'pay', 'pays']),
        _c('My phone ___ working.', ["isn't", "doesn't", "aren't"]),
      ],
      lesson: [
        LessonPage(
          'not, be’den sonra',
          'Olumsuz yapmak için am, is, are sonrasına not eklenir. don’t ya da doesn’t kullanılmaz.',
          examples: [
            ('I am not sleeping.', 'Uyumuyorum.'),
            ("She isn't listening.", 'Dinlemiyor.'),
            ("They aren't coming.", 'Gelmiyorlar.'),
          ],
          tip: "amn't diye bir kısaltma kullanma: I'm not.",
          say: 'be varsa not yeter.',
        ),
      ],
    ),
    GrammarIsland(
      'Asking Now',
      StepKind.choice,
      'Soru: Am / Is / Are başa gelir.',
      [
        _c('___ you listening?', ['Are', 'Do', 'Is']),
        _c('___ he coming with us?', ['Is', 'Does', 'Are']),
        _c('What ___ you doing?', ['are', 'do', 'is']),
        _c('Where ___ she going?', ['is', 'does', 'are']),
        _c('___ they playing outside?', ['Are', 'Is', 'Do']),
        _c('Why ___ the baby crying?', ['is', 'are', 'does']),
        _c('Is it ___ now?', ['snowing', 'snow', 'snows']),
        _c('Am I ___ too fast?', ['speaking', 'speak', 'speaks']),
      ],
      lesson: [
        LessonPage(
          'be başa geçer',
          'Soru için am, is, are öznenin önüne alınır. Soru kelimesi en başa yazılır.',
          examples: [
            ('Are you coming?', 'Geliyor musun?'),
            ('Is she sleeping?', 'Uyuyor mu?'),
            ('What are you doing?', 'Ne yapıyorsun?'),
          ],
          say: 'Yer değiştir, soru olsun.',
        ),
      ],
    ),
    GrammarIsland(
      'Now or Always?',
      StepKind.choice,
      'Present Simple mı, Present Continuous mu?',
      [
        _c('I ___ coffee every morning.', ['drink', 'am drinking', 'drinking']),
        _c('Shh! I ___ to the radio.', ['am listening', 'listen', 'listens']),
        _c('She usually ___ by bus.', ['travels', 'is travelling', 'travel']),
        _c('Today she ___ by train.', ['is travelling', 'travels', 'travel']),
        _c('Water ___ at 100 degrees.', ['boils', 'is boiling', 'boil']),
        _c('Be careful! The water ___.', ['is boiling', 'boils', 'boil']),
        _c('I ___ the answer.', ['know', 'am knowing', 'knowing']),
        _c('He ___ a new car now.', ['wants', 'is wanting', 'want']),
      ],
      lesson: [
        LessonPage(
          'Hep mi, şimdi mi?',
          'Alışkanlık ve genel doğru: Present Simple. Şu anda ya da bu aralar geçici olan: Present Continuous.',
          examples: [
            ('I walk to work.', 'İşe yürüyerek giderim.'),
            ('Today I am taking a taxi.', 'Bugün taksiye biniyorum.'),
          ],
          say: 'Fark: alışkanlık mı, şu an mı?',
        ),
        LessonPage(
          '-ing sevmeyen fiiller',
          'Durum anlatan bazı fiiller genelde -ing almaz: know, like, love, want, need, understand.',
          examples: [
            ('I know her.', 'Onu tanıyorum.'),
            ('She wants a coffee.', 'Kahve istiyor.'),
          ],
          tip: 'I am knowing yanlış. Doğrusu: I know.',
          say: 'Türkçede -yor olsa da aldanma.',
        ),
      ],
    ),
    GrammarIsland(
      'These Days',
      StepKind.choice,
      'Bu aralar süren geçici işler.',
      [
        _c('I ___ a great novel this week.', ['am reading', 'read', 'reads']),
        _c('She ___ with friends this month.', ['is staying', 'stays', 'stay']),
        _c('Prices ___ these days.', ['are rising', 'rise', 'rises']),
        _c('He ___ Spanish this year.', ['is learning', 'learns', 'learn']),
        _c('We ___ on a new project at the moment.', [
          'are working',
          'work',
          'works',
        ]),
        _c('The weather ___ warmer.', ['is getting', 'gets', 'get']),
      ],
      lesson: [
        LessonPage(
          'Tam şu an olması gerekmez',
          'Bu hafta, bu ay gibi bir süre boyunca devam eden geçici işler de -ing alır. O anda yapıyor olman şart değil.',
          examples: [
            ('I am learning to drive.', 'Araba kullanmayı öğreniyorum.'),
            ('Prices are rising.', 'Fiyatlar artıyor.'),
          ],
          say: 'Bu aralar ne yapıyorsun?',
        ),
      ],
    ),
    GrammarIsland(
      'Listening',
      StepKind.listen,
      'Cümleyi dinle, duyduğunu seç.',
      [
        _l('She is cooking dinner.', [
          'She is cooking dinner.',
          'She cooks dinner.',
          'She is cooking lunch.',
        ]),
        _l('They are not coming today.', [
          'They are not coming today.',
          'They are coming today.',
          'They are not going today.',
        ]),
        _l('What are you doing?', [
          'What are you doing?',
          'What do you do?',
          'Where are you going?',
        ]),
        _l('I am waiting for the bus.', [
          'I am waiting for the bus.',
          'I am waiting for a bus.',
          'I wait for the bus.',
        ]),
        _l('Is he sleeping now?', [
          'Is he sleeping now?',
          'Is she sleeping now?',
          'Is he sweeping now?',
        ]),
        _l('We are having a great time.', [
          'We are having a great time.',
          'We have a great time.',
          'We are having a late time.',
        ]),
      ],
    ),
    GrammarIsland('Writing', StepKind.write, 'Fiilin -ing halini yaz.', [
      _w('I am ___ (read) a book.', ['reading'], tr: 'Kitap okuyorum.'),
      _w('She is ___ (write) an email.', ['writing'], tr: 'E-posta yazıyor.'),
      _w('He is ___ (run) fast.', ['running'], tr: 'Hızlı koşuyor.'),
      _w('They are ___ (swim).', ['swimming'], tr: 'Yüzüyorlar.'),
      _w('We are ___ (have) lunch.', ['having'], tr: 'Öğle yemeği yiyoruz.'),
      _w('___ you listening? (be)', ['are'], tr: 'Dinliyor musun?'),
      _w('It ___ raining. (be)', ['is'], tr: 'Yağmur yağıyor.'),
      _w('I ___ not joking. (be)', ['am'], tr: 'Şaka yapmıyorum.'),
    ]),
    GrammarIsland(
      'Word Order',
      StepKind.order,
      'Kelimeleri doğru sıraya diz.',
      [
        _o('I am learning English', 'İngilizce öğreniyorum.'),
        _o('She is talking on the phone', 'Telefonda konuşuyor.'),
        _o("They aren't watching the match", 'Maçı izlemiyorlar.'),
        _o('Are you having a good day', 'Günün iyi geçiyor mu?'),
        _o('What is he looking for', 'Ne arıyor?'),
        _o('We are moving to a new flat', 'Yeni bir daireye taşınıyoruz.'),
      ],
    ),
    GrammarIsland(
      'Final Test',
      StepKind.choice,
      'Evrenin son adası: karışık 10 soru. En az 8 doğru yapmadan evren bitmiş sayılmaz.',
      [],
      finale: true,
    ),
  ],
);
