// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final relativesTagsWorld = GrammarWorld(
  "relatives_tags",
  "Relatives and Tags",
  "who, which, where ve \"değil mi?\" soruları.",
  [
    GrammarIsland(
      "Who, Which, Where",
      StepKind.choice,
      "İki cümleyi bağla.",
      [
        _c("She is the doctor ___ helped me.", ["who", "which", "where"]),
        _c("This is the key ___ opens the door.", ["which", "who", "where"]),
        _c("That's the town ___ I was born.", ["where", "which", "who"]),
        _c("I have a friend ___ father is a pilot.", ["whose", "who", "who's"]),
        _c("The film ___ we watched was long.", ["that", "who", "where"]),
        _c("Do you know the people ___ live next door?", [
          "who",
          "which",
          "whose",
        ]),
      ],
      lesson: [
        LessonPage(
          "Kim, hangi şey, neresi",
          "who insanlar, which şeyler ve hayvanlar, where yerler için kullanılır. that çoğu zaman who ya da which yerine geçer.",
          examples: [
            ("The man who lives here is a chef.", "Burada oturan adam aşçı."),
            ("This is the phone which I bought.", "Bu aldığım telefon."),
            ("That's the café where we met.", "Tanıştığımız kafe orası."),
          ],
          say: "Cümleleri yapıştır!",
        ),
        LessonPage(
          "whose",
          "whose sahiplik bildirir: \"onun ... olan\". Ardından isim gelir.",
          examples: [
            (
              "I know a man whose dog can dance.",
              "Köpeği dans edebilen bir adam tanıyorum.",
            ),
            (
              "She is the writer whose book I love.",
              "Kitabını sevdiğim yazar o.",
            ),
          ],
          say: "Kimin?",
        ),
      ],
    ),
    GrammarIsland(
      "Question Tags",
      StepKind.choice,
      "... değil mi?",
      [
        _c("It's cold today, ___?", ["isn't it", "is it", "doesn't it"]),
        _c("You can drive, ___?", ["can't you", "don't you", "can you"]),
        _c("She doesn't eat meat, ___?", ["does she", "doesn't she", "is she"]),
        _c("They went home, ___?", [
          "didn't they",
          "don't they",
          "weren't they",
        ]),
        _c("You haven't seen my bag, ___?", [
          "have you",
          "haven't you",
          "did you",
        ]),
        _c("He will come, ___?", ["won't he", "will he", "doesn't he"]),
      ],
      lesson: [
        LessonPage(
          "Cümle olumluysa ek olumsuz",
          "Cümlenin sonuna küçük soru eklenir. Olumlu cümleye olumsuz ek, olumsuz cümleye olumlu ek gelir. Yardımcı fiil aynı kalır.",
          examples: [
            ("You're Ali, aren't you?", "Sen Ali'sin, değil mi?"),
            ("She can swim, can't she?", "Yüzebiliyor, değil mi?"),
            ("It isn't far, is it?", "Uzak değil, değil mi?"),
          ],
          tip: "Ekte zamir kullanılır.",
          say: "Onay iste!",
        ),
        LessonPage(
          "Yardımcı fiil yoksa",
          "Cümlede be, can, will gibi bir yardımcı yoksa ekte do, does ya da did kullanılır.",
          examples: [
            ("You like tea, don't you?", "Çay seversin, değil mi?"),
            ("They left, didn't they?", "Gittiler, değil mi?"),
          ],
          say: "do devreye girer.",
        ),
      ],
    ),
    GrammarIsland(
      "Which Is Right?",
      StepKind.choice,
      "Karışık bağlama soruları.",
      [
        _c("My car, ___ is very old, still runs.", ["which", "that", "who"]),
        _c("Our teacher, ___ is from Bursa, is kind.", [
          "who",
          "that",
          "which",
        ]),
        _c("This is the hotel ___ we stayed.", ["where", "which", "who"]),
        _c("He is the man ___ car is outside.", ["whose", "who's", "which"]),
        _c("You were there, ___?", ["weren't you", "wasn't you", "didn't you"]),
        _c("Let's go, ___?", ["shall we", "don't we", "aren't we"]),
      ],
      lesson: [
        LessonPage(
          "Virgüle dikkat",
          "Ek bilgi veren cümlecik virgülle ayrılır ve orada that kullanılmaz: My brother, who lives in Izmir, is a nurse.",
          examples: [
            (
              "Ankara, which is the capital, is big.",
              "Başkent olan Ankara büyüktür.",
            ),
            (
              "My mum, who is 60, runs every day.",
              "60 yaşındaki annem her gün koşar.",
            ),
          ],
          say: "Virgül varsa that yok.",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("She's the girl who sings.", [
          "She's the girl who sings.",
          "She's the girl who swims.",
          "She's a girl who sings.",
        ]),
        _l("This is the house where I grew up.", [
          "This is the house where I grew up.",
          "This is the house which I grew up.",
          "This is the horse where I grew up.",
        ]),
        _l("You're tired, aren't you?", [
          "You're tired, aren't you?",
          "You're tired, are you?",
          "You were tired, weren't you?",
        ]),
        _l("He doesn't drive, does he?", [
          "He doesn't drive, does he?",
          "He doesn't drive, is he?",
          "He doesn't dive, does he?",
        ]),
        _l("I know a man whose son is famous.", [
          "I know a man whose son is famous.",
          "I know a man who is famous.",
          "I know a man whose sun is famous.",
        ]),
        _l("The book that you gave me is great.", [
          "The book that you gave me is great.",
          "The book that you gave me is late.",
          "The bag that you gave me is great.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("The woman ___ called you is my aunt.", [
          "who",
          "that",
        ], tr: "Seni arayan kadın teyzem."),
        _w("This is the park ___ we play. (yer)", [
          "where",
        ], tr: "Oynadığımız park bu."),
        _w("I have a neighbour ___ cat is huge.", [
          "whose",
        ], tr: "Kedisi kocaman bir komşum var."),
        _w("It's a lovely day, ___ it?", [
          "isn't",
        ], tr: "Güzel bir gün, değil mi?"),
        _w("You don't smoke, ___ you?", [
          "do",
        ], tr: "Sigara içmiyorsun, değil mi?"),
        _w("She was angry, ___ she?", ["wasn't"], tr: "Kızgındı, değil mi?"),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o(
          "The man who lives upstairs is noisy",
          "Üst katta oturan adam gürültülü.",
        ),
        _o("This is the song which I like", "Sevdiğim şarkı bu."),
        _o("That is the school where she works", "Çalıştığı okul orası."),
        _o("You can help me can't you", "Bana yardım edebilirsin, değil mi?"),
        _o(
          "I know a boy whose father cooks",
          "Babası yemek yapan bir çocuk tanıyorum.",
        ),
        _o("They didn't come did they", "Gelmediler, değil mi?"),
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
