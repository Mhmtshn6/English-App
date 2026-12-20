// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final haveCanWorld = GrammarWorld(
  "have_can",
  "Have, Can, There Is",
  "Sahip olmak, yapabilmek, var olmak.",
  [
    GrammarIsland(
      "Have and Has",
      StepKind.choice,
      "Sahip olmak: have, has, have got.",
      [
        _c("My brother ___ a new job.", ["has", "have", "having"]),
        _c("We ___ two children.", ["have", "has", "haves"]),
        _c("Does she ___ a dog?", ["have", "has", "had got"]),
        _c("___ you got any money?", ["Have", "Do", "Has"]),
        _c("I ___ got a car. (olumsuz)", ["haven't", "don't", "hasn't"]),
        _c("He doesn't ___ time.", ["have", "has", "having"]),
      ],
      lesson: [
        LessonPage(
          "have / has",
          "I, you, we, they → have. He, she, it → has. Olumsuz ve soruda do / does yardımcı olur.",
          examples: [
            ("I have a bike.", "Bir bisikletim var."),
            ("She has two cats.", "İki kedisi var."),
            ("Do you have a pen?", "Kalemin var mı?"),
          ],
          say: "Neyin var senin?",
        ),
        LessonPage(
          "have got",
          "Konuşma dilinde sahiplik için have got / has got da denir. Soruda Have başa geçer, olumsuzda haven't got.",
          examples: [
            ("I've got a cold.", "Nezle oldum."),
            ("Have you got a minute?", "Bir dakikan var mı?"),
            ("He hasn't got a brother.", "Erkek kardeşi yok."),
          ],
          say: "Aynı anlam, başka kalıp.",
        ),
      ],
    ),
    GrammarIsland(
      "Can",
      StepKind.choice,
      "Yetenek, izin ve rica.",
      [
        _c("She can ___ three languages.", ["speak", "speaks", "to speak"]),
        _c("I ___ cook, so I eat out. (olumsuz)", [
          "can't",
          "don't can",
          "am not can",
        ]),
        _c("___ I open the window?", ["Can", "Am", "Have"]),
        _c("He can ___ very fast.", ["run", "runs", "running"]),
        _c("___ your sister play the piano?", ["Can", "Does", "Is"]),
        _c("Birds ___ fly, but penguins can't.", ["can", "are", "cans"]),
      ],
      lesson: [
        LessonPage(
          "can + yalın fiil",
          "can \"-ebilmek\" demektir. Herkeste aynıdır, -s almaz, ardından to gelmez. Olumsuzu can't.",
          examples: [
            ("I can swim.", "Yüzebilirim."),
            ("She can't drive.", "Araba süremez."),
            ("Can you help me?", "Bana yardım edebilir misin?"),
          ],
          tip: "He cans swim yanlış.",
          say: "Yapabilirsin!",
        ),
      ],
    ),
    GrammarIsland(
      "There Is, There Are",
      StepKind.choice,
      "Bir yerde ne var?",
      [
        _c("There ___ a letter for you.", ["is", "are", "have"]),
        _c("There ___ many people in the street.", ["are", "is", "has"]),
        _c("___ there a toilet here?", ["Is", "Are", "Has"]),
        _c("There ___ any chairs.", ["aren't", "isn't", "don't"]),
        _c("There is ___ milk in the glass.", ["some", "a", "many"]),
        _c("How many rooms ___ there?", ["are", "is", "have"]),
      ],
      lesson: [
        LessonPage(
          "there is / there are",
          "Bir yerde bir şeyin varlığını söyler. Tekilde there is, çoğulda there are. Soruda is / are başa geçer.",
          examples: [
            ("There is a park near here.", "Yakında bir park var."),
            ("There are three eggs.", "Üç yumurta var."),
            ("Is there a bank?", "Banka var mı?"),
          ],
          say: "Odaya bir bak!",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("She has a big dog.", [
          "She has a big dog.",
          "She has a big bag.",
          "He has a big dog.",
        ]),
        _l("I can't find my phone.", [
          "I can't find my phone.",
          "I can find my phone.",
          "I can't find my home.",
        ]),
        _l("Can you speak English?", [
          "Can you speak English?",
          "Do you speak English?",
          "Can you teach English?",
        ]),
        _l("There is a cat on the roof.", [
          "There is a cat on the roof.",
          "There is a hat on the roof.",
          "There are cats on the roof.",
        ]),
        _l("Have you got a pen?", [
          "Have you got a pen?",
          "Have you got a pan?",
          "Has he got a pen?",
        ]),
        _l("There aren't any eggs.", [
          "There aren't any eggs.",
          "There are many eggs.",
          "There isn't an egg.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("She ___ a new flat. (have)", ["has"], tr: "Yeni bir dairesi var."),
        _w("They ___ a big garden. (have)", [
          "have",
        ], tr: "Büyük bir bahçeleri var."),
        _w("I ___ ride a horse. (yetenek)", ["can"], tr: "At binebilirim."),
        _w("He ___ come today. (gelemez)", [
          "can't",
          "cannot",
        ], tr: "Bugün gelemez."),
        _w("There ___ two windows. (be)", ["are"], tr: "İki pencere var."),
        _w("Is ___ a chemist near here?", [
          "there",
        ], tr: "Yakında eczane var mı?"),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("I have two brothers", "İki erkek kardeşim var."),
        _o("Can you help me please", "Lütfen bana yardım eder misin?"),
        _o("There is a book on the desk", "Sırada bir kitap var."),
        _o("She has got long hair", "Uzun saçları var."),
        _o("We can't go out today", "Bugün dışarı çıkamayız."),
        _o("Are there any shops here", "Burada dükkân var mı?"),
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
