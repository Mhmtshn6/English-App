// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final beWorld = GrammarWorld(
  "be",
  "Am, Is, Are",
  "Olmak fiili: I am, she is, they are.",
  [
    GrammarIsland(
      "Am, Is, Are",
      StepKind.choice,
      "Özneye göre am, is, are.",
      [
        _c("I ___ a teacher.", ["am", "is", "are"]),
        _c("She ___ from Ankara.", ["is", "am", "are"]),
        _c("We ___ very tired.", ["are", "is", "am"]),
        _c("The weather ___ nice today.", ["is", "are", "am"]),
        _c("My parents ___ at work.", ["are", "is", "am"]),
        _c("You ___ my best friend.", ["are", "is", "am"]),
      ],
      lesson: [
        LessonPage(
          "Olmak fiili nedir?",
          "İngilizcede \"-im, -sin, -dir\" eklerinin yerini am, is, are tutar. Cümlede başka fiil yoksa bunlardan biri mutlaka olur.",
          examples: [
            ("I am a student.", "Ben öğrenciyim."),
            ("She is happy.", "O mutlu."),
            ("They are at home.", "Onlar evde."),
          ],
          say: "En temel taş bu!",
        ),
        LessonPage(
          "Hangisi nereye?",
          "I → am. He, she, it ve tek isimler → is. You, we, they ve çoğul isimler → are.",
          examples: [
            ("He is a doctor.", "O doktor."),
            ("You are kind.", "Naziksin."),
            ("The books are new.", "Kitaplar yeni."),
          ],
          tip: "I is diye bir şey yok.",
          say: "Üç kutu gibi düşün.",
        ),
      ],
    ),
    GrammarIsland(
      "Not and Questions",
      StepKind.choice,
      "Olumsuz ve soru.",
      [
        _c("He ___ my brother. (olumsuz)", ["isn't", "aren't", "am not"]),
        _c("They ___ students. (olumsuz)", ["aren't", "isn't", "don't"]),
        _c("___ you hungry?", ["Are", "Is", "Do"]),
        _c("___ your father a driver?", ["Is", "Are", "Does"]),
        _c("I ___ angry. I'm just tired.", ["'m not", "isn't", "aren't"]),
        _c("___ the shops open?", ["Are", "Is", "Do"]),
      ],
      lesson: [
        LessonPage(
          "isn't ve aren't",
          "Olumsuz için am, is, are sonrasına not gelir: I'm not, isn't, aren't.",
          examples: [
            ("I am not hungry.", "Aç değilim."),
            ("He isn't here.", "Burada değil."),
            ("We aren't ready.", "Hazır değiliz."),
          ],
          say: "not eklemek yeter.",
        ),
        LessonPage(
          "Soru nasıl sorulur?",
          "am, is, are öznenin önüne geçer. Are you ready?",
          examples: [
            ("Are you OK?", "İyi misin?"),
            ("Is she a nurse?", "O hemşire mi?"),
            ("Am I late?", "Geç mi kaldım?"),
          ],
          say: "Yer değiştir, soru olsun.",
        ),
      ],
    ),
    GrammarIsland(
      "Wh- Words",
      StepKind.choice,
      "What, where, who, how old.",
      [
        _c("___ is your name?", ["What", "Where", "Who"]),
        _c("___ are you from?", ["Where", "What", "Who"]),
        _c("___ is that man? He is my uncle.", ["Who", "Where", "When"]),
        _c("___ old are you?", ["How", "What", "Who"]),
        _c("___ are you sad? Because I lost my key.", ["Why", "Where", "How"]),
        _c("Where ___ my keys?", ["are", "is", "am"]),
      ],
      lesson: [
        LessonPage(
          "Soru kelimeleri",
          "What (ne), Where (nerede), Who (kim), How (nasıl), How old (kaç yaşında), Why (neden). Soru kelimesi en başa yazılır.",
          examples: [
            ("What is your name?", "Adın ne?"),
            ("Where are you from?", "Nerelisin?"),
            ("How old is he?", "O kaç yaşında?"),
          ],
          tip: "Sıra: soru kelimesi + am/is/are + özne.",
          say: "Merak zamanı!",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("I am at home.", [
          "I am at home.",
          "I am at work.",
          "He is at home.",
        ]),
        _l("She isn't a doctor.", [
          "She isn't a doctor.",
          "She is a doctor.",
          "He isn't a doctor.",
        ]),
        _l("Are you ready?", [
          "Are you ready?",
          "Are we ready?",
          "Are you busy?",
        ]),
        _l("Where is the bank?", [
          "Where is the bank?",
          "Where is the park?",
          "Where are the banks?",
        ]),
        _l("They are very happy.", [
          "They are very happy.",
          "They are very hungry.",
          "We are very happy.",
        ]),
        _l("What is your job?", [
          "What is your job?",
          "What is your dog?",
          "Who is your boss?",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("I ___ from Turkey.", ["am", "'m"], tr: "Türkiyeliyim."),
        _w("She ___ a good singer. (be)", ["is"], tr: "O iyi bir şarkıcı."),
        _w("We ___ classmates. (be)", ["are"], tr: "Biz sınıf arkadaşıyız."),
        _w("___ you OK? (be)", ["are"], tr: "İyi misin?"),
        _w("He is ___ here. (olumsuz)", ["not"], tr: "O burada değil."),
        _w("___ is your birthday? (ne zaman)", [
          "when",
        ], tr: "Doğum günün ne zaman?"),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("I am a student", "Ben öğrenciyim."),
        _o("She is not at home", "O evde değil."),
        _o("Are they your friends", "Onlar senin arkadaşların mı?"),
        _o("Where are you from", "Nerelisin?"),
        _o("My brother is very tall", "Erkek kardeşim çok uzun."),
        _o("What is your phone number", "Telefon numaran ne?"),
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
