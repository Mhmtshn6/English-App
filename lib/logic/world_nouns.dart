// Bi Bak için yazıldı: ders, sorular ve ek anlatım.
part of 'grammar_world.dart';

final nounsWorld = GrammarWorld(
  "nouns",
  "Articles and Plurals",
  "a, an, the ve çoğul isimler.",
  [
    GrammarIsland(
      "A or An",
      StepKind.choice,
      "Tek bir şey: a mı an mi?",
      [
        _c("I have ___ orange.", ["an", "a", "some"]),
        _c("He is ___ doctor.", ["a", "an", "some"]),
        _c("She eats ___ egg every morning.", ["an", "a", "the an"]),
        _c("We waited for ___ hour.", ["an", "a", "some"]),
        _c("My uncle works at ___ university.", ["a", "an", "some"]),
        _c("It is ___ old house.", ["an", "a", "some"]),
      ],
      lesson: [
        LessonPage(
          "a ve an",
          "Sayılabilen tekil isimden önce a ya da an gelir ve \"bir\" demektir. Sesli harf sesiyle başlayandan önce an kullanılır.",
          examples: [
            ("a book, a car", "bir kitap, bir araba"),
            ("an apple, an egg", "bir elma, bir yumurta"),
            ("She is an engineer.", "O mühendis."),
          ],
          tip: "Harfe değil sese bakılır: an hour, a university.",
          say: "Sese kulak ver!",
        ),
      ],
    ),
    GrammarIsland(
      "The",
      StepKind.choice,
      "Hangi olduğu belli: the.",
      [
        _c("Can you open ___ window?", ["the", "an", "some"]),
        _c("I bought a shirt. ___ shirt is blue.", ["The", "A", "An"]),
        _c("___ moon is very bright tonight.", ["The", "A", "An"]),
        _c("I love ___ chocolate.", ["(boş)", "a", "an"]),
        _c("She speaks ___ English.", ["(boş)", "an", "a"]),
        _c("There is a cat in ___ garden of our house.", ["the", "an", "some"]),
      ],
      lesson: [
        LessonPage(
          "the ne zaman?",
          "Dinleyen hangisinden söz ettiğini biliyorsa the kullanılır. İlk kez söylerken a, sonra the.",
          examples: [
            (
              "I saw a dog. The dog was black.",
              "Bir köpek gördüm. Köpek siyahtı.",
            ),
            ("Close the door, please.", "Kapıyı kapat lütfen."),
            ("The sun is hot.", "Güneş sıcaktır."),
          ],
          say: "Belli olan the alır.",
        ),
        LessonPage(
          "the kullanılmayan yerler",
          "Genel olarak bir şeyden söz ederken ve çoğu ülke, şehir, yemek adında the kullanılmaz.",
          examples: [
            ("I like music.", "Müziği severim."),
            ("We have breakfast at eight.", "Sekizde kahvaltı ederiz."),
            ("He lives in Italy.", "İtalya'da yaşıyor."),
          ],
          say: "Genelse artikel yok.",
        ),
      ],
    ),
    GrammarIsland(
      "Plurals",
      StepKind.choice,
      "Birden çok şey: -s, -es ve düzensizler.",
      [
        _c("I have two ___.", ["brothers", "brother", "brotheres"]),
        _c("There are three ___ on the table.", ["glasses", "glass", "glasss"]),
        _c("We visited two ___.", ["cities", "citys", "city"]),
        _c("Five ___ are in the park.", ["children", "childs", "childrens"]),
        _c("Brush your ___.", ["teeth", "tooths", "teeths"]),
        _c("Many ___ like coffee.", ["people", "persons is", "peoples is"]),
      ],
      lesson: [
        LessonPage(
          "Çoğul nasıl yapılır?",
          "Çoğu isme -s eklenir. s, sh, ch, x ile bitenlere -es; ünsüz + y ile bitenlere -ies gelir.",
          examples: [
            ("one car, two cars", "bir araba, iki araba"),
            ("one box, three boxes", "bir kutu, üç kutu"),
            ("one city, five cities", "bir şehir, beş şehir"),
          ],
          say: "Bir, iki, çok!",
        ),
        LessonPage(
          "Düzensiz çoğullar",
          "Bazıları biçim değiştirir: man → men, woman → women, child → children, foot → feet, tooth → teeth, person → people.",
          examples: [
            ("Two children are playing.", "İki çocuk oynuyor."),
            ("My feet are cold.", "Ayaklarım üşüyor."),
            ("Many people know this.", "Bunu çok kişi bilir."),
          ],
          tip: "childs diye bir kelime yok.",
          say: "Bunları ezberle.",
        ),
      ],
    ),
    GrammarIsland(
      "Some or A",
      StepKind.choice,
      "Tekil için a, an; çoğul ve sayılamayan için some.",
      [
        _c("There is ___ egg in the fridge.", ["an", "a", "some"]),
        _c("I need ___ milk for my coffee.", ["some", "a", "an"]),
        _c("She bought ___ new shoes.", ["some", "a", "an"]),
        _c("He is reading ___ book.", ["a", "an", "some"]),
        _c("We had ___ rice for dinner.", ["some", "a", "an"]),
        _c("Can I have ___ orange?", ["an", "a", "some"]),
      ],
      lesson: [
        LessonPage(
          "a mı some mu?",
          "Sayılabilen tek şeyin önüne a ya da an gelir. Birden fazla şeyin ya da sayılamayan bir şeyin önüne some gelir.",
          examples: [
            ("I have an apple.", "Bir elmam var."),
            ("I have some apples.", "Birkaç elmam var."),
            ("She wants some water.", "Biraz su istiyor."),
          ],
          say: "Saymayı dene!",
        ),
      ],
    ),
    GrammarIsland(
      "Irregular Plurals",
      StepKind.choice,
      "child, children gibi özel çoğullar.",
      [
        _c("I can see two ___ on the bridge.", ["men", "mans", "man"]),
        _c("The baby has two ___ now.", ["teeth", "tooths", "toothes"]),
        _c("Five ___ are waiting at the door.", [
          "children",
          "childs",
          "childrens",
        ]),
        _c("There are three ___ in the kitchen!", ["mice", "mouses", "mouse"]),
        _c("Many ___ work in this hospital.", ["women", "womans", "woman"]),
        _c("The farmer has forty ___.", ["sheep", "sheeps", "sheepes"]),
      ],
      lesson: [
        LessonPage(
          "Ezberlenecek çoğullar",
          "Bazı isimler -s almaz, tamamen değişir: man men, woman women, child children, foot feet, tooth teeth, mouse mice. Sheep ve fish çoğu zaman aynı kalır.",
          examples: [
            ("Three children are playing.", "Üç çocuk oynuyor."),
            ("My feet are cold.", "Ayaklarım üşüdü."),
            ("There are two women outside.", "Dışarıda iki kadın var."),
          ],
          tip: "childs ya da mans denmez.",
          say: "Bunlar kurala uymaz.",
        ),
      ],
    ),
    GrammarIsland(
      "Article Mix",
      StepKind.choice,
      "a, an, the ya da hiçbiri.",
      [
        _c("I have a cat and a bird. ___ cat is white.", ["The", "A", "An"]),
        _c("___ moon is beautiful tonight.", ["The", "A", "An"]),
        _c("She is ___ honest person.", ["an", "a", "the"]),
        _c("He goes to ___ university near my house.", ["a", "an", "some"]),
        _c("Can you open ___ door, please? (bu odanın kapısı)", [
          "the",
          "a",
          "an",
        ]),
        _c("I want to be ___ actor.", ["an", "a", "the"]),
      ],
      lesson: [
        LessonPage(
          "İlk kez mi, biliniyor mu?",
          "Bir şeyden ilk kez söz ederken a, an; aynı şeyden tekrar söz ederken the kullanılır. Genel konuşurken çoğulların önüne bir şey gelmez.",
          examples: [
            (
              "I saw a dog. The dog was black.",
              "Bir köpek gördüm. Köpek siyahtı.",
            ),
            ("Cats like milk.", "Kediler süt sever."),
            ("The sun is hot.", "Güneş sıcaktır."),
          ],
          say: "Hikaye gibi düşün.",
        ),
      ],
    ),
    GrammarIsland(
      "Listening",
      StepKind.listen,
      "Cümleyi dinle, duyduğunu seç.",
      [
        _l("I need an umbrella.", [
          "I need an umbrella.",
          "I need the umbrella.",
          "I need an ambulance.",
        ]),
        _l("The door is open.", [
          "The door is open.",
          "A door is open.",
          "The doors are open.",
        ]),
        _l("She has two children.", [
          "She has two children.",
          "She has two chickens.",
          "She has a child.",
        ]),
        _l("He is an actor.", [
          "He is an actor.",
          "He is a doctor.",
          "He is an author.",
        ]),
        _l("I like green apples.", [
          "I like green apples.",
          "I like a green apple.",
          "I like great apples.",
        ]),
        _l("There are some boxes.", [
          "There are some boxes.",
          "There is a box.",
          "There are some books.",
        ]),
      ],
    ),
    GrammarIsland(
      "Writing",
      StepKind.write,
      "Boşluğa doğru olanı kendin yaz.",
      [
        _w("She is ___ artist.", ["an"], tr: "O bir sanatçı."),
        _w("I have ___ new bike.", ["a"], tr: "Yeni bir bisikletim var."),
        _w("one baby, two ___", ["babies"], tr: "bir bebek, iki bebek"),
        _w("one woman, two ___", ["women"], tr: "bir kadın, iki kadın"),
        _w("one tooth, ten ___", ["teeth"], tr: "bir diş, on diş"),
        _w("Please pass ___ salt. (belli olan)", [
          "the",
        ], tr: "Tuzu uzatır mısın?"),
      ],
    ),
    GrammarIsland(
      "Word Order",
      StepKind.order,
      "Kelimeleri doğru sıraya diz.",
      [
        _o("I have a red bag", "Kırmızı bir çantam var."),
        _o("The children are in the garden", "Çocuklar bahçede."),
        _o("She eats an apple every day", "Her gün bir elma yer."),
        _o("There are two men outside", "Dışarıda iki adam var."),
        _o("Can you close the door", "Kapıyı kapatabilir misin?"),
        _o("My father is an engineer", "Babam mühendis."),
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
