// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final pastContinuousWorld = GrammarWorld(
  "past_continuous",
  "Past Continuous",
  "O sırada sürüyordu: I was working.",
  [
    GrammarIsland(
      "Was Doing",
      StepKind.choice,
      "was / were + fiil-ing.",
      [
        _c("At nine last night I ___ TV.", [
          "was watching",
          "watched was",
          "am watching",
        ]),
        _c("The children ___ in the garden all afternoon.", [
          "were playing",
          "was playing",
          "are play",
        ]),
        _c("It ___ when we went out.", [
          "was snowing",
          "were snowing",
          "snowing",
        ]),
        _c("What ___ you doing at six?", ["were", "was", "did"]),
        _c("She ___ not listening to the teacher.", ["was", "were", "did"]),
        _c("We ___ waiting for an hour.", ["were", "was", "are"]),
      ],
      lesson: [
        LessonPage(
          "O sırada ne oluyordu?",
          "Geçmişte bir anda sürmekte olan işi anlatır: was / were + -ing. Türkçedeki \"-yordu\" gibidir.",
          examples: [
            ("I was sleeping at midnight.", "Gece yarısı uyuyordum."),
            ("They were playing all morning.", "Bütün sabah oynuyorlardı."),
            ("It was raining.", "Yağmur yağıyordu."),
          ],
          tip: "I, he, she, it: was. Diğerleri: were.",
          say: "Geçmişin filmini durdur!",
        ),
      ],
    ),
    GrammarIsland(
      "When and While",
      StepKind.choice,
      "Uzun iş sürerken kısa bir iş olur.",
      [
        _c("I was having a shower when the phone ___.", [
          "rang",
          "was ringing",
          "rings",
        ]),
        _c("While I ___ home, I met Ali.", [
          "was walking",
          "walk",
          "walked to",
        ]),
        _c("She broke her arm while she ___.", [
          "was skiing",
          "skies",
          "skied was",
        ]),
        _c("We were eating when the lights ___ out.", [
          "went",
          "were going",
          "go",
        ]),
        _c("He ___ when I saw him.", ["was running", "runs", "is running"]),
        _c("___ I was reading, my brother was sleeping.", [
          "While",
          "When did",
          "During",
        ]),
      ],
      lesson: [
        LessonPage(
          "Sürerken bir şey oldu",
          "Uzun süren iş Past Continuous, araya giren kısa iş Past Simple olur. when genelde kısa işin, while uzun işin önüne gelir.",
          examples: [
            (
              "I was cooking when you called.",
              "Sen aradığında yemek yapıyordum.",
            ),
            (
              "While she was walking, she saw a fox.",
              "Yürürken bir tilki gördü.",
            ),
          ],
          tip: "Uzun: was doing. Kısa: did.",
          say: "Biri sürüyor, biri kesiyor.",
        ),
      ],
    ),
    GrammarIsland(
      "Story Time",
      StepKind.choice,
      "Hikâye anlatırken arka plan ve olay.",
      [
        _c("The birds ___ when I opened the window.", [
          "were singing",
          "sing",
          "are singing",
        ]),
        _c("She got up, washed and ___ breakfast.", [
          "had",
          "was having",
          "have",
        ]),
        _c("Everyone ___ when the singer arrived.", [
          "was dancing",
          "dances",
          "were dance",
        ]),
        _c("I ___ my keys while I was running.", [
          "lost",
          "was losing",
          "lose",
        ]),
        _c("While we ___ TV, someone knocked.", [
          "were watching",
          "watched is",
          "watch",
        ]),
        _c("He didn't hear you because he ___ to music.", [
          "was listening",
          "listens",
          "is listen",
        ]),
      ],
      lesson: [
        LessonPage(
          "Arka plan ve olaylar",
          "Hikâyede manzarayı ve süren durumu was / were + -ing anlatır; sırayla olan olayları Past Simple anlatır.",
          examples: [
            ("The sun was shining.", "Güneş parlıyordu."),
            ("Suddenly a dog appeared.", "Aniden bir köpek belirdi."),
          ],
          say: "Hikâye zamanı!",
        ),
      ],
    ),
    GrammarIsland(
      "Negatives and Questions",
      StepKind.choice,
      "wasn't doing, were you doing?",
      [
        _c("I ___ watching TV. I was reading.", [
          "wasn't",
          "weren't",
          "didn't",
        ]),
        _c("___ you sleeping at ten?", ["Were", "Was", "Did"]),
        _c("What ___ he doing in the garden?", ["was", "were", "did"]),
        _c("The boys ___ listening to the teacher.", [
          "weren't",
          "wasn't",
          "didn't",
        ]),
        _c("Was she ___ when you arrived?", ["cooking", "cook", "cooked"]),
        _c("Why ___ they laughing?", ["were", "was", "did"]),
      ],
      lesson: [
        LessonPage(
          "Sürmüyordu, sürüyor muydu?",
          "Olumsuzda was ve were sonrasına not gelir. Soruda was ya da were öznenin önüne geçer.",
          examples: [
            ("I wasn't sleeping.", "Uyumuyordum."),
            ("Were you working?", "Çalışıyor muydun?"),
            ("What was she doing?", "O ne yapıyordu?"),
          ],
          say: "Aynı kural, yine!",
        ),
      ],
    ),
    GrammarIsland(
      "Past Simple or Continuous",
      StepKind.choice,
      "Bitti mi, sürüyor muydu?",
      [
        _c("While I ___ dinner, the lights went out.", [
          "was cooking",
          "cooked",
          "cook",
        ]),
        _c("She ___ the door and left.", ["opened", "was opening", "opens"]),
        _c("We were playing football when it ___ to rain.", [
          "started",
          "was starting",
          "starts",
        ]),
        _c("At eight last night I ___ for my exam.", [
          "was studying",
          "study",
          "am studying",
        ]),
        _c("When he saw me, he ___.", ["smiled", "was smile", "smiles"]),
        _c("I ___ TV when you called.", [
          "was watching",
          "watch",
          "am watching",
        ]),
      ],
      lesson: [
        LessonPage(
          "İkisinden hangisi?",
          "Kısa ve biten olay için Past Simple, o sırada devam eden iş için Past Continuous kullanılır.",
          examples: [
            (
              "I was having a shower when the phone rang.",
              "Telefon çaldığında duş alıyordum.",
            ),
            ("He broke his arm yesterday.", "Dün kolunu kırdı."),
            ("It was raining all morning.", "Bütün sabah yağmur yağıyordu."),
          ],
          say: "Uzun iş mi, kısa olay mı?",
        ),
      ],
    ),
    GrammarIsland(
      "Spelling and Forms",
      StepKind.choice,
      "running, making, lying.",
      [
        _c("The dog was ___ around the table.", [
          "running",
          "runing",
          "runinng",
        ]),
        _c("He was ___ his bike home.", ["riding", "rideing", "ridding"]),
        _c("We were ___ by the pool.", ["lying", "lieing", "liing"]),
        _c("She was ___ in the sea.", ["swimming", "swiming", "swimmming"]),
        _c("They were ___ a new house.", ["building", "buildding", "buildng"]),
        _c("I was ___ to my friend.", ["writing", "writeing", "writting"]),
      ],
      lesson: [
        LessonPage(
          "-ing yazımı hatırlatma",
          "Sondaki sessiz e düşer: make, making. Kısa fiilde son harf ikiye katlanır: run, running. ie ile biten fiiller y alır: lie, lying.",
          examples: [
            ("He was making a cake.", "Pasta yapıyordu."),
            ("They were running in the park.", "Parkta koşuyorlardı."),
            ("She was lying on the sofa.", "Kanepede uzanıyordu."),
          ],
          say: "Harflere dikkat.",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("I was sleeping at midnight.", [
          "I was sleeping at midnight.",
          "I am sleeping at midnight.",
          "I was sweeping at midnight.",
        ]),
        _l("They were watching a match.", [
          "They were watching a match.",
          "They are watching a match.",
          "They were washing a match.",
        ]),
        _l("What were you doing?", [
          "What were you doing?",
          "What are you doing?",
          "Where were you going?",
        ]),
        _l("She was cooking when I called.", [
          "She was cooking when I called.",
          "She was cooking when I came.",
          "She cooked when I called.",
        ]),
        _l("It wasn't raining.", [
          "It wasn't raining.",
          "It was raining.",
          "It isn't raining.",
        ]),
        _l("We were walking in the park.", [
          "We were walking in the park.",
          "We were working in the park.",
          "We are walking in the park.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("I ___ reading at nine. (be)", ["was"], tr: "Dokuzda okuyordum."),
        _w("They ___ swimming. (be)", ["were"], tr: "Yüzüyorlardı."),
        _w("She was ___ (write) a letter.", [
          "writing",
        ], tr: "Mektup yazıyordu."),
        _w("He was ___ (run) fast.", ["running"], tr: "Hızlı koşuyordu."),
        _w("I was cooking when she ___. (arrive)", [
          "arrived",
        ], tr: "O geldiğinde yemek yapıyordum."),
        _w("___ you sleeping? (be)", ["were"], tr: "Uyuyor muydun?"),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("I was studying all evening", "Bütün akşam ders çalışıyordum."),
        _o("They were not listening to me", "Beni dinlemiyorlardı."),
        _o("What was she wearing", "Ne giyiyordu?"),
        _o("He called while I was driving", "Ben araba sürerken aradı."),
        _o("It was snowing this morning", "Bu sabah kar yağıyordu."),
        _o("Were you waiting for me", "Beni mi bekliyordun?"),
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
