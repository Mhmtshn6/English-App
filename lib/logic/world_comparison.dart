// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final comparisonWorld = GrammarWorld(
  "comparison",
  "Comparatives and Superlatives",
  "taller, more expensive, the best.",
  [
    GrammarIsland(
      "Comparatives",
      StepKind.choice,
      "İki şeyi karşılaştır: -er, more.",
      [
        _c("A plane is ___ than a train.", ["faster", "more fast", "fastest"]),
        _c("This book is ___ than that one.", [
          "more interesting",
          "interestinger",
          "most interesting",
        ]),
        _c("My bag is ___ than yours.", ["heavier", "more heavy", "heavyer"]),
        _c("Summer is ___ than spring.", ["hotter", "hoter", "more hot"]),
        _c("She is older ___ her brother.", ["than", "that", "then"]),
        _c("English is ___ difficult than I thought.", [
          "more",
          "most",
          "much than",
        ]),
      ],
      lesson: [
        LessonPage(
          "-er than / more than",
          "Kısa sıfata -er (tall → taller), uzun sıfata more (more expensive) gelir. Karşılaştırılan than ile söylenir.",
          examples: [
            ("Ali is taller than me.", "Ali benden uzun."),
            ("This bag is more expensive.", "Bu çanta daha pahalı."),
            ("Today is colder than yesterday.", "Bugün dünden soğuk."),
          ],
          tip: "Tek heceli: -er. Üç hece ve üstü: more.",
          say: "Hangisi daha?",
        ),
      ],
    ),
    GrammarIsland(
      "Superlatives",
      StepKind.choice,
      "En: the -est, the most.",
      [
        _c("Everest is the ___ mountain in the world.", [
          "highest",
          "higher",
          "most high",
        ]),
        _c("This is the ___ film I know.", [
          "most exciting",
          "excitingest",
          "more exciting",
        ]),
        _c("He is the ___ student in our class.", [
          "youngest",
          "younger",
          "most young",
        ]),
        _c("It was ___ best day of my life.", ["the", "a", "an"]),
        _c("August is the ___ month here.", ["hottest", "hotter", "most hot"]),
        _c("Who is the richest person ___ the world?", ["in", "than", "from"]),
      ],
      lesson: [
        LessonPage(
          "the -est / the most",
          "Bir grubun en'i için kısa sıfata the ...-est, uzun sıfata the most gelir.",
          examples: [
            ("He is the tallest in the class.", "Sınıfın en uzunu."),
            ("It is the most beautiful city.", "En güzel şehir."),
            ("This is the cheapest phone.", "En ucuz telefon bu."),
          ],
          tip: "Başına the unutma.",
          say: "Şampiyon kim?",
        ),
      ],
    ),
    GrammarIsland(
      "Good, Better, Best",
      StepKind.choice,
      "Düzensizler ve as ... as.",
      [
        _c("Your idea is ___ than mine.", ["better", "gooder", "more good"]),
        _c("That was the ___ meal I've ever had.", [
          "worst",
          "baddest",
          "worse",
        ]),
        _c("My house is ___ from school than yours.", [
          "further",
          "more far",
          "farest",
        ]),
        _c("He is as ___ as his father.", ["tall", "taller", "tallest"]),
        _c("This test isn't as hard ___ the last one.", [
          "as",
          "than",
          "like as",
        ]),
        _c("Of all the songs, I like this one ___.", [
          "the most",
          "the more",
          "most than",
        ]),
      ],
      lesson: [
        LessonPage(
          "Düzensiz sıfatlar",
          "good → better → best; bad → worse → worst; far → further → furthest; many / much → more → most.",
          examples: [
            ("My English is better now.", "İngilizcem artık daha iyi."),
            ("This is the worst weather.", "Bu en kötü hava."),
          ],
          tip: "more better yanlış.",
          say: "Bunlar kuralı bozar.",
        ),
        LessonPage(
          "as ... as",
          "İki şey eşitse as + sıfat + as; eşit değilse not as ... as kullanılır.",
          examples: [
            ("She is as tall as me.", "Benim kadar uzun."),
            ("It isn't as cold as yesterday.", "Dünkü kadar soğuk değil."),
          ],
          say: "Aynı seviyede!",
        ),
      ],
    ),
    GrammarIsland(
      "Spelling Rules",
      StepKind.choice,
      "bigger, happier, nicest.",
      [
        _c("An elephant is ___ than a horse.", ["bigger", "biger", "more big"]),
        _c("This exercise is ___ than that one.", [
          "easier",
          "easyer",
          "more easy",
        ]),
        _c("Summer is ___ than spring.", ["hotter", "hoter", "more hot"]),
        _c("Your house is ___ than mine.", ["nicer", "niceer", "more nice"]),
        _c("It is the ___ day of the year.", [
          "longest",
          "longgest",
          "most long",
        ]),
        _c("He is the ___ student in class.", [
          "laziest",
          "lazyest",
          "most lazy",
        ]),
      ],
      lesson: [
        LessonPage(
          "Sıfata ek nasıl gelir?",
          "Kısa sıfata -er ve -est gelir. e ile bitene sadece r, y ile biten y harfini i yapar, kısa sessiz harf çiftlenir: big, bigger.",
          examples: [
            ("My bag is bigger than yours.", "Çantam seninkinden büyük."),
            ("Today is hotter than yesterday.", "Bugün dünden sıcak."),
            ("She is the happiest girl here.", "Buradaki en mutlu kız o."),
          ],
          say: "Harf oyunu!",
        ),
      ],
    ),
    GrammarIsland(
      "Less and Least",
      StepKind.choice,
      "Daha az, en az.",
      [
        _c("A bike is ___ expensive than a car.", ["less", "least", "fewer"]),
        _c("This is the ___ difficult question of all.", [
          "least",
          "less",
          "lesser",
        ]),
        _c("The second test was less ___ than the first.", [
          "difficult",
          "more difficult",
          "most difficult",
        ]),
        _c("I drink less coffee ___ my father.", ["than", "as", "that"]),
        _c("Of all the seats, this is the ___ comfortable.", [
          "least",
          "less",
          "little",
        ]),
        _c("Walking is less ___ than cycling.", [
          "tiring",
          "more tiring",
          "tiringer",
        ]),
      ],
      lesson: [
        LessonPage(
          "less ve the least",
          "Daha az demek için less ... than, en az demek için the least kullanılır. Sıfat ek almaz.",
          examples: [
            (
              "This film is less interesting than the book.",
              "Bu film kitaptan daha az ilginç.",
            ),
            ("It is the least expensive hotel.", "En az pahalı otel bu."),
            ("I have less time than you.", "Senden daha az zamanım var."),
          ],
          tip: "less cheaper denmez.",
          say: "Tersine çevir.",
        ),
      ],
    ),
    GrammarIsland(
      "Comparison Mix",
      StepKind.choice,
      "Hepsi bir arada.",
      [
        _c("She runs faster ___ me.", ["than", "as", "then"]),
        _c("It's ___ best film I know.", ["the", "a", "than"]),
        _c("My phone is as ___ as yours.", ["good", "better", "best"]),
        _c("January is ___ than April here.", ["colder", "coldest", "cold"]),
        _c("Who is the ___ person in your family?", ["oldest", "older", "old"]),
        _c("This road is ___ dangerous than that one.", [
          "more",
          "most",
          "much as",
        ]),
      ],
      lesson: [
        LessonPage(
          "İki mi, hepsi mi?",
          "İki şeyi karşılaştırırken comparative ve than, bir grubun içinden birini seçerken the ve superlative kullanılır.",
          examples: [
            ("Ali is taller than Can.", "Ali Can'dan uzun."),
            ("Ali is the tallest in the family.", "Ali ailedeki en uzun kişi."),
            ("Ali is as tall as his father.", "Ali babası kadar uzun."),
          ],
          say: "Kaç şey var?",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("She is taller than her sister.", [
          "She is taller than her sister.",
          "She is smaller than her sister.",
          "She is taller than his sister.",
        ]),
        _l("It is the biggest city here.", [
          "It is the biggest city here.",
          "It is a big city here.",
          "It is the busiest city here.",
        ]),
        _l("This one is more expensive.", [
          "This one is more expensive.",
          "This one is very expensive.",
          "This one is most expensive.",
        ]),
        _l("My English is getting better.", [
          "My English is getting better.",
          "My English is getting worse.",
          "My English is getting batter.",
        ]),
        _l("He is as old as me.", [
          "He is as old as me.",
          "He is older than me.",
          "He is as cold as me.",
        ]),
        _l("That was the worst day.", [
          "That was the worst day.",
          "That was the first day.",
          "That was the best day.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("An elephant is ___ (big) than a cat.", [
          "bigger",
        ], tr: "Fil kediden büyüktür."),
        _w("This exam was ___ (easy) than the first.", [
          "easier",
        ], tr: "Bu sınav ilkinden kolaydı."),
        _w("She is the ___ (good) singer here.", [
          "best",
        ], tr: "Buradaki en iyi şarkıcı."),
        _w("Today is ___ (bad) than yesterday.", [
          "worse",
        ], tr: "Bugün dünden kötü."),
        _w("It is the ___ expensive car. (en)", [
          "most",
        ], tr: "En pahalı araba."),
        _w("I am not as fast ___ you.", [
          "as",
        ], tr: "Senin kadar hızlı değilim."),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("My dog is smaller than yours", "Köpeğim seninkinden küçük."),
        _o("This is the best pizza in town", "Şehirdeki en iyi pizza bu."),
        _o("Are you older than your brother", "Kardeşinden büyük müsün?"),
        _o("The blue car is more expensive", "Mavi araba daha pahalı."),
        _o("He is as strong as his father", "Babası kadar güçlü."),
        _o("It was the coldest night of winter", "Kışın en soğuk gecesiydi."),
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
