// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final presentPerfectWorld = GrammarWorld(
  "present_perfect",
  "Present Perfect",
  "have / has + V3: I have seen it.",
  [
    GrammarIsland(
      "Have You Ever?",
      StepKind.choice,
      "Deneyim: daha önce hiç.",
      [
        _c("I ___ never been to London.", ["have", "has", "am"]),
        _c("She has ___ three books.", ["written", "wrote", "write"]),
        _c("Have you ever ___ a horse?", ["ridden", "rode", "ride"]),
        _c("He ___ broken his leg twice.", ["has", "have", "is"]),
        _c("We have ___ that song before.", ["heard", "hear", "hearing"]),
        _c("___ your parents ever visited you here?", [
          "Have",
          "Has",
          "Did ever",
        ]),
      ],
      lesson: [
        LessonPage(
          "have / has + V3",
          "Geçmişte olup etkisi ya da deneyimi bugüne uzanan işleri anlatır. Fiilin üçüncü hali (V3) kullanılır. he, she, it → has.",
          examples: [
            ("I have seen this film.", "Bu filmi izledim."),
            ("She has visited Japan.", "Japonya'da bulunmuş."),
            ("Have you ever eaten sushi?", "Hiç suşi yedin mi?"),
          ],
          tip: "Ne zaman olduğu söylenmez.",
          say: "Köprü zamanı: dünden bugüne.",
        ),
      ],
    ),
    GrammarIsland(
      "For and Since",
      StepKind.choice,
      "Ne zamandır?",
      [
        _c("We have been friends ___ ten years.", ["for", "since", "from"]),
        _c("He has been ill ___ Monday.", ["since", "for", "ago"]),
        _c("How ___ have you lived here?", ["long", "much time", "far"]),
        _c("I ___ her since we were children.", [
          "have known",
          "know",
          "am knowing",
        ]),
        _c("They have waited ___ two hours.", ["for", "since", "during of"]),
        _c("She has had that car ___ 2019.", ["since", "for", "in"]),
      ],
      lesson: [
        LessonPage(
          "for ve since",
          "for bir süre (for two years), since başlangıç noktası (since 2020) bildirir. Hâlâ süren durumlarda Present Perfect kullanılır.",
          examples: [
            (
              "I have lived here for five years.",
              "Beş yıldır burada yaşıyorum.",
            ),
            (
              "She has worked there since May.",
              "Mayıstan beri orada çalışıyor.",
            ),
            ("How long have you known him?", "Onu ne zamandır tanıyorsun?"),
          ],
          tip: "\"... yıldır\" Türkçede şimdiki zaman, İngilizcede have + V3.",
          say: "Süre mi, başlangıç mı?",
        ),
      ],
    ),
    GrammarIsland(
      "Just, Already, Yet",
      StepKind.choice,
      "Az önce, çoktan, henüz.",
      [
        _c("I have ___ made some coffee. Want some?", ["just", "yet", "since"]),
        _c("Has the bus arrived ___?", ["yet", "already yet", "for"]),
        _c("She has ___ seen the film, so she won't come.", [
          "already",
          "yet",
          "since",
        ]),
        _c("I ___ him last night.", ["saw", "have seen", "seen"]),
        _c("My father has ___ to the shop. He'll be back soon.", [
          "gone",
          "been",
          "went",
        ]),
        _c("They ___ to Spain in 2018.", ["went", "have gone", "have been"]),
      ],
      lesson: [
        LessonPage(
          "just, already, yet",
          "just \"az önce\", already \"çoktan\" demektir ve have ile V3 arasına gelir. yet \"henüz\" demektir, soru ve olumsuzda sona gelir.",
          examples: [
            ("I have just arrived.", "Yeni geldim."),
            ("She has already eaten.", "Çoktan yedi."),
            ("Have you finished yet?", "Bitirdin mi?"),
          ],
          say: "Bitti mi, bitmedi mi?",
        ),
        LessonPage(
          "Past Simple'dan farkı",
          "Zaman belliyse (yesterday, last year, in 2010) Past Simple kullanılır. Belli değilse ya da süre bugüne uzanıyorsa Present Perfect.",
          examples: [
            ("I saw him yesterday.", "Onu dün gördüm."),
            ("I have seen him before.", "Onu daha önce gördüm."),
          ],
          say: "Tarih var mı yok mu?",
        ),
      ],
    ),
    GrammarIsland(
      "Irregular V3",
      StepKind.choice,
      "been, gone, seen, eaten.",
      [
        _c("I have never ___ sushi.", ["eaten", "ate", "eat"]),
        _c("She has ___ to work already.", ["gone", "went", "go"]),
        _c("Have you ever ___ a camel?", ["ridden", "rode", "ride"]),
        _c("They have ___ all the milk.", ["drunk", "drank", "drink"]),
        _c("He has ___ his wallet.", ["lost", "losed", "lose"]),
        _c("I've ___ her before.", ["seen", "saw", "see"]),
      ],
      lesson: [
        LessonPage(
          "Üçüncü hal",
          "Present Perfect, have ya da has ile fiilin üçüncü halini ister. Düzensiz fiiller ezberlenir: go gone, see seen, eat eaten, write written, do done.",
          examples: [
            ("I have seen this film.", "Bu filmi gördüm."),
            ("She has written a letter.", "Bir mektup yazdı."),
            ("We have done our work.", "İşimizi yaptık."),
          ],
          tip: "I have went denmez.",
          say: "V3 listesi!",
        ),
      ],
    ),
    GrammarIsland(
      "Negatives and Questions",
      StepKind.choice,
      "haven't, hasn't, Have you?",
      [
        _c("She ___ arrived yet.", ["hasn't", "haven't", "doesn't"]),
        _c("___ you finished your homework?", ["Have", "Has", "Do"]),
        _c("___ your brother ever visited London?", ["Has", "Have", "Did"]),
        _c("We ___ seen him since Monday.", ["haven't", "hasn't", "don't"]),
        _c("Has it stopped raining? Yes, it ___.", ["has", "have", "is"]),
        _c("How long ___ you lived here?", ["have", "has", "are"]),
      ],
      lesson: [
        LessonPage(
          "Perfect olumsuz ve soru",
          "Olumsuzda haven't ya da hasn't, soruda Have ya da Has öznenin önüne geçer. Kısa cevapta yine have, has kullanılır.",
          examples: [
            ("I haven't finished yet.", "Daha bitirmedim."),
            ("Has he called you?", "Seni aradı mı?"),
            ("Have you had lunch?", "Öğle yemeği yedin mi?"),
          ],
          say: "do gerekmez!",
        ),
      ],
    ),
    GrammarIsland(
      "Gone or Been",
      StepKind.choice,
      "Gitti mi, gidip geldi mi?",
      [
        _c("Ali isn't in the office. He has ___ home.", ["gone", "been", "go"]),
        _c("I have ___ to Japan twice. It was great.", [
          "been",
          "gone",
          "went",
        ]),
        _c("Where is Mum? She has ___ to the market.", [
          "gone",
          "been",
          "goes",
        ]),
        _c("Have you ever ___ to Cappadocia?", ["been", "gone", "went"]),
        _c("You're back! Where have you ___?", ["been", "gone", "went"]),
        _c("They have ___ on holiday. Their house is empty.", [
          "gone",
          "been",
          "went",
        ]),
      ],
      lesson: [
        LessonPage(
          "gone ile been farkı",
          "has gone, gitti ve hâlâ orada demektir. has been, gidip geri döndü demektir.",
          examples: [
            ("She has gone to Paris.", "Paris'e gitti, şu an orada."),
            ("She has been to Paris.", "Paris'te bulunmuşluğu var."),
            ("I have been to the shop.", "Dükkana gidip geldim."),
          ],
          say: "Geri geldi mi?",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("Have you ever been to Paris?", [
          "Have you ever been to Paris?",
          "Have you ever been to a party?",
          "Did you go to Paris?",
        ]),
        _l("I have lost my keys.", [
          "I have lost my keys.",
          "I lost my keys.",
          "I have left my keys.",
        ]),
        _l("She has just left.", [
          "She has just left.",
          "She has just lived.",
          "She just left.",
        ]),
        _l("We haven't finished yet.", [
          "We haven't finished yet.",
          "We have finished.",
          "We haven't started yet.",
        ]),
        _l("He has worked here since June.", [
          "He has worked here since June.",
          "He has worked here since July.",
          "He worked here in June.",
        ]),
        _l("I have known her for years.", [
          "I have known her for years.",
          "I have known her for hours.",
          "I knew her for years.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("She has ___ (see) that film.", ["seen"], tr: "O filmi izledi."),
        _w("I have ___ (be) to Rome.", ["been"], tr: "Roma'da bulundum."),
        _w("He ___ finished his work. (have)", ["has"], tr: "İşini bitirdi."),
        _w("We have lived here ___ 2021.", [
          "since",
        ], tr: "2021'den beri burada yaşıyoruz."),
        _w("I have studied ___ three hours.", [
          "for",
        ], tr: "Üç saattir çalışıyorum."),
        _w("Have you done it ___? (henüz)", ["yet"], tr: "Yaptın mı?"),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("I have never seen snow", "Hiç kar görmedim."),
        _o("Have you finished your homework yet", "Ödevini bitirdin mi?"),
        _o("She has lived here for a year", "Bir yıldır burada yaşıyor."),
        _o("They have already bought the tickets", "Biletleri çoktan aldılar."),
        _o("How long have you been here", "Ne zamandır buradasın?"),
        _o("He has just gone out", "Az önce dışarı çıktı."),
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
