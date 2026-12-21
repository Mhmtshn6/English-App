part of 'grammar_world.dart';

final futureWorld = GrammarWorld(
  'future',
  'Future',
  'Gelecek: will ve going to.',
  [
    GrammarIsland(
      'Looking Ahead',
      StepKind.choice,
      'Gelecekten bahsetmenin iki temel yolu: will ve be going to.',
      [
        _c('I ___ call you tomorrow.', ['will', 'did', 'was']),
        _c('She is ___ visit Rome next year.', ['going to', 'will', 'go to']),
        _c('We will see you ___.', ['next week', 'last week', 'yesterday']),
        _c('It will ___ sunny tomorrow.', ['be', 'is', 'being']),
        _c('They ___ going to buy a car.', ['are', 'will', 'do']),
        _c('He will ___ us soon.', ['join', 'joins', 'joining']),
      ],
      lesson: [
        LessonPage(
          'İki yol var',
          'will + yalın fiil ve am/is/are going to + yalın fiil. İkisi de geleceği anlatır; fark niyette ve kararın zamanındadır.',
          examples: [
            ('I will help you.', 'Sana yardım edeceğim.'),
            ('I am going to study tonight.', 'Bu gece ders çalışacağım.'),
          ],
          say: 'Geleceğe uçuyoruz!',
        ),
        LessonPage(
          'Gelecek ipuçları',
          'tomorrow (yarın), next week (gelecek hafta), soon (yakında), in two days (iki gün sonra), tonight (bu gece).',
          examples: [
            ('We will meet in two days.', 'İki gün sonra buluşacağız.'),
            ('She will arrive soon.', 'Yakında gelecek.'),
          ],
          tip: 'in two days: iki gün sonra. two days ago: iki gün önce.',
          say: 'next ve soon geleceği söyler.',
        ),
      ],
    ),
    GrammarIsland(
      'Will',
      StepKind.choice,
      'will + yalın fiil, bütün öznelerle aynı.',
      [
        _c('She will ___ here at five.', ['be', 'is', 'been']),
        _c('I think he ___ win.', ['will', 'wills', 'is will']),
        _c('They will ___ the news tonight.', ['hear', 'hears', 'hearing']),
        _c("We ___ be late. (olumsuz)", ["won't", "don't", "aren't"]),
        _c('___ you help me?', ['Will', 'Do will', 'Are will']),
        _c('It ___ take long.', ["won't", "doesn't will", "isn't"]),
        _c("I'll ___ you a message.", ['send', 'sends', 'sending']),
        _c('Tom will ___ 20 next month.', ['be', 'is', 'has']),
      ],
      lesson: [
        LessonPage(
          'will + yalın fiil',
          'will herkes için aynıdır, -s almaz. Ardından fiil yalın gelir. Kısaltması: ’ll.',
          examples: [
            ('I will be there.', 'Orada olacağım.'),
            ("She'll call you.", 'Seni arayacak.'),
            ('They will love it.', 'Buna bayılacaklar.'),
          ],
          say: 'will’den sonra fiil sade.',
        ),
        LessonPage(
          'won’t ve Will...?',
          'Olumsuz: will not = won’t. Soru: Will başa gelir.',
          examples: [
            ("I won't forget.", 'Unutmayacağım.'),
            ('Will you come?', 'Gelecek misin?'),
          ],
          tip: 'will to go yanlış. Doğrusu: will go.',
          say: 'won’t: yapmayacağım!',
        ),
      ],
    ),
    GrammarIsland(
      'Quick Decisions',
      StepKind.choice,
      'Anlık karar, söz ve teklif: will.',
      [
        _c("The phone is ringing. I ___ get it.", ["'ll", "'m going to", 'am']),
        _c("That bag looks heavy. I ___ carry it.", ['will', 'am going', 'do']),
        _c('I promise I ___ tell anyone.', ["won't", "don't", "am not"]),
        _c('A: There is no milk. B: OK, I ___ buy some.', [
          'will',
          'am buy',
          'buy to',
        ]),
        _c('Don’t worry, everything ___ be fine.', [
          'will',
          'is going',
          'does',
        ]),
        _c('It is cold. I ___ close the window.', [
          'will',
          'am close',
          'closing',
        ]),
      ],
      lesson: [
        LessonPage(
          'O anda karar verdim',
          'Konuşurken o an karar veriyorsan, söz veriyorsan ya da yardım teklif ediyorsan will kullan.',
          examples: [
            ("I'll answer the door.", 'Kapıya ben bakarım.'),
            ("I promise I won't be late.", 'Söz, geç kalmayacağım.'),
            ("I'll help you with that.", 'Sana bu konuda yardım ederim.'),
          ],
          say: 'Plan yok, anlık karar var.',
        ),
      ],
    ),
    GrammarIsland(
      'Going To',
      StepKind.choice,
      'am / is / are going to + yalın fiil.',
      [
        _c('I ___ going to start a course.', ['am', 'will', 'do']),
        _c('She ___ going to move house.', ['is', 'are', 'will']),
        _c('We ___ going to paint the room.', ['are', 'is', 'am']),
        _c('He is going to ___ a doctor.', ['be', 'being', 'is']),
        _c('___ you going to invite him?', ['Are', 'Do', 'Will']),
        _c("They ___ going to sell the house. (olumsuz)", [
          "aren't",
          "won't",
          "don't",
        ]),
        _c('What are you going to ___?', ['wear', 'wearing', 'wore']),
        _c('My sister is ___ to study law.', ['going', 'go', 'will']),
      ],
      lesson: [
        LessonPage(
          'be going to',
          'Özneye göre am, is, are; sonra going to ve yalın fiil. Soruda be başa geçer, olumsuzda not alır.',
          examples: [
            ('I am going to cook.', 'Yemek yapacağım.'),
            ('Are you going to stay?', 'Kalacak mısın?'),
            ("He isn't going to come.", 'Gelmeyecek.'),
          ],
          tip: 'I going to yanlış. am unutulmaz.',
          say: 'Üç parça: be, going to, fiil.',
        ),
      ],
    ),
    GrammarIsland(
      'Plans and Signs',
      StepKind.choice,
      'Önceden yapılmış plan ve gözle görülen belirti: going to.',
      [
        _c('I have bought the tickets. I ___ see the concert.', [
          'am going to',
          'will to',
          'go',
        ]),
        _c('Look at those clouds! It ___ rain.', [
          'is going to',
          'will to',
          'rains',
        ]),
        _c('Watch out! You ___ fall.', ['are going to', 'going to', 'will to']),
        _c('We have decided. We ___ get married.', [
          'are going to',
          'do',
          'will to',
        ]),
        _c('She is pregnant. She ___ have a baby.', [
          'is going to',
          'is going',
          'will to',
        ]),
        _c('He has saved money. He ___ buy a bike.', [
          'is going to',
          'will to',
          'buys to',
        ]),
      ],
      lesson: [
        LessonPage(
          'Planım hazır',
          'Kararı daha önce verdiysen going to kullanılır. Bilet alındıysa, plan yapıldıysa going to.',
          examples: [
            ('I am going to visit my aunt.', 'Teyzemi ziyaret edeceğim.'),
            ('We are going to buy a sofa.', 'Bir kanepe alacağız.'),
          ],
          say: 'Önceden karar: going to.',
        ),
        LessonPage(
          'Belirti ortada',
          'Şu an gördüğün bir şey sonucu belli ediyorsa da going to kullanılır.',
          examples: [
            (
              'Look at the sky. It is going to snow.',
              'Gökyüzüne bak. Kar yağacak.',
            ),
            ('Careful! The glass is going to fall.', 'Dikkat! Bardak düşecek.'),
          ],
          say: 'Görüyorsan going to.',
        ),
      ],
    ),
    GrammarIsland(
      'Predictions',
      StepKind.choice,
      'Tahmin ve düşünce: I think, probably + will.',
      [
        _c('I think they ___ win the cup.', ['will', 'are', 'did']),
        _c('She will probably ___ late.', ['be', 'is', 'being']),
        _c('Maybe we ___ live on Mars one day.', ['will', 'are', 'was']),
        _c("I don't think it ___ work.", ['will', 'is', 'does']),
        _c("I'm sure you ___ like her.", ['will', 'are', 'liking']),
        _c('In 2050, cars ___ fly.', ['will', 'are', 'did']),
      ],
      lesson: [
        LessonPage(
          'Bence olacak',
          'Kendi tahminini söylerken çoğunlukla will kullanılır: I think, I’m sure, probably, maybe ile.',
          examples: [
            ('I think she will pass.', 'Bence geçecek.'),
            ('It will probably be hot.', 'Muhtemelen sıcak olacak.'),
          ],
          tip: 'Olumsuzda genelde "I don’t think ... will" denir.',
          say: 'Bence, sanırım, muhtemelen.',
        ),
      ],
    ),
    GrammarIsland(
      'Offers',
      StepKind.choice,
      'Shall I ...? ve Will you ...? ile teklif ve rica.',
      [
        _c('___ I open the window?', ['Shall', 'Do', 'Am']),
        _c('___ we go for a walk?', ['Shall', 'Are', 'Does']),
        _c('___ you pass the salt, please?', ['Will', 'Shall', 'Are']),
        _c('Shall I ___ you a lift?', ['give', 'giving', 'to give']),
        _c('Will you ___ me a minute?', ['give', 'gives', 'giving']),
        _c('What time ___ we meet?', ['shall', 'are', 'do will']),
      ],
      lesson: [
        LessonPage(
          'Shall I, Shall we',
          'I ve we ile teklif ve öneri sorusunda Shall kullanılır. Karşıdakinden rica ederken Will you denir.',
          examples: [
            ('Shall I help you?', 'Yardım edeyim mi?'),
            ('Shall we start?', 'Başlayalım mı?'),
            ('Will you wait here?', 'Burada bekler misin?'),
          ],
          say: 'Edeyim mi? Shall I!',
        ),
      ],
    ),
    GrammarIsland(
      'Listening',
      StepKind.listen,
      'Cümleyi dinle, duyduğunu seç.',
      [
        _l('I will call you tonight.', [
          'I will call you tonight.',
          'I call you every night.',
          'I will tell you tonight.',
        ]),
        _l("She won't be at home.", [
          "She won't be at home.",
          'She will be at home.',
          "She won't be alone.",
        ]),
        _l('We are going to have a party.', [
          'We are going to have a party.',
          'We are going to a party.',
          'We will have a party.',
        ]),
        _l('Are you going to stay?', [
          'Are you going to stay?',
          'Are you going to study?',
          'Will you stay?',
        ]),
        _l('It is going to rain.', [
          'It is going to rain.',
          'It is going to end.',
          'It will rain.',
        ]),
        _l('Shall I open the door?', [
          'Shall I open the door?',
          'Should I open the door?',
          'Shall I open the drawer?',
        ]),
      ],
    ),
    GrammarIsland('Writing', StepKind.write, 'Boşluğu kendin doldur.', [
      _w('I ___ help you. (söz, will)', ['will'], tr: 'Sana yardım edeceğim.'),
      _w('She is going ___ sing.', ['to'], tr: 'Şarkı söyleyecek.'),
      _w('They ___ going to travel. (be)', ['are'], tr: 'Seyahat edecekler.'),
      _w('We ___ forget you. (olumsuz, will)', [
        "won't",
        'will not',
      ], tr: 'Seni unutmayacağız.'),
      _w('He will ___ (be) a great chef.', [
        'be',
      ], tr: 'Harika bir aşçı olacak.'),
      _w('I am ___ to sleep early.', ['going'], tr: 'Erken uyuyacağım.'),
      _w('___ you marry me?', ['will', 'would'], tr: 'Benimle evlenir misin?'),
      _w('___ we dance?', ['shall'], tr: 'Dans edelim mi?'),
    ]),
    GrammarIsland(
      'Word Order',
      StepKind.order,
      'Kelimeleri doğru sıraya diz.',
      [
        _o('I will see you tomorrow', 'Yarın görüşürüz.'),
        _o('She is going to learn Italian', 'İtalyanca öğrenecek.'),
        _o("We won't be late again", 'Bir daha geç kalmayacağız.'),
        _o('Are they going to join us', 'Bize katılacaklar mı?'),
        _o('Will you send me the photos', 'Fotoğrafları bana gönderir misin?'),
        _o('What are you going to do', 'Ne yapacaksın?'),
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
