// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final possessivesWorld = GrammarWorld(
  "possessives",
  "Demonstratives and Possessives",
  "İşaret ve sahiplik: this, these, my, Ali's.",
  [
    GrammarIsland(
      "This and These",
      StepKind.choice,
      "Yakındakiler ve uzaktakiler.",
      [
        _c("___ is my bag here.", ["This", "These", "Those"]),
        _c("Look at ___ stars far away.", ["those", "this", "that"]),
        _c("___ are my shoes, right here.", ["These", "This", "That"]),
        _c("Who is ___ man over there?", ["that", "these", "those"]),
        _c("I like ___ flowers in my hand.", ["these", "this", "that"]),
        _c("___ was a great film.", ["That", "Those", "These"]),
      ],
      lesson: [
        LessonPage(
          "this, that, these, those",
          "this (bu) ve these (bunlar) yakındakiler; that (şu, o) ve those (şunlar) uzaktakiler içindir.",
          examples: [
            ("This is my phone.", "Bu benim telefonum."),
            ("That is a mountain.", "Şu bir dağ."),
            ("These are my keys.", "Bunlar benim anahtarlarım."),
            ("Those are birds.", "Şunlar kuş."),
          ],
          tip: "this/that tekil, these/those çoğul.",
          say: "Parmağınla göster!",
        ),
      ],
    ),
    GrammarIsland(
      "My and Your",
      StepKind.choice,
      "Kime ait: my, your, his, her.",
      [
        _c("I can't find ___ keys.", ["my", "me", "I"]),
        _c("He is washing ___ car.", ["his", "he", "him"]),
        _c("She lives with ___ parents.", ["her", "she", "hers"]),
        _c("We love ___ city.", ["our", "we", "us"]),
        _c("The students opened ___ books.", ["their", "they", "them"]),
        _c("The dog is eating ___ food.", ["its", "it's", "it"]),
      ],
      lesson: [
        LessonPage(
          "Sahiplik sıfatları",
          "I → my, you → your, he → his, she → her, it → its, we → our, they → their. İsimden önce gelir.",
          examples: [
            ("This is my house.", "Bu benim evim."),
            ("Ali loves his job.", "Ali işini sever."),
            ("Ayşe and her sister", "Ayşe ve kız kardeşi"),
            ("Our teacher is kind.", "Öğretmenimiz nazik."),
          ],
          tip: "his erkek için, her kadın için; sahibine bakılır.",
          say: "Benim, senin, onun.",
        ),
      ],
    ),
    GrammarIsland(
      "Apostrophe S",
      StepKind.choice,
      "Ali's car: kimin?",
      [
        _c("This is ___ room.", ["Ayşe's", "Ayşe", "Ayşes'"]),
        _c("My ___ names are Ali and Efe.", [
          "brothers'",
          "brother",
          "brotherses",
        ]),
        _c("The ___ toys are on the floor.", [
          "children's",
          "childrens'",
          "children",
        ]),
        _c("___ jacket is this? It's Murat's.", ["Whose", "Who", "Who's"]),
        _c("Is this pen yours? Yes, it is ___.", ["mine", "my", "me"]),
        _c("That is not my umbrella. It is ___.", ["hers", "her", "she"]),
      ],
      lesson: [
        LessonPage(
          "'s ile sahiplik",
          "İnsanlarda ve hayvanlarda sahipliği 's gösterir: Ali's car. Sonu s ile biten çoğulda sadece kesme gelir: my parents' house.",
          examples: [
            ("This is Ali's bike.", "Bu Ali'nin bisikleti."),
            ("my mother's garden", "annemin bahçesi"),
            ("the students' room", "öğrencilerin odası"),
          ],
          say: "Kesme işareti anahtar.",
        ),
        LessonPage(
          "Whose?",
          "Kime ait olduğunu sormak için Whose kullanılır. Cevap: It's mine, yours, his, hers.",
          examples: [
            ("Whose phone is this?", "Bu kimin telefonu?"),
            ("It's mine.", "Benim."),
            ("Is this yours?", "Bu senin mi?"),
          ],
          say: "Bu kimin?",
        ),
      ],
    ),
    GrammarIsland(
      "That and Those",
      StepKind.choice,
      "Uzaktaki şeyler.",
      [
        _c("Look at ___ star up there.", ["that", "this", "these"]),
        _c("___ mountains over there are very high.", [
          "Those",
          "These",
          "That",
        ]),
        _c("___ is my pen, here in my hand.", ["This", "That", "Those"]),
        _c("Who are ___ people across the street?", ["those", "that", "this"]),
        _c("___ shoes I am wearing are new.", ["These", "This", "That"]),
        _c("Is ___ your bag over there?", ["that", "these", "those"]),
      ],
      lesson: [
        LessonPage(
          "Yakın mı uzak mı?",
          "Yanındaki şey için this ve these, uzaktaki şey için that ve those kullanılır. That tekil, those çoğuldur.",
          examples: [
            ("That is my house.", "Şuradaki benim evim."),
            ("Those are my friends.", "Şunlar benim arkadaşlarım."),
            ("Is that your car?", "Şu araba senin mi?"),
          ],
          say: "Parmağınla göster!",
        ),
      ],
    ),
    GrammarIsland(
      "His, Her, Their",
      StepKind.choice,
      "Kimin olduğuna göre sahiplik.",
      [
        _c("Mert is washing ___ car.", ["his", "her", "their"]),
        _c("Zeynep forgot ___ keys.", ["her", "his", "its"]),
        _c("The students opened ___ books.", ["their", "his", "her"]),
        _c("The cat is licking ___ paw.", ["its", "it's", "their"]),
        _c("My wife and I love ___ garden.", ["our", "their", "her"]),
        _c("You should call ___ mother.", ["your", "you", "yours"]),
      ],
      lesson: [
        LessonPage(
          "Sahibine bak",
          "his erkek, her kadın, its hayvan ya da eşya, their birden fazla kişi içindir. Seçim sahip olana göre yapılır, sahip olunan şeye göre değil.",
          examples: [
            ("Ali loves his mother.", "Ali annesini seviyor."),
            ("Ayşe is with her brother.", "Ayşe erkek kardeşiyle."),
            ("They sold their car.", "Arabalarını sattılar."),
          ],
          tip: "its ile it's karışmasın: it's, it is demektir.",
          say: "Kimin? Ona bak.",
        ),
      ],
    ),
    GrammarIsland(
      "Mine and Yours",
      StepKind.choice,
      "Benimki, seninki.",
      [
        _c("This isn't my coat. ___ is black.", ["Mine", "My", "Me"]),
        _c("Is this ___ umbrella?", ["your", "yours", "you"]),
        _c("The blue bike is ___.", ["hers", "her", "she"]),
        _c("We paid for it. It's ___.", ["ours", "our", "us"]),
        _c("Their garden is bigger than ___.", ["ours", "our", "we"]),
        _c("Whose is this? It's ___.", ["his", "he", "him"]),
      ],
      lesson: [
        LessonPage(
          "mine, yours, hers",
          "İsmi tekrar söylememek için mine, yours, his, hers, ours, theirs kullanılır. Bunlardan sonra isim gelmez.",
          examples: [
            ("This book is mine.", "Bu kitap benim."),
            ("Is this pen yours?", "Bu kalem senin mi?"),
            ("That house is theirs.", "Şu ev onların."),
          ],
          tip: "mine bag denmez. my bag ya da mine denir.",
          say: "Tek başına durur.",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("This is my brother.", [
          "This is my brother.",
          "This is my mother.",
          "That is my brother.",
        ]),
        _l("Those are her shoes.", [
          "Those are her shoes.",
          "These are her shoes.",
          "Those are his shoes.",
        ]),
        _l("Whose bag is this?", [
          "Whose bag is this?",
          "Who is this?",
          "Whose bed is this?",
        ]),
        _l("Our house is very old.", [
          "Our house is very old.",
          "Your house is very old.",
          "Our house is very cold.",
        ]),
        _l("Ali's car is red.", [
          "Ali's car is red.",
          "Ali's cat is red.",
          "Ali has a red car.",
        ]),
        _l("It's not mine.", [
          "It's not mine.",
          "It's mine.",
          "It's not nine.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("___ are my friends. (bunlar)", [
          "these",
        ], tr: "Bunlar benim arkadaşlarım."),
        _w("Look at ___ bird! (şu, tekil)", ["that"], tr: "Şu kuşa bak!"),
        _w("I love ___ family. (benim)", ["my"], tr: "Ailemi seviyorum."),
        _w("She has ___ own room. (onun)", ["her"], tr: "Kendi odası var."),
        _w("This is my ___ office. (baba)", [
          "father's",
          "dad's",
        ], tr: "Bu babamın ofisi."),
        _w("___ is this coat? (kimin)", ["whose"], tr: "Bu mont kimin?"),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("This is my new phone", "Bu benim yeni telefonum."),
        _o("Those are their bags", "Şunlar onların çantaları."),
        _o("Whose car is this", "Bu kimin arabası?"),
        _o("His sister is a nurse", "Onun kız kardeşi hemşire."),
        _o("The red bike is mine", "Kırmızı bisiklet benim."),
        _o("Is that your dog", "Şu senin köpeğin mi?"),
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
