// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final passiveWorld = GrammarWorld(
  "passive",
  "Passive Voice",
  "İşi yapan değil, yapılan önemli: is made, was built.",
  [
    GrammarIsland(
      "Present Passive",
      StepKind.choice,
      "am / is / are + V3.",
      [
        _c("This cheese ___ from goat's milk.", [
          "is made",
          "makes",
          "is make",
        ]),
        _c("Many languages ___ in India.", [
          "are spoken",
          "speak",
          "are speaking",
        ]),
        _c("The office ___ every evening.", [
          "is cleaned",
          "cleans",
          "is cleaning by",
        ]),
        _c("Football ___ all over the world.", [
          "is played",
          "plays",
          "is play",
        ]),
        _c("These cars are ___ in Japan.", ["made", "make", "making"]),
        _c("___ breakfast served here?", ["Is", "Does", "Has"]),
      ],
      lesson: [
        LessonPage(
          "Kim yaptığı önemli değilse",
          "Cümlede odak işi yapan değil, yapılan şeydir. am, is, are + fiilin üçüncü hali.",
          examples: [
            ("English is spoken here.", "Burada İngilizce konuşulur."),
            ("Olives are grown in Turkey.", "Türkiye'de zeytin yetiştirilir."),
            ("The room is cleaned every day.", "Oda her gün temizlenir."),
          ],
          tip: "be + V3.",
          say: "Odak değişti!",
        ),
      ],
    ),
    GrammarIsland(
      "Past Passive",
      StepKind.choice,
      "was / were + V3.",
      [
        _c("Our house ___ in 1990.", ["was built", "built", "was build"]),
        _c("The keys ___ under the seat.", [
          "were found",
          "found",
          "was found",
        ]),
        _c("This picture was painted ___ a child.", ["by", "from", "of"]),
        _c("When ___ the telephone invented?", ["was", "did", "were"]),
        _c("The thieves were ___ by the police.", [
          "caught",
          "catch",
          "catching",
        ]),
        _c("My bike was ___ last night.", ["stolen", "stole", "steal"]),
      ],
      lesson: [
        LessonPage(
          "Geçmişte yapıldı",
          "Geçmiş için was ya da were + V3 kullanılır. İşi yapanı söylemek gerekirse by ile eklenir.",
          examples: [
            ("The bridge was built in 1973.", "Köprü 1973'te yapıldı."),
            ("The windows were broken.", "Camlar kırıldı."),
            ("This song was written by my uncle.", "Bu şarkıyı amcam yazdı."),
          ],
          say: "Tarih dersi!",
        ),
      ],
    ),
    GrammarIsland(
      "Active or Passive",
      StepKind.choice,
      "Özne işi yapıyor mu, iş ona mı yapılıyor?",
      [
        _c("The postman ___ the letters every morning.", [
          "delivers",
          "is delivered",
          "delivered by",
        ]),
        _c("The letters ___ every morning.", [
          "are delivered",
          "deliver",
          "delivers",
        ]),
        _c("Someone ___ my phone yesterday.", [
          "took",
          "was taken",
          "is taken",
        ]),
        _c("My phone ___ yesterday.", ["was taken", "took", "taken was"]),
        _c("They ___ a new school here last year.", [
          "opened",
          "were opened",
          "was opened",
        ]),
        _c("A new school ___ here last year.", [
          "was opened",
          "opened by",
          "has open",
        ]),
      ],
      lesson: [
        LessonPage(
          "Hangisini seçmeli?",
          "Özne işi kendisi yapıyorsa düz (active), iş özneye yapılıyorsa edilgen (passive) cümle kurulur.",
          examples: [
            ("The chef cooks the soup.", "Aşçı çorbayı pişirir."),
            (
              "The soup is cooked by the chef.",
              "Çorba aşçı tarafından pişirilir.",
            ),
          ],
          say: "Kim kime ne yaptı?",
        ),
      ],
    ),
    GrammarIsland(
      "Past Participle",
      StepKind.choice,
      "Edilgen için üçüncü hal.",
      [
        _c("The book was ___ by a young writer.", [
          "written",
          "wrote",
          "write",
        ]),
        _c("Rice is ___ in China.", ["grown", "grew", "grow"]),
        _c("The thief was ___ last night.", ["caught", "catched", "catch"]),
        _c("These cakes are ___ every morning.", ["made", "maked", "make"]),
        _c("The bridge was ___ a hundred years ago.", [
          "built",
          "builded",
          "build",
        ]),
        _c("Spanish is ___ in many countries.", ["spoken", "spoke", "speak"]),
      ],
      lesson: [
        LessonPage(
          "Edilgenin yapı taşı",
          "Passive her zaman be ile fiilin üçüncü halinden oluşur. Düzenli fiiller -ed alır; make made, build built, write written, speak spoken gibi fiiller ezberlenir.",
          examples: [
            ("This house was built in 1950.", "Bu ev 1950'de yapıldı."),
            ("English is spoken here.", "Burada İngilizce konuşulur."),
            ("These bags are made in Italy.", "Bu çantalar İtalya'da yapılır."),
          ],
          say: "be + V3, hiç unutma.",
        ),
      ],
    ),
    GrammarIsland(
      "Negatives and Questions",
      StepKind.choice,
      "Edilgende olumsuz ve soru.",
      [
        _c("The food ___ cooked. It was raw.", ["wasn't", "didn't", "doesn't"]),
        _c("___ this car made in Japan?", ["Was", "Did", "Has"]),
        _c("Where ___ these photos taken?", ["were", "did", "was"]),
        _c("Credit cards ___ accepted here. Please pay cash.", [
          "aren't",
          "don't",
          "isn't",
        ]),
        _c("___ the letters sent yesterday?", ["Were", "Was", "Did"]),
        _c("When ___ the telephone invented?", ["was", "did", "is"]),
      ],
      lesson: [
        LessonPage(
          "Yapılmadı mı?",
          "Olumsuzda be fiilinden sonra not gelir. Soruda be fiili öznenin önüne geçer. do ya da did kullanılmaz.",
          examples: [
            ("The room wasn't cleaned.", "Oda temizlenmedi."),
            ("Is breakfast included?", "Kahvaltı dahil mi?"),
            ("When was it built?", "Ne zaman yapıldı?"),
          ],
          say: "did yok burada!",
        ),
      ],
    ),
    GrammarIsland(
      "By Whom",
      StepKind.choice,
      "Kim tarafından?",
      [
        _c("The picture was drawn ___ my little sister.", [
          "by",
          "with",
          "from",
        ]),
        _c("The bread was cut ___ a knife.", ["with", "by", "from"]),
        _c("Hamlet was written ___ Shakespeare.", ["by", "with", "of"]),
        _c("The ground was covered ___ snow.", ["with", "at", "to"]),
        _c("This phone was invented by ___.", ["them", "they", "their"]),
        _c("The match was watched ___ millions of people.", [
          "by",
          "with",
          "from",
        ]),
      ],
      lesson: [
        LessonPage(
          "by ile yapan kişi",
          "İşi kimin yaptığını söylemek istersek cümlenin sonuna by ile ekleriz. Kullanılan alet için with gelir.",
          examples: [
            ("The song was sung by a child.", "Şarkıyı bir çocuk söyledi."),
            ("The door was opened with a key.", "Kapı bir anahtarla açıldı."),
            ("It was painted by my aunt.", "Onu teyzem boyadı."),
          ],
          say: "Yapan kim?",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("This bread is made here.", [
          "This bread is made here.",
          "This bread was made here.",
          "This bread is made there.",
        ]),
        _l("The door was locked.", [
          "The door was locked.",
          "The door was looked.",
          "The door is locked.",
        ]),
        _l("English is taught in schools.", [
          "English is taught in schools.",
          "English is taught at school.",
          "English was taught in schools.",
        ]),
        _l("The film was directed by a woman.", [
          "The film was directed by a woman.",
          "The film was directed by women.",
          "The film is directed by a woman.",
        ]),
        _l("Were you invited to the party?", [
          "Were you invited to the party?",
          "Are you invited to the party?",
          "Were you invited to a party?",
        ]),
        _l("These shoes are made in Turkey.", [
          "These shoes are made in Turkey.",
          "Those shoes are made in Turkey.",
          "These shoes were made in Turkey.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("Tea ___ grown in Rize. (be)", [
          "is",
        ], tr: "Çay Rize'de yetiştirilir."),
        _w("The cars ___ repaired yesterday. (be)", [
          "were",
        ], tr: "Arabalar dün tamir edildi."),
        _w("The cake was ___ (eat).", ["eaten"], tr: "Pasta yendi."),
        _w("This book was ___ (write) in 1950.", [
          "written",
        ], tr: "Bu kitap 1950'de yazıldı."),
        _w("The song was sung ___ a child. (tarafından)", [
          "by",
        ], tr: "Şarkıyı bir çocuk söyledi."),
        _w("Dinner is ___ (serve) at seven.", [
          "served",
        ], tr: "Akşam yemeği yedide servis edilir."),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("Coffee is grown in Brazil", "Brezilya'da kahve yetiştirilir."),
        _o("The museum was closed yesterday", "Müze dün kapatıldı."),
        _o("My car is being washed", "Arabam yıkanıyor."),
        _o("These photos were taken by Ali", "Bu fotoğrafları Ali çekti."),
        _o("When was this house built", "Bu ev ne zaman yapıldı?"),
        _o("We were not told about it", "Bize bundan söz edilmedi."),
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
