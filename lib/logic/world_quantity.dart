// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final quantityWorld = GrammarWorld(
  "quantity",
  "Countables and Quantity",
  "some, any, much, many, a few, a little.",
  [
    GrammarIsland(
      "Countable or Not",
      StepKind.choice,
      "Sayılır mı, sayılmaz mı?",
      [
        _c("I need some ___.", ["advice", "advices", "an advice"]),
        _c("She bought two ___ of bread.", ["loaves", "breads", "breadses"]),
        _c("There is a lot of ___ in the bag.", ["money", "moneys", "a money"]),
        _c("Can I have a ___ of water?", ["glass", "piece", "slice"]),
        _c("He gave me useful ___.", [
          "information",
          "informations",
          "an information",
        ]),
        _c("We have three ___ left.", ["eggs", "egg", "a egg"]),
      ],
      lesson: [
        LessonPage(
          "Sayılan ve sayılmayan",
          "Tek tek sayabildiğin isimler sayılabilir (apple). Su, para, pirinç, bilgi gibi olanlar sayılamaz: a ya da -s almaz.",
          examples: [
            ("an apple, two apples", "bir elma, iki elma"),
            ("some water", "biraz su"),
            ("I need some information.", "Biraz bilgiye ihtiyacım var."),
          ],
          tip: "money, water, information, advice, bread sayılamaz.",
          say: "Say bakalım!",
        ),
      ],
    ),
    GrammarIsland(
      "Some and Any",
      StepKind.choice,
      "Olumlu: some. Olumsuz ve soru: any.",
      [
        _c("There are ___ oranges in the fridge.", ["some", "any", "much"]),
        _c("We haven't got ___ milk.", ["any", "some", "a"]),
        _c("Are there ___ questions?", ["any", "much", "a"]),
        _c("Would you like ___ coffee?", ["some", "a", "many"]),
        _c("I didn't buy ___.", ["anything", "something", "nothing"]),
        _c("I can see ___ at the door.", ["someone", "somewhere", "any"]),
      ],
      lesson: [
        LessonPage(
          "some / any",
          "Olumlu cümlede some, olumsuz ve soruda any kullanılır. İkram ve ricada soru da some alabilir.",
          examples: [
            ("I have some friends here.", "Burada birkaç arkadaşım var."),
            ("There isn't any sugar.", "Hiç şeker yok."),
            ("Would you like some tea?", "Çay ister misin?"),
          ],
          say: "Biraz mı, hiç mi?",
        ),
      ],
    ),
    GrammarIsland(
      "Much, Many, A Few",
      StepKind.choice,
      "Çok ve az.",
      [
        _c("How ___ brothers do you have?", ["many", "much", "any"]),
        _c("How ___ water do you drink?", ["much", "many", "few"]),
        _c("I have ___ good friends.", ["a few", "a little", "much"]),
        _c("There is only ___ sugar left.", ["a little", "a few", "many"]),
        _c("He doesn't earn ___ money.", ["much", "many", "few"]),
        _c("We saw ___ birds in the park.", ["a lot of", "much", "a little"]),
      ],
      lesson: [
        LessonPage(
          "much ve many",
          "many sayılanlarla, much sayılmayanlarla; ikisi de daha çok soru ve olumsuzda. Olumlu cümlede a lot of daha doğaldır.",
          examples: [
            ("How many people are there?", "Kaç kişi var?"),
            ("We don't have much time.", "Çok vaktimiz yok."),
            ("She reads a lot of books.", "Çok kitap okur."),
          ],
          tip: "How many + çoğul, How much + sayılamayan.",
          say: "Ne kadar, kaç tane?",
        ),
        LessonPage(
          "a few ve a little",
          "a few (birkaç) sayılanlarla, a little (biraz) sayılmayanlarla. a olmadan few / little \"neredeyse hiç\" anlamına gelir.",
          examples: [
            ("I have a few coins.", "Birkaç bozukluğum var."),
            ("Add a little salt.", "Biraz tuz ekle."),
          ],
          say: "Az ama var.",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("Is there any milk?", [
          "Is there any milk?",
          "Is there any silk?",
          "Are there any milks?",
        ]),
        _l("How much is this shirt?", [
          "How much is this shirt?",
          "How many are these shirts?",
          "How much is this skirt?",
        ]),
        _l("I need a little help.", [
          "I need a little help.",
          "I need a little milk.",
          "I need little help.",
        ]),
        _l("She has a few questions.", [
          "She has a few questions.",
          "She has few questions.",
          "She has a new question.",
        ]),
        _l("There aren't many people.", [
          "There aren't many people.",
          "There are many people.",
          "There isn't much people.",
        ]),
        _l("Would you like some bread?", [
          "Would you like some bread?",
          "Would you like some butter?",
          "Would you like a bread?",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("I'd like ___ water, please.", [
          "some",
          "a little",
        ], tr: "Biraz su istiyorum."),
        _w("We don't have ___ eggs. (hiç)", ["any"], tr: "Hiç yumurtamız yok."),
        _w("How ___ books are there?", ["many"], tr: "Kaç kitap var?"),
        _w("How ___ time do we have?", ["much"], tr: "Ne kadar vaktimiz var?"),
        _w("I have a ___ friends in Izmir. (birkaç)", [
          "few",
        ], tr: "İzmir'de birkaç arkadaşım var."),
        _w("Just a ___ sugar, please. (biraz)", [
          "little",
        ], tr: "Biraz şeker lütfen."),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("There is some cheese in the fridge", "Dolapta biraz peynir var."),
        _o("We do not have much money", "Çok paramız yok."),
        _o("How many students are there", "Kaç öğrenci var?"),
        _o("Do you have any sisters", "Kız kardeşin var mı?"),
        _o("Can I have a little milk", "Biraz süt alabilir miyim?"),
        _o("He knows a lot of people", "Çok insan tanır."),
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
