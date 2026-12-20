// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final verbPatternsWorld = GrammarWorld(
  "verb_patterns",
  "Verb Patterns",
  "to mu -ing mi, ve -ed / -ing sıfatları.",
  [
    GrammarIsland(
      "To + Verb",
      StepKind.choice,
      "Amaç ve to alan fiiller.",
      [
        _c("I went to the market ___ some fruit.", [
          "to buy",
          "for buy",
          "buying to",
        ]),
        _c("She wants ___ a pilot.", ["to be", "being", "be"]),
        _c("We decided ___ a taxi.", ["to take", "taking", "take"]),
        _c("He is learning ___.", ["to drive", "driving to", "drive"]),
        _c("I'd like ___ a table for two.", ["to book", "booking", "book"]),
        _c("They promised ___ on time.", ["to come", "coming", "come"]),
      ],
      lesson: [
        LessonPage(
          "Amaç bildirme",
          "Bir şeyi neden yaptığını to + fiil ile söylersin: I went out to buy bread. \"for buy\" denmez.",
          examples: [
            ("I came here to learn.", "Buraya öğrenmek için geldim."),
            ("She called to say thanks.", "Teşekkür etmek için aradı."),
          ],
          say: "Neden? Cevap to ile.",
        ),
        LessonPage(
          "to alan fiiller",
          "want, decide, hope, plan, need, learn, promise gibi fiillerden sonra to + fiil gelir.",
          examples: [
            ("I want to travel.", "Seyahat etmek istiyorum."),
            ("We decided to stay.", "Kalmaya karar verdik."),
          ],
          say: "İstek ve plan fiilleri.",
        ),
      ],
    ),
    GrammarIsland(
      "Verb + -ing",
      StepKind.choice,
      "-ing alan fiiller.",
      [
        _c("I enjoy ___ to music.", ["listening", "to listen", "listen"]),
        _c("Have you finished ___ the report?", [
          "writing",
          "to write",
          "write",
        ]),
        _c("Would you mind ___ the window?", ["closing", "to close", "close"]),
        _c("She is good at ___.", ["drawing", "to draw", "draw"]),
        _c("He avoids ___ late.", ["eating", "to eat", "eat"]),
        _c("They kept ___ all night.", ["singing", "to sing", "sang"]),
      ],
      lesson: [
        LessonPage(
          "-ing alan fiiller",
          "enjoy, finish, mind, avoid, keep, suggest gibi fiillerden sonra fiil -ing alır. like ve love da çoğunlukla -ing ile kullanılır.",
          examples: [
            ("I enjoy swimming.", "Yüzmekten keyif alırım."),
            ("Have you finished reading?", "Okumayı bitirdin mi?"),
            ("Do you mind waiting?", "Beklemen sorun olur mu?"),
          ],
          say: "Zevk fiilleri -ing sever.",
        ),
      ],
    ),
    GrammarIsland(
      "-ed or -ing",
      StepKind.choice,
      "bored mu boring mi?",
      [
        _c("The lesson was very ___.", ["boring", "bored", "bore"]),
        _c("I'm ___. Let's do something.", ["bored", "boring", "bore"]),
        _c("We were ___ by the news.", ["surprised", "surprising", "surprise"]),
        _c("It was a ___ day at work.", ["tiring", "tired", "tire"]),
        _c("Are you ___ in art?", ["interested", "interesting", "interest"]),
        _c("The ending was ___.", ["amazing", "amazed", "amaze"]),
      ],
      lesson: [
        LessonPage(
          "Hissetmek ve hissettirmek",
          "-ed kişinin ne hissettiğini, -ing o hissi veren şeyi anlatır: I am bored. The film is boring.",
          examples: [
            ("I am interested in history.", "Tarihe ilgi duyuyorum."),
            ("History is interesting.", "Tarih ilginçtir."),
            ("The kids are excited.", "Çocuklar heyecanlı."),
          ],
          say: "Sen mi sıkıldın, film mi sıkıcı?",
        ),
      ],
    ),
    GrammarIsland(
      "Like, Love, Enjoy",
      StepKind.choice,
      "Sevdiklerini anlatma.",
      [
        _c("We enjoy ___ in the sea.", ["swimming", "to swim", "swim"]),
        _c("I'd like ___ home now.", ["to go", "going", "go"]),
        _c("My father doesn't mind ___ the dishes.", [
          "washing",
          "to wash",
          "wash",
        ]),
        _c("Would you like ___ with us?", ["to come", "coming", "come"]),
        _c("She finished ___ her report.", ["writing", "to write", "write"]),
        _c("They love ___ video games.", ["playing", "play", "played"]),
      ],
      lesson: [
        LessonPage(
          "Sevmek ve -ing",
          "enjoy sonrasında mutlaka -ing gelir. like, love, hate sonrasında -ing çok yaygındır. would like ise to ister.",
          examples: [
            ("I enjoy reading.", "Okumaktan keyif alırım."),
            ("She loves dancing.", "Dans etmeyi çok sever."),
            ("I would like to dance.", "Dans etmek istiyorum."),
          ],
          tip: "I enjoy to read denmez.",
          say: "Neyi seversin?",
        ),
      ],
    ),
    GrammarIsland(
      "Verb + Object + To",
      StepKind.choice,
      "Birinden bir şey istemek.",
      [
        _c("I want him ___ the truth.", ["to tell", "tell", "telling"]),
        _c("She asked me ___ the window.", ["to close", "close", "closing"]),
        _c("The teacher told us ___ talk.", ["not to", "to not be", "don't"]),
        _c("My parents let me ___ out late.", ["stay", "to stay", "staying"]),
        _c("This song makes me ___ happy.", ["feel", "to feel", "feeling"]),
        _c("Do you want ___ help you?", ["me to", "that I", "I to"]),
      ],
      lesson: [
        LessonPage(
          "want me to",
          "want, ask, tell, would like fiillerinden sonra kişi ve to ile fiil gelebilir. Olumsuzda not to kullanılır. make ve let sonrasında to yoktur.",
          examples: [
            ("I want you to stay.", "Kalmanı istiyorum."),
            ("He asked me to help.", "Benden yardım etmemi istedi."),
            ("My mum let me go.", "Annem gitmeme izin verdi."),
          ],
          tip: "I want that you come denmez.",
          say: "Kim yapacak?",
        ),
      ],
    ),
    GrammarIsland(
      "Stop, Remember, Try",
      StepKind.choice,
      "Anlamı değiştiren fiiller.",
      [
        _c("I was tired, so I stopped ___ a rest. (dinlenmek için)", [
          "to have",
          "having",
          "had",
        ]),
        _c("Please stop ___ so much noise.", ["making", "to make", "make"]),
        _c("Don't forget ___ the lights when you leave.", [
          "to turn off",
          "turning off",
          "turn off",
        ]),
        _c("I remember ___ this film years ago.", [
          "watching",
          "to watch",
          "watch",
        ]),
        _c("He tried ___ the heavy box, but he couldn't.", [
          "to lift",
          "lift",
          "lifted",
        ]),
        _c("She kept ___ until she was tired.", ["running", "to run", "run"]),
      ],
      lesson: [
        LessonPage(
          "to mu -ing mi fark eder",
          "stop smoking sigarayı bırakmak, stop to smoke sigara içmek için durmaktır. remember to unutmadan yapmak, remember -ing yaptığını hatırlamaktır.",
          examples: [
            ("He stopped smoking.", "Sigarayı bıraktı."),
            ("He stopped to drink water.", "Su içmek için durdu."),
            ("Remember to lock the door.", "Kapıyı kilitlemeyi unutma."),
          ],
          say: "Anlam değişiyor!",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("I want to go home.", [
          "I want to go home.",
          "I went to go home.",
          "I want to grow home.",
        ]),
        _l("She enjoys cooking.", [
          "She enjoys cooking.",
          "She enjoys looking.",
          "She enjoyed cooking.",
        ]),
        _l("We stopped to have a coffee.", [
          "We stopped to have a coffee.",
          "We stopped having coffee.",
          "We shopped to have a coffee.",
        ]),
        _l("The film was boring.", [
          "The film was boring.",
          "The film was bored.",
          "The film was roaring.",
        ]),
        _l("I'm interested in science.", [
          "I'm interested in science.",
          "I'm interesting in science.",
          "I'm interested in silence.",
        ]),
        _l("Do you mind waiting here?", [
          "Do you mind waiting here?",
          "Do you mind working here?",
          "Do you mind waiting there?",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("I hope ___ see you soon.", [
          "to",
        ], tr: "Yakında görüşmeyi umuyorum."),
        _w("He enjoys ___ (play) chess.", [
          "playing",
        ], tr: "Satranç oynamayı sever."),
        _w("She decided ___ (leave).", [
          "to leave",
        ], tr: "Ayrılmaya karar verdi."),
        _w("We finished ___ (eat) at nine.", [
          "eating",
        ], tr: "Yemeği dokuzda bitirdik."),
        _w("I am very ___ (tire). Good night.", ["tired"], tr: "Çok yorgunum."),
        _w("This book is really ___ (interest).", [
          "interesting",
        ], tr: "Bu kitap çok ilginç."),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("I need to talk to you", "Seninle konuşmam lazım."),
        _o("They enjoy walking in the rain", "Yağmurda yürümeyi severler."),
        _o("She went out to buy milk", "Süt almak için çıktı."),
        _o("We are excited about the trip", "Gezi için heyecanlıyız."),
        _o("Would you like to join us", "Bize katılmak ister misin?"),
        _o("He is tired of waiting", "Beklemekten bıktı."),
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
