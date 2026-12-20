part of 'grammar_world.dart';

final pastSimpleWorld = GrammarWorld(
  'past_simple',
  'Past Simple',
  'Geçmişte olup biten işler: I worked, she went.',
  [
    GrammarIsland(
      'Introduction',
      StepKind.choice,
      'Past Simple nedir, ne zaman kullanılır? Kısa bir tur atalım.',
      [
        _c('I ___ TV last night.', ['watched', 'watch', 'watching']),
        _c('She ___ her aunt yesterday.', ['visited', 'visits', 'visit']),
        _c('We ___ football last Sunday.', ['played', 'play', 'plays']),
        _c('He ___ in Ankara two years ago.', ['lived', 'lives', 'living']),
        _c('They ___ dinner at eight yesterday evening.', [
          'cooked',
          'cook',
          'cooks',
        ]),
        _c('I walked to work ___.', ['yesterday', 'tomorrow', 'now']),
      ],
      lesson: [
        LessonPage(
          'Past Simple nedir?',
          'Geçmişte olmuş ve bitmiş işleri anlatır. Türkçedeki -di / -dı biçimine (çalıştım, gitti, izlediler) benzer.',
          examples: [
            ('I watched a film last night.', 'Dün gece bir film izledim.'),
            ('She called me yesterday.', 'Dün beni aradı.'),
          ],
          say: 'Bu sefer geçmişe uçuyoruz!',
        ),
        LessonPage(
          'Zaman ipuçları',
          'Şu kelimeler işin geçmişte olduğunu söyler: yesterday (dün), last week (geçen hafta), two days ago (iki gün önce), in 2020.',
          examples: [
            ('We met two days ago.', 'İki gün önce tanıştık.'),
            ('I started this job last year.', 'Bu işe geçen yıl başladım.'),
          ],
          tip: 'ago zaman ifadesinden sonra gelir: two years ago.',
          say: 'ago ve last gördün mü, geçmişi hatırla.',
        ),
        LessonPage(
          'Herkeste aynı biçim',
          'Geniş zamandaki gibi -s derdi yok. I, you, he, she, it, we, they: fiil hepsinde aynı.',
          examples: [
            ('I worked late.', 'Geç saate kadar çalıştım.'),
            ('She worked late.', 'O geç saate kadar çalıştı.'),
            ('They worked late.', 'Onlar geç saate kadar çalıştı.'),
          ],
          say: 'He, she, it için ekstra bir şey yok!',
        ),
      ],
    ),
    GrammarIsland(
      'Was / Were',
      StepKind.choice,
      'be fiilinin geçmişi: was ve were.',
      [
        _c('I ___ tired last night.', ['was', 'were', 'am']),
        _c('They ___ at school yesterday.', ['were', 'was', 'are']),
        _c('She ___ a teacher in 2015.', ['was', 'were', 'is']),
        _c('We ___ very happy at the party.', ['were', 'was', 'are']),
        _c('The weather ___ cold last week.', ['was', 'were', 'is']),
        _c('___ you at home last Sunday?', ['Were', 'Was', 'Did']),
        _c('He ___ not in the office.', ['was', 'were', 'did']),
        _c('My parents ___ in Izmir two days ago.', ['were', 'was', 'are']),
      ],
      lesson: [
        LessonPage(
          'was mı were mü?',
          'am ve is geçmişte was olur; are ise were olur. I, he, she, it → was. You, we, they → were.',
          examples: [
            ('I was at home.', 'Evdeydim.'),
            ('She was happy.', 'Mutluydu.'),
            ('We were late.', 'Geç kaldık.'),
            ('They were in London.', "Londra'daydılar."),
          ],
          say: 'Tekil çoğul ayrımı burada da var.',
        ),
        LessonPage(
          'Olumsuz ve soru',
          'Olumsuzda not eklenir: wasn’t, weren’t. Soruda was ya da were başa geçer. did kullanılmaz.',
          examples: [
            ("He wasn't at work.", 'İşte değildi.'),
            ('Were you busy?', 'Meşgul müydün?'),
            ('Was it expensive?', 'Pahalı mıydı?'),
          ],
          tip: 'Did you were? yanlış. Doğrusu: Were you?',
          say: 'was ve were kendi işini kendi görür.',
        ),
      ],
    ),
    GrammarIsland(
      'Regular Verbs',
      StepKind.choice,
      'Düzenli fiiller -ed alır.',
      [
        _c('I ___ my room yesterday. (clean)', [
          'cleaned',
          'cleanned',
          'clean',
        ]),
        _c('She ___ the door. (open)', ['opened', 'openned', 'opens']),
        _c('We ___ for the bus. (wait)', ['waited', 'waitted', 'wait']),
        _c('He ___ to music last night. (listen)', [
          'listened',
          'listend',
          'listens',
        ]),
        _c('They ___ their grandparents. (visit)', [
          'visited',
          'visitted',
          'visit',
        ]),
        _c('I ___ my homework and went out. (finish)', [
          'finished',
          'finishd',
          'finish',
        ]),
        _c('The film ___ at nine. (start)', ['started', 'startted', 'starts']),
        _c('She ___ a taxi. (call)', ['called', 'calld', 'calls']),
      ],
      lesson: [
        LessonPage(
          'Fiile -ed ekle',
          'Düzenli fiillerde geçmiş yapmak kolaydır: fiilin sonuna -ed eklenir.',
          examples: [
            ('work, worked', 'çalışmak, çalıştı'),
            ('open, opened', 'açmak, açtı'),
            ('I cleaned my room.', 'Odamı temizledim.'),
          ],
          say: 'Bir ek, iş tamam!',
        ),
        LessonPage(
          '-ed nasıl okunur?',
          'Üç okunuşu vardır: /t/ (worked), /d/ (played) ve /ɪd/ (wanted). /ɪd/ sadece t ya da d ile biten fiillerde duyulur.',
          examples: [
            ('I worked hard.', 'Çok çalıştım.'),
            ('We played chess.', 'Satranç oynadık.'),
            ('She wanted a coffee.', 'Bir kahve istedi.'),
          ],
          tip: 'worked tek heceli okunur, work-ed değil.',
          say: 'Hoparlöre dokun ve dinle.',
        ),
      ],
    ),
    GrammarIsland(
      'Spelling Rules',
      StepKind.choice,
      '-d, -ied ve çift harf kuralları.',
      [
        _c('I ___ to a new city. (move)', ['moved', 'moveed', 'movved']),
        _c('She ___ for the exam. (study)', ['studied', 'studyed', 'studed']),
        _c('The bus ___ suddenly. (stop)', ['stopped', 'stoped', 'stopt']),
        _c('We ___ the trip together. (plan)', [
          'planned',
          'planed',
          'planneed',
        ]),
        _c('The baby ___ all night. (cry)', ['cried', 'cryed', 'crid']),
        _c('They ___ in the park. (play)', ['played', 'plaied', 'playyed']),
        _c('He ___ at me. (smile)', ['smiled', 'smileed', 'smilled']),
        _c('I ___ home. (hurry)', ['hurried', 'hurryed', 'hured']),
      ],
      lesson: [
        LessonPage(
          '-d ve -ied',
          'Fiil e ile bitiyorsa sadece -d eklenir. Ünsüz + y ile bitiyorsa y düşer, -ied gelir. Sesli + y ise -ed alır.',
          examples: [
            ('I moved last year.', 'Geçen yıl taşındım.'),
            ('She studied all night.', 'Bütün gece ders çalıştı.'),
            ('We played outside.', 'Dışarıda oynadık.'),
          ],
          say: 'y harfine dikkat!',
        ),
        LessonPage(
          'Harfi çiftle',
          'Tek heceli, sonu tek sesli + tek ünsüz olan fiillerde son harf iki kez yazılır: stop → stopped, plan → planned.',
          examples: [
            ('The car stopped.', 'Araba durdu.'),
            ('We planned a holiday.', 'Bir tatil planladık.'),
          ],
          tip: 'open iki hecelidir ve vurgu başta: opened (n çiftlenmez).',
          say: 'Kısa fiiller harfini ikiye katlar.',
        ),
      ],
    ),
    GrammarIsland(
      'Irregular Verbs',
      StepKind.choice,
      'Bazı fiiller -ed almaz, biçimi değişir.',
      [
        _c('I ___ to the cinema yesterday. (go)', ['went', 'goed', 'gone']),
        _c('She ___ a sandwich for lunch. (eat)', ['ate', 'eated', 'eaten']),
        _c('We ___ a great time. (have)', ['had', 'haved', 'has']),
        _c('He ___ me an email. (write)', ['wrote', 'writed', 'written']),
        _c('They ___ to my house. (come)', ['came', 'comed', 'come']),
        _c('I ___ her last week. (see)', ['saw', 'seed', 'seen']),
        _c('She ___ me a funny story. (tell)', ['told', 'telled', 'tell']),
        _c('My father ___ a new phone. (buy)', ['bought', 'buyed', 'brought']),
      ],
      lesson: [
        LessonPage(
          'Biçimi değişen fiiller',
          'Düzensiz fiiller ezberlenir. En sık kullanılanlar: go → went, come → came, eat → ate, see → saw, have → had.',
          examples: [
            ('I went home.', 'Eve gittim.'),
            ('She came late.', 'Geç geldi.'),
            ('We saw a fox.', 'Bir tilki gördük.'),
          ],
          say: 'Bunları oyun gibi ezberleriz.',
        ),
        LessonPage(
          'Beş fiil daha',
          'do → did, buy → bought, tell → told, write → wrote, take → took.',
          examples: [
            ('I did my homework.', 'Ödevimi yaptım.'),
            ('He took the bus.', 'Otobüse bindi.'),
            ('She bought a book.', 'Bir kitap aldı.'),
          ],
          tip: 'read yazılışı aynı kalır ama geçmişte "red" diye okunur.',
          say: 'Her gün beş tane yeter.',
        ),
      ],
    ),
    GrammarIsland(
      'Negatives',
      StepKind.choice,
      "Olumsuz için didn't + yalın fiil.",
      [
        _c('I ___ see him yesterday.', ["didn't", "don't", "wasn't"]),
        _c("She didn't ___ to the party.", ['come', 'came', 'comes']),
        _c("We didn't ___ TV last night.", ['watch', 'watched', 'watching']),
        _c('He ___ like the film.', ["didn't", "doesn't did", "weren't"]),
        _c("They didn't ___ breakfast.", ['have', 'had', 'has']),
        _c("I didn't ___ anything.", ['buy', 'bought', 'buys']),
        _c('It ___ cold yesterday.', ["wasn't", "didn't", "weren't"]),
        _c("My brother didn't ___ home early.", ['go', 'went', 'goes']),
      ],
      lesson: [
        LessonPage(
          "didn't + yalın fiil",
          "Olumsuzda bütün öznelerle didn't (did not) kullanılır ve fiil yalın haline döner.",
          examples: [
            ("I didn't sleep well.", 'İyi uyumadım.'),
            ("She didn't call.", 'Aramadı.'),
            ("They didn't go to work.", 'İşe gitmediler.'),
          ],
          tip: "didn't went yanlış. Doğrusu: didn't go.",
          say: 'Geçmişlik didn’t içinde saklı.',
        ),
      ],
    ),
    GrammarIsland(
      'Questions',
      StepKind.choice,
      'Soru için Did başa gelir, fiil yalın kalır.',
      [
        _c('___ you enjoy the concert?', ['Did', 'Do', 'Were']),
        _c('Did she ___ the bus?', ['take', 'took', 'takes']),
        _c('Where ___ you go last summer?', ['did', 'do', 'were']),
        _c('Did they ___ the match?', ['win', 'won', 'wins']),
        _c('What ___ he say?', ['did', 'was', 'does']),
        _c('When ___ the film start?', ['did', 'was', 'is']),
        _c('___ she at the office yesterday?', ['Was', 'Did', 'Were']),
        _c('Did you ___ my message?', ['get', 'got', 'gets']),
      ],
      lesson: [
        LessonPage(
          'Did ile soru',
          'Soruda Did başa gelir, sonra özne ve yalın fiil. Soru kelimesi varsa Did’den önce yazılır.',
          examples: [
            ('Did you sleep well?', 'İyi uyudun mu?'),
            ('Where did she go?', 'Nereye gitti?'),
            ('What did you eat?', 'Ne yedin?'),
          ],
          tip: 'Did you went? değil, Did you go?',
          say: 'Did geldiyse fiil dinlenir.',
        ),
        LessonPage(
          'Kısa cevaplar',
          "Evet ya da hayır cevabı did / didn't ile verilir.",
          examples: [
            ('Did he call? Yes, he did.', 'Aradı mı? Evet.'),
            ("Did you win? No, we didn't.", 'Kazandınız mı? Hayır.'),
          ],
          say: 'Kısa ve net.',
        ),
      ],
    ),
    GrammarIsland(
      'Listening',
      StepKind.listen,
      'Cümleyi dinle, duyduğunu seç.',
      [
        _l('I watched a film last night.', [
          'I watched a film last night.',
          'I watch a film every night.',
          'I washed a film last night.',
        ]),
        _l('She went to work by bus.', [
          'She went to work by bus.',
          'She goes to work by bus.',
          'She went to work by car.',
        ]),
        _l("They didn't come to the party.", [
          "They didn't come to the party.",
          "They don't come to the party.",
          'They came to the party.',
        ]),
        _l('Did you see my keys?', [
          'Did you see my keys?',
          'Do you see my keys?',
          'Did you see my bags?',
        ]),
        _l('We were very tired.', [
          'We were very tired.',
          'We are very tired.',
          'We were very tall.',
        ]),
        _l('He bought a new phone.', [
          'He bought a new phone.',
          'He brought a new phone.',
          'He bought a new home.',
        ]),
      ],
    ),
    GrammarIsland(
      'Writing',
      StepKind.write,
      'Fiilin geçmiş halini kendin yaz.',
      [
        _w('I ___ (play) chess yesterday.', [
          'played',
        ], tr: 'Dün satranç oynadım.'),
        _w('She ___ (go) home early.', ['went'], tr: 'Eve erken gitti.'),
        _w('We ___ (study) together.', [
          'studied',
        ], tr: 'Birlikte ders çalıştık.'),
        _w('The train ___ (stop) here.', ['stopped'], tr: 'Tren burada durdu.'),
        _w('They ___ (be) at the beach.', ['were'], tr: 'Plajdaydılar.'),
        _w('He ___ (have) a cold last week.', [
          'had',
        ], tr: 'Geçen hafta nezle oldu.'),
        _w('I ___ (see) a great film.', ['saw'], tr: 'Harika bir film gördüm.'),
        _w('___ you like the food? (do, geçmiş)', [
          'did',
        ], tr: 'Yemeği beğendin mi?'),
      ],
    ),
    GrammarIsland(
      'Word Order',
      StepKind.order,
      'Kelimeleri doğru sıraya diz.',
      [
        _o(
          'I visited my family last week',
          'Geçen hafta ailemi ziyaret ettim.',
        ),
        _o("She didn't eat breakfast", 'Kahvaltı etmedi.'),
        _o('Did you sleep well', 'İyi uyudun mu?'),
        _o('Where did they go yesterday', 'Dün nereye gittiler?'),
        _o('We were at home last night', 'Dün gece evdeydik.'),
        _o('He wrote me a long email', 'Bana uzun bir e-posta yazdı.'),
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
