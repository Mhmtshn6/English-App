// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final conditionalsWorld = GrammarWorld(
  "conditionals",
  "Conditionals",
  "if ile koşul cümleleri.",
  [
    GrammarIsland(
      "Zero and First",
      StepKind.choice,
      "Gerçek ve olası durumlar.",
      [
        _c("If it ___ tomorrow, we will cancel the picnic.", [
          "rains",
          "will rain",
          "rained will",
        ]),
        _c("If you study, you ___ the exam.", [
          "will pass",
          "passed",
          "would passed",
        ]),
        _c("I ___ you if I hear anything.", ["will tell", "told", "telling"]),
        _c("If you ___ red and blue, you get purple.", [
          "mix",
          "will mixing",
          "mixing",
        ]),
        _c("If she ___ hurry, she will be late.", [
          "doesn't",
          "won't",
          "isn't",
        ]),
        _c("We will walk ___ there is no bus.", ["if", "so", "but"]),
      ],
      lesson: [
        LessonPage(
          "Her zaman doğru",
          "Her seferinde aynı sonuç çıkıyorsa iki tarafta da Present Simple kullanılır.",
          examples: [
            ("If you heat ice, it melts.", "Buzu ısıtırsan erir."),
            ("If I drink coffee, I can't sleep.", "Kahve içersem uyuyamam."),
            ("Water freezes if it is very cold.", "Çok soğuksa su donar."),
          ],
          say: "Bilim köşesi!",
        ),
        LessonPage(
          "Olabilecek bir durum",
          "Gelecekte olabilecek şeyler: if + Present Simple, sonuç will + fiil. if tarafında will kullanılmaz.",
          examples: [
            ("If it rains, we will stay home.", "Yağmur yağarsa evde kalırız."),
            ("I will call you if I am late.", "Geç kalırsam seni ararım."),
            (
              "If you don't hurry, you'll miss it.",
              "Acele etmezsen kaçırırsın.",
            ),
          ],
          tip: "If cümlesi başta ise virgül konur.",
          say: "Olursa, olacak.",
        ),
      ],
    ),
    GrammarIsland(
      "Second",
      StepKind.choice,
      "Hayali durumlar.",
      [
        _c("If I ___ rich, I would buy an island.", ["were", "am", "will be"]),
        _c("If she had time, she ___ learn the piano.", [
          "would",
          "will",
          "did",
        ]),
        _c("What would you do if you ___ a lion?", ["saw", "see", "will see"]),
        _c("If I were you, I ___ apologise.", ["would", "will", "am"]),
        _c("He would help you if he ___ here.", ["were", "is", "would be"]),
        _c("If we lived by the sea, we ___ every day.", [
          "would swim",
          "will swim",
          "swam will",
        ]),
      ],
      lesson: [
        LessonPage(
          "Keşke olsa",
          "Gerçek olmayan ya da pek olası olmayan durum: if + Past Simple, sonuç would + fiil. Geçmiş biçim burada geçmiş anlamı vermez.",
          examples: [
            ("If I had money, I would travel.", "Param olsa gezerdim."),
            ("If I were you, I would wait.", "Yerinde olsam beklerdim."),
            ("What would you do if you won?", "Kazansan ne yapardın?"),
          ],
          tip: "If I were you en sık kalıptır.",
          say: "Hayal kur!",
        ),
      ],
    ),
    GrammarIsland(
      "Which One?",
      StepKind.choice,
      "Gerçek mi, hayal mi?",
      [
        _c("If the weather is nice tomorrow, we ___ out.", [
          "will go",
          "would go",
          "went",
        ]),
        _c("If I ___ fly, I would visit the clouds.", [
          "could",
          "can",
          "will can",
        ]),
        _c("If you eat that, you ___ be sick.", ["will", "would have", "did"]),
        _c("If dogs could talk, what ___ they say?", ["would", "will", "do"]),
        _c("I'll lend you my book if you ___ it back.", [
          "bring",
          "would bring",
          "will bring",
        ]),
        _c("If I were a bird, I ___ south.", [
          "would fly",
          "will fly",
          "fly will",
        ]),
      ],
      lesson: [
        LessonPage(
          "Birinci mi ikinci mi?",
          "Olma ihtimali gerçekse will, sadece hayalse would kullanılır. if tarafındaki zaman da buna göre seçilir.",
          examples: [
            ("If I see him, I'll say hello.", "Onu görürsem selam söylerim."),
            ("If I saw a ghost, I would run.", "Hayalet görsem kaçardım."),
          ],
          say: "İhtimale bak!",
        ),
      ],
    ),
    GrammarIsland(
      "When or If",
      StepKind.choice,
      "Kesin mi, olabilir mi?",
      [
        _c("___ I am eighteen, I will learn to drive. (kesin)", [
          "When",
          "If",
          "Unless",
        ]),
        _c("___ I win the lottery, I'll travel the world.", [
          "If",
          "When",
          "While",
        ]),
        _c("I'll text you when I ___ there.", ["get", "will get", "got"]),
        _c("If she ___ late, we will start without her.", [
          "is",
          "will be",
          "would be",
        ]),
        _c("The lights come on when it ___ dark.", ["gets", "will get", "got"]),
        _c("If you ___ hungry, there's soup on the table.", [
          "are",
          "will be",
          "would be",
        ]),
      ],
      lesson: [
        LessonPage(
          "if ile when farkı",
          "when olacağından emin olduğun şeyler, if ise olup olmayacağı belli olmayan şeyler için kullanılır. İkisinden sonra da will gelmez.",
          examples: [
            (
              "When I get home, I will call you.",
              "Eve varınca seni arayacağım.",
            ),
            (
              "If it rains, we will stay in.",
              "Yağmur yağarsa içeride kalacağız.",
            ),
            ("If you heat ice, it melts.", "Buzu ısıtırsan erir."),
          ],
          tip: "when I will arrive denmez.",
          say: "Emin misin?",
        ),
      ],
    ),
    GrammarIsland(
      "Unless",
      StepKind.choice,
      "Eğer ... -mazsa.",
      [
        _c("You won't pass ___ you study.", ["unless", "if", "when"]),
        _c("I'll be there ___ the bus is late. (geç kalmazsa)", [
          "unless",
          "if",
          "so",
        ]),
        _c("Unless you ___ now, you'll miss the train.", [
          "leave",
          "don't leave",
          "will leave",
        ]),
        _c("___ you don't eat, you will feel weak.", ["If", "Unless", "Or"]),
        _c("Don't call me ___ it's important.", [
          "unless",
          "if not is",
          "without",
        ]),
        _c("We'll have a picnic unless it ___.", [
          "rains",
          "doesn't rain",
          "will rain",
        ]),
      ],
      lesson: [
        LessonPage(
          "unless ne demek?",
          "unless, if not anlamına gelir. unless olan yan cümlede ayrıca not kullanılmaz.",
          examples: [
            (
              "You will be late unless you hurry.",
              "Acele etmezsen geç kalacaksın.",
            ),
            ("I won't go unless you come.", "Sen gelmezsen gitmem."),
            ("Unless it rains, we will walk.", "Yağmur yağmazsa yürüyeceğiz."),
          ],
          tip: "unless you don't denmez.",
          say: "İçinde olumsuzluk saklı.",
        ),
      ],
    ),
    GrammarIsland(
      "If I Were You",
      StepKind.choice,
      "Tavsiye verme.",
      [
        _c("If I ___ you, I would apologise.", ["were", "am", "will be"]),
        _c("If I were you, I ___ take that job.", ["would", "will", "am"]),
        _c("If I were you, I ___ eat so much sugar.", [
          "wouldn't",
          "won't",
          "don't",
        ]),
        _c("What ___ you do if you were me?", ["would", "will", "are"]),
        _c("If I were you, I would ___ a doctor.", ["see", "to see", "saw"]),
        _c("___ I were you, I'd wear a coat.", ["If", "When", "Unless"]),
      ],
      lesson: [
        LessonPage(
          "Yerinde olsam",
          "Tavsiye verirken If I were you, I would kalıbı kullanılır. Bu kalıpta I ile de were kullanmak yaygındır.",
          examples: [
            ("If I were you, I would rest.", "Yerinde olsam dinlenirdim."),
            (
              "If I were you, I wouldn't buy it.",
              "Yerinde olsam onu almazdım.",
            ),
            (
              "What would you do if you were me?",
              "Benim yerimde olsan ne yapardın?",
            ),
          ],
          say: "Akıl verme zamanı.",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("If it rains, I will stay here.", [
          "If it rains, I will stay here.",
          "If it rains, I would stay here.",
          "If it rained, I will stay here.",
        ]),
        _l("If you heat water, it boils.", [
          "If you heat water, it boils.",
          "If you eat water, it boils.",
          "If you heat water, it will boil.",
        ]),
        _l("I would help if I could.", [
          "I would help if I could.",
          "I will help if I can.",
          "I would help if I should.",
        ]),
        _l("If I were you, I would go.", [
          "If I were you, I would go.",
          "If I was with you, I would go.",
          "If I were you, I wouldn't go.",
        ]),
        _l("What would you do?", [
          "What would you do?",
          "What will you do?",
          "What would you buy?",
        ]),
        _l("She will come if you ask.", [
          "She will come if you ask.",
          "She would come if you asked.",
          "She will come if you act.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("If it ___ (snow), we will make a snowman.", [
          "snows",
        ], tr: "Kar yağarsa kardan adam yaparız."),
        _w("If you help me, I ___ help you.", [
          "will",
          "'ll",
        ], tr: "Bana yardım edersen ben de ederim."),
        _w("If I ___ (have) a car, I would drive you.", [
          "had",
        ], tr: "Arabam olsa seni bırakırdım."),
        _w("If I were you, I ___ not do it.", [
          "would",
        ], tr: "Yerinde olsam yapmazdım."),
        _w("We'll be late ___ we don't leave now. (eğer)", [
          "if",
        ], tr: "Şimdi çıkmazsak geç kalırız."),
        _w("If he ___ (be) taller, he could reach it.", [
          "were",
          "was",
        ], tr: "Daha uzun olsa yetişirdi."),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("If you call me I will come", "Beni ararsan gelirim."),
        _o("We will stay if it is sunny", "Güneşliyse kalacağız."),
        _o("If I had wings I would fly", "Kanatlarım olsa uçardım."),
        _o("What would you buy if you won", "Kazansan ne alırdın?"),
        _o("I would sleep more if I could", "Yapabilsem daha çok uyurdum."),
        _o("If you freeze water it becomes ice", "Suyu dondurursan buz olur."),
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
