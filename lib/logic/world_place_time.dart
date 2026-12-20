// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final placeTimeWorld = GrammarWorld(
  "place_time",
  "Prepositions and Imperatives",
  "in, on, at ve emir cümleleri.",
  [
    GrammarIsland(
      "Where Is It?",
      StepKind.choice,
      "Yer bildiren kelimeler.",
      [
        _c("The milk is ___ the fridge.", ["in", "on", "under"]),
        _c("Your phone is ___ the table.", ["on", "in", "between"]),
        _c("The shoes are ___ the bed, on the floor.", ["under", "on", "in"]),
        _c("The bank is ___ the café and the school.", [
          "between",
          "under",
          "in",
        ]),
        _c("He lives ___ London.", ["in", "on", "under"]),
        _c("The car is parked ___ front of the house.", ["in", "on", "at"]),
      ],
      lesson: [
        LessonPage(
          "Yer edatları",
          "in (içinde), on (üstünde), under (altında), next to (yanında), between (arasında), behind (arkasında), in front of (önünde).",
          examples: [
            ("The cat is under the bed.", "Kedi yatağın altında."),
            ("The key is on the table.", "Anahtar masanın üstünde."),
            ("I sit next to Ali.", "Ali'nin yanında otururum."),
          ],
          say: "Saklambaç oynayalım!",
        ),
      ],
    ),
    GrammarIsland(
      "In, On, At",
      StepKind.choice,
      "Zaman: in May, on Monday, at five.",
      [
        _c("The film starts ___ eight o'clock.", ["at", "on", "in"]),
        _c("We don't work ___ Sundays.", ["on", "in", "at"]),
        _c("My birthday is ___ June.", ["in", "on", "at"]),
        _c("I can't sleep ___ night.", ["at", "on", "in"]),
        _c("The wedding is ___ 5 May.", ["on", "in", "at"]),
        _c("It often snows ___ winter.", ["in", "on", "at"]),
      ],
      lesson: [
        LessonPage(
          "Zaman edatları",
          "at saat ve night için; on günler ve tarihler için; in aylar, yıllar, mevsimler ve sabah/öğleden sonra/akşam için.",
          examples: [
            ("The class starts at nine.", "Ders dokuzda başlar."),
            ("See you on Friday.", "Cuma görüşürüz."),
            ("I was born in May.", "Mayısta doğdum."),
            ("We relax in the evening.", "Akşamları dinleniriz."),
          ],
          say: "Küçükten büyüğe: at, on, in.",
        ),
      ],
    ),
    GrammarIsland(
      "Imperatives",
      StepKind.choice,
      "Emir ve yönlendirme.",
      [
        _c("___ quiet, please. The baby is sleeping.", ["Be", "Are", "Being"]),
        _c("___ touch that. It's hot.", ["Don't", "Not", "No"]),
        _c("___ your name here.", ["Write", "Writes", "Writing"]),
        _c("___ go to the park. It's sunny.", ["Let's", "Let", "Lets"]),
        _c("Don't ___ your keys.", ["forget", "forgets", "forgetting"]),
        _c("___ straight on, then turn right.", ["Go", "Goes", "Going"]),
      ],
      lesson: [
        LessonPage(
          "Emir cümlesi",
          "Özne yazılmaz, fiilin yalın haliyle başlanır. Olumsuzda Don't gelir. please eklemek nazik yapar.",
          examples: [
            ("Open the window, please.", "Pencereyi aç lütfen."),
            ("Don't be late.", "Geç kalma."),
            ("Turn left.", "Sola dön."),
          ],
          say: "Haydi komut ver!",
        ),
      ],
    ),
    GrammarIsland(
      "Next to, Between, Behind",
      StepKind.choice,
      "Konum anlatan diğer kelimeler.",
      [
        _c("The shop is ___ the bank and the café.", [
          "between",
          "next",
          "behind",
        ]),
        _c("She is standing next ___ the window.", ["to", "of", "at"]),
        _c("The garden is in front ___ the house.", ["of", "to", "at"]),
        _c("I can't see you. You are ___ the tree.", [
          "behind",
          "between",
          "in front",
        ]),
        _c("We sit face to face. You sit ___ me.", [
          "opposite",
          "between",
          "behind",
        ]),
        _c("The lamp is ___ to the bed.", ["next", "beside", "between"]),
      ],
      lesson: [
        LessonPage(
          "Nerede tam olarak?",
          "next to yanında, between iki şeyin arasında, behind arkasında, in front of önünde, opposite karşısında demektir.",
          examples: [
            ("The bank is next to the school.", "Banka okulun yanında."),
            (
              "He is sitting between Ali and Can.",
              "Ali ile Can'ın arasında oturuyor.",
            ),
            ("The car is in front of the house.", "Araba evin önünde."),
          ],
          say: "Haritayı gözünde canlandır.",
        ),
      ],
    ),
    GrammarIsland(
      "Movement",
      StepKind.choice,
      "into, out of, up, down, across.",
      [
        _c("He took his phone out ___ his pocket.", ["of", "from to", "at"]),
        _c("The children ran ___ the classroom.", ["into", "onto", "at"]),
        _c("Let's go ___ the cinema tonight.", ["to", "at", "in"]),
        _c("I'm tired. I want to go ___.", ["home", "to home", "at home to"]),
        _c("We swam ___ the river to the other side.", [
          "across",
          "between",
          "at",
        ]),
        _c("Walk ___ the stairs to the top floor.", ["up", "down", "on to"]),
      ],
      lesson: [
        LessonPage(
          "Bir yere doğru hareket",
          "to bir yere gidişi, into içeri girişi, out of dışarı çıkışı, across karşıdan karşıya geçişi anlatır. home kelimesinin önüne to gelmez.",
          examples: [
            ("I go to school by bus.", "Okula otobüsle giderim."),
            ("The cat jumped into the box.", "Kedi kutunun içine atladı."),
            ("She walked across the street.", "Caddenin karşısına yürüdü."),
          ],
          tip: "go to home denmez.",
          say: "Hareket varsa bunlar!",
        ),
      ],
    ),
    GrammarIsland(
      "Time Mix",
      StepKind.choice,
      "in, on, at bir arada.",
      [
        _c("My birthday is ___ 5 June.", ["on", "in", "at"]),
        _c("It snows a lot ___ winter.", ["in", "on", "at"]),
        _c("I usually sleep ___ midnight.", ["at", "in", "on"]),
        _c("I have a test ___ Monday morning.", ["on", "in", "at"]),
        _c("He moved here ___ 2020.", ["in", "on", "at"]),
        _c("We are going on holiday ___ week. (gelecek)", [
          "next",
          "on next",
          "in next",
        ]),
      ],
      lesson: [
        LessonPage(
          "Saat, gün, ay",
          "Saatler için at, günler ve tarihler için on, aylar, yıllar ve mevsimler için in kullanılır. this, next, last, every ile bu kelimeler kullanılmaz.",
          examples: [
            ("The film starts at eight.", "Film sekizde başlıyor."),
            ("I was born in May.", "Mayıs'ta doğdum."),
            ("We meet on Friday evening.", "Cuma akşamı buluşuyoruz."),
          ],
          tip: "on next Monday denmez.",
          say: "Küçükten büyüğe: at, on, in.",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("The book is on the chair.", [
          "The book is on the chair.",
          "The book is under the chair.",
          "The book is on the stairs.",
        ]),
        _l("I get up at seven.", [
          "I get up at seven.",
          "I get up at eleven.",
          "I get up on Sunday.",
        ]),
        _l("Don't open the door.", [
          "Don't open the door.",
          "Open the door.",
          "Don't open the drawer.",
        ]),
        _l("Turn left at the bank.", [
          "Turn left at the bank.",
          "Turn right at the bank.",
          "Turn left at the park.",
        ]),
        _l("She was born in April.", [
          "She was born in April.",
          "She was born in August.",
          "She was born on Friday.",
        ]),
        _l("The dog is behind the sofa.", [
          "The dog is behind the sofa.",
          "The dog is beside the sofa.",
          "The dog is on the sofa.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("The meeting is ___ Monday.", ["on"], tr: "Toplantı pazartesi."),
        _w("I drink coffee ___ the morning.", [
          "in",
        ], tr: "Sabahları kahve içerim."),
        _w("We have lunch ___ one o'clock.", [
          "at",
        ], tr: "Saat birde öğle yemeği yeriz."),
        _w("The cat is ___ the box. (içinde)", [
          "in",
          "inside",
        ], tr: "Kedi kutunun içinde."),
        _w("___ run in the house! (yapma)", [
          "don't",
          "do not",
        ], tr: "Evde koşma!"),
        _w("The picture is ___ the wall. (üstünde, asılı)", [
          "on",
        ], tr: "Resim duvarda."),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("The keys are on the table", "Anahtarlar masanın üstünde."),
        _o("Please close the window", "Lütfen pencereyi kapat."),
        _o("Don't use your phone here", "Burada telefonunu kullanma."),
        _o("We meet on Friday evening", "Cuma akşamı buluşuyoruz."),
        _o("The school is next to the park", "Okul parkın yanında."),
        _o("Let's play a game", "Hadi bir oyun oynayalım."),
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
