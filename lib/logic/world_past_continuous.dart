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
