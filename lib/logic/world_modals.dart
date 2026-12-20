// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final modalsWorld = GrammarWorld(
  "modals",
  "Modals and Used To",
  "must, have to, should, used to.",
  [
    GrammarIsland(
      "Must and Have To",
      StepKind.choice,
      "Zorunluluk.",
      [
        _c("You ___ park here. It's forbidden.", [
          "mustn't",
          "don't have to",
          "haven't to",
        ]),
        _c("It's Sunday. I ___ get up early.", [
          "don't have to",
          "mustn't",
          "hasn't to",
        ]),
        _c("She ___ to wear a uniform at work.", ["has", "must", "have"]),
        _c("We ___ be quiet in the library.", ["must", "have", "has"]),
        _c("___ you have to go now?", ["Do", "Must", "Are"]),
        _c("He must ___ his medicine.", ["take", "to take", "takes"]),
      ],
      lesson: [
        LessonPage(
          "must / have to",
          "İkisi de zorunluluk anlatır. must daha çok konuşanın kendi kararı ya da yazılı kural; have to dışarıdan gelen zorunluluk. he, she, it → has to.",
          examples: [
            ("You must wear a seat belt.", "Emniyet kemeri takmalısın."),
            ("I have to work tomorrow.", "Yarın çalışmak zorundayım."),
            ("She has to get up early.", "Erken kalkmak zorunda."),
          ],
          tip: "Ardından yalın fiil gelir.",
          say: "Mecburuz!",
        ),
        LessonPage(
          "mustn't ve don't have to",
          "mustn't \"yapma, yasak\" demektir. don't have to ise \"gerek yok, istersen yapabilirsin\" demektir.",
          examples: [
            ("You mustn't smoke here.", "Burada sigara içemezsin."),
            ("You don't have to come.", "Gelmek zorunda değilsin."),
          ],
          say: "İkisi çok farklı!",
        ),
      ],
    ),
    GrammarIsland(
      "Should",
      StepKind.choice,
      "Tavsiye.",
      [
        _c("You look tired. You ___ go to bed.", [
          "should",
          "shouldn't",
          "are",
        ]),
        _c("You ___ drink so much coffee.", [
          "shouldn't",
          "don't should",
          "aren't",
        ]),
        _c("What ___ I wear to the party?", ["should", "am", "do should"]),
        _c("She should ___ harder.", ["study", "to study", "studies"]),
        _c("I think you should ___ her.", ["call", "calling", "to call"]),
        _c("He has a cold. He ___ go swimming.", [
          "shouldn't",
          "should",
          "has to",
        ]),
      ],
      lesson: [
        LessonPage(
          "should / shouldn't",
          "Tavsiye ve görüş belirtir: \"-meli, iyi olur\". Zorunluluk değildir. Ardından yalın fiil gelir.",
          examples: [
            ("You should see a doctor.", "Bir doktora görünmelisin."),
            ("You shouldn't eat so fast.", "Bu kadar hızlı yememelisin."),
            ("What should I do?", "Ne yapmalıyım?"),
          ],
          tip: "should to yanlış.",
          say: "Bir fikrim var.",
        ),
      ],
    ),
    GrammarIsland(
      "Used To",
      StepKind.choice,
      "Eskiden yapardım.",
      [
        _c("I ___ smoke, but I stopped.", ["used to", "use to", "am used"]),
        _c("She didn't ___ like vegetables.", [
          "use to",
          "used to",
          "using to",
        ]),
        _c("Did you ___ have long hair?", ["use to", "used to", "uses to"]),
        _c("There used to ___ a park here.", ["be", "being", "is"]),
        _c("He used to ___ a taxi driver.", ["be", "was", "being"]),
        _c("Now I walk, but I ___ drive to work.", [
          "used to",
          "am used to",
          "use",
        ]),
      ],
      lesson: [
        LessonPage(
          "used to",
          "Eskiden düzenli yapılan ya da doğru olan ama artık olmayan şeyleri anlatır. Olumsuz ve soruda use to (d'siz) yazılır.",
          examples: [
            ("I used to play football.", "Eskiden futbol oynardım."),
            ("There used to be a cinema here.", "Burada eskiden sinema vardı."),
            ("Did you use to live here?", "Eskiden burada mı yaşardın?"),
          ],
          tip: "did varsa use to.",
          say: "Nostalji zamanı!",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("You must be careful.", [
          "You must be careful.",
          "You must be helpful.",
          "You may be careful.",
        ]),
        _l("You mustn't touch it.", [
          "You mustn't touch it.",
          "You must touch it.",
          "You mustn't teach it.",
        ]),
        _l("I don't have to work today.", [
          "I don't have to work today.",
          "I have to work today.",
          "I don't have to walk today.",
        ]),
        _l("You should drink more water.", [
          "You should drink more water.",
          "You shouldn't drink more water.",
          "You could drink more water.",
        ]),
        _l("We used to live in a village.", [
          "We used to live in a village.",
          "We use to live in a village.",
          "We used to live in a villa.",
        ]),
        _l("She has to leave now.", [
          "She has to leave now.",
          "She has to live now.",
          "She had to leave now.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("You ___ smoke here. (yasak)", [
          "mustn't",
          "must not",
        ], tr: "Burada sigara içemezsin."),
        _w("He ___ to work on Saturdays. (zorunda)", [
          "has",
        ], tr: "Cumartesi çalışmak zorunda."),
        _w("You ___ see this film. (tavsiye)", [
          "should",
        ], tr: "Bu filmi görmelisin."),
        _w("I ___ to have a dog. (eskiden)", [
          "used",
        ], tr: "Eskiden köpeğim vardı."),
        _w("You don't ___ to pay. (gerek yok)", [
          "have",
        ], tr: "Ödemen gerekmiyor."),
        _w("What ___ we do? (tavsiye sorusu)", [
          "should",
        ], tr: "Ne yapmalıyız?"),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("You should wear a warm coat", "Kalın bir mont giymelisin."),
        _o("We have to finish this today", "Bunu bugün bitirmek zorundayız."),
        _o("You mustn't use your phone", "Telefonunu kullanmamalısın."),
        _o("I used to hate coffee", "Eskiden kahveden nefret ederdim."),
        _o("Should I call a taxi", "Taksi çağırayım mı?"),
        _o(
          "She doesn't have to cook tonight",
          "Bu akşam yemek yapması gerekmiyor.",
        ),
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
