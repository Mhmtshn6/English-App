/// Dilbilgisi konuları. Her sorunun ilk şıkkı doğru cevaptır; ekranda
/// karıştırılır. "___" boşluğu gösterir.
class GrammarQ {
  final String q;
  final List<String> opts;
  const GrammarQ(this.q, this.opts);
}

class GrammarTopic {
  final String id;
  final String level;
  final String title;
  final String rule;
  final List<String> examples;
  final List<GrammarQ> qs;
  const GrammarTopic(
    this.id,
    this.level,
    this.title,
    this.rule,
    this.examples,
    this.qs,
  );
}

GrammarQ _q(String q, List<String> o) => GrammarQ(q, o);

final grammarTopics = <GrammarTopic>[
  GrammarTopic(
    'be',
    'Başlangıç',
    'am / is / are',
    'İngilizcede "olmak" fiili özneye göre değişir: I → am, he / she / it → is, you / we / they → are. Çoğul isimlerde de are kullanılır.',
    ['I am a student. (Ben öğrenciyim.)', 'She is happy. (O mutlu.)', 'They are at home. (Onlar evde.)'],
    [
      _q('I ___ a student.', ['am', 'is', 'are']),
      _q('She ___ happy.', ['is', 'am', 'are']),
      _q('They ___ at home.', ['are', 'is', 'am']),
      _q('My brother ___ tall.', ['is', 'are', 'am']),
      _q('We ___ friends.', ['are', 'is', 'am']),
      _q('It ___ a big dog.', ['is', 'are', 'am']),
      _q('You ___ very kind.', ['are', 'is', 'am']),
      _q('The books ___ on the table.', ['are', 'is', 'am']),
    ],
  ),
  GrammarTopic(
    'a_an',
    'Başlangıç',
    'a / an',
    'Sayılabilir tek bir şeyden önce a ya da an kullanılır. Kelime sesli harf SESİYLE başlıyorsa an, değilse a gelir. Önemli olan yazılış değil, söylenişteki ilk sestir.',
    ['a book, a dog', 'an apple, an egg', 'an hour (h okunmaz), a university (ilk ses "yu")'],
    [
      _q('I have ___ apple.', ['an', 'a']),
      _q('She is ___ teacher.', ['a', 'an']),
      _q('He eats ___ egg.', ['an', 'a']),
      _q('It is ___ orange cat.', ['an', 'a']),
      _q('I see ___ dog.', ['a', 'an']),
      _q('She has ___ umbrella.', ['an', 'a']),
      _q('We wait for ___ hour.', ['an', 'a']),
      _q('He is ___ university student.', ['a', 'an']),
    ],
  ),
  GrammarTopic(
    'plural',
    'Başlangıç',
    'Çoğul isimler',
    'Çoğu isme -s eklenir. s, x, z, ch, sh ile bitenlere -es gelir. Ünsüz + y ile bitenlerde y düşer, -ies olur (baby → babies), ama sesli + y sadece -s alır (boy → boys). Bazıları düzensizdir: man → men, child → children, foot → feet. Sheep ve fish gibi bazıları aynı kalır.',
    ['book → books', 'box → boxes, city → cities, boy → boys', 'child → children, man → men, sheep → sheep'],
    [
      _q('One book, two ___.', ['books', 'bookes', 'bookies']),
      _q('One box, three ___.', ['boxes', 'boxs', 'boxies']),
      _q('One child, many ___.', ['children', 'childs', 'childes']),
      _q('One baby, two ___.', ['babies', 'babys', 'babyes']),
      _q('One man, two ___.', ['men', 'mans', 'mens']),
      _q('One bus, two ___.', ['buses', 'buss', 'busies']),
      _q('One foot, two ___.', ['feet', 'foots', 'feets']),
      _q('One city, five ___.', ['cities', 'citys', 'cityes']),
    ],
  ),
  GrammarTopic(
    'this_that',
    'Başlangıç',
    'this / that / these / those',
    'Yakındaki tek şey: this. Uzaktaki tek şey: that. Yakındaki çok şey: these. Uzaktaki çok şey: those.',
    ['This is my pen. (elimdeki)', 'That is a tree. (şuradaki)', 'These are my shoes. / Those are birds.'],
    [
      _q('(yakında, tek) ___ is my pen.', ['This', 'That', 'These']),
      _q('(uzakta, tek) ___ is a big tree over there.', ['That', 'This', 'These']),
      _q('(yakında, çok) ___ are my shoes.', ['These', 'Those', 'This']),
      _q('(uzakta, çok) ___ are birds in the sky.', ['Those', 'These', 'That']),
      _q('___ cat here is mine.', ['This', 'These', 'Those']),
      _q('___ apples in my hand are red.', ['These', 'Those', 'This']),
      _q('___ mountain far away is high.', ['That', 'This', 'These']),
      _q('Are ___ your keys over there?', ['those', 'these', 'that']),
    ],
  ),
  GrammarTopic(
    'possessive',
    'Başlangıç',
    'my / your / his / her',
    'Sahiplik bildirir ve isimden önce gelir: my (benim), your (senin), his (onun, erkek), her (onun, kadın), its (onun, şey), our (bizim), their (onların). Dikkat: its sahiplik bildirir (kesme işareti yok), it\'s ise "it is" demektir.',
    ['This is Ali. His car is new.', 'Mary has a cat. Her cat is white.', 'We love our teacher.'],
    [
      _q('This is Ali. ___ car is new.', ['His', 'Her', 'My']),
      _q('Mary has a cat. ___ cat is white.', ['Her', 'His', 'Its']),
      _q('I love ___ mother.', ['my', 'me', 'I']),
      _q('Do you like ___ new school?', ['your', 'you', 'yours']),
      _q('We love ___ teacher.', ['our', 'we', 'us']),
      _q('The dog wags ___ tail.', ['its', 'his', "it's"]),
      _q('They sell ___ house.', ['their', 'them', 'they']),
      _q('He is ___ brother.', ['my', 'me', 'I']),
    ],
  ),
  GrammarTopic(
    'have',
    'A1',
    'have / has',
    'Sahip olmayı anlatır. I, you, we, they ile have; he, she, it ile has kullanılır.',
    ['I have a bike.', 'She has two sisters.', 'It has four legs.'],
    [
      _q('I ___ a bike.', ['have', 'has', 'haves']),
      _q('She ___ two sisters.', ['has', 'have', 'haves']),
      _q('They ___ a big garden.', ['have', 'has', 'haves']),
      _q('My dad ___ a new car.', ['has', 'have', 'haves']),
      _q('We ___ English on Monday.', ['have', 'has', 'haves']),
      _q('The cat ___ green eyes.', ['has', 'have', 'haves']),
      _q('You ___ a nice voice.', ['have', 'has', 'haves']),
      _q('It ___ four legs.', ['has', 'have', 'haves']),
    ],
  ),
  GrammarTopic(
    'can',
    'A1',
    'can',
    'Yapabilmeyi anlatır. Tüm öznelerle aynıdır (cans yok) ve arkasından fiilin yalın hali gelir: She can swim. Soru: Can you help? Olumsuz: cannot / can\'t.',
    ['Birds can fly.', 'She can speak English.', 'Can you help me?'],
    [
      _q('Birds ___ fly.', ['can', 'cans', 'can to']),
      _q('She can ___ English.', ['speak', 'speaks', 'speaking']),
      _q('He ___ swim.', ['can', 'cans', 'is can']),
      _q("I can't ___ you.", ['hear', 'hears', 'hearing']),
      _q('___ you help me?', ['Can', 'Do', 'Are']),
      _q('Fish can\'t ___ on land.', ['walk', 'walks', 'walking']),
      _q('My brother can ___ the piano.', ['play', 'plays', 'playing']),
      _q('Can she cook? Yes, she ___.', ['can', 'cans', 'does']),
    ],
  ),
  GrammarTopic(
    'there',
    'A1',
    'there is / there are',
    '"Var" demektir. Tek ve sayılamayan isimlerle there is, çoğul isimlerle there are kullanılır. Soru: Is there ...? / Are there ...?',
    ['There is a book on the table.', 'There are three cats in the garden.', 'Is there a bank near here?'],
    [
      _q('There ___ a book on the table.', ['is', 'are', 'have']),
      _q('There ___ three cats in the garden.', ['are', 'is', 'have']),
      _q('There ___ some milk in the fridge.', ['is', 'are', 'has']),
      _q('___ there a bank near here?', ['Is', 'Are', 'Do']),
      _q('There ___ many people in the park.', ['are', 'is', 'be']),
      _q('There ___ no water here.', ['is', 'are', 'has']),
      _q('How many chairs ___ there?', ['are', 'is', 'do']),
      _q('___ there any students in the room?', ['Are', 'Is', 'Do']),
    ],
  ),
  GrammarTopic(
    'present_simple',
    'A1',
    'Geniş zaman (present simple)',
    'Alışkanlık ve genel doğruları anlatır. I, you, we, they ile fiil yalın kalır. he, she, it ile fiile -s gelir: she drinks. -ch, -sh, -ss, -x, -o ile bitenlere -es gelir (watches, goes). Ünsüz + y ile bitenlerde y düşer, -ies olur (study → studies). Have özel: he has.',
    ['She drinks tea every morning.', 'They play football on Sundays.', 'He goes to school by bus.', 'She studies English.'],
    [
      _q('She ___ tea every morning.', ['drinks', 'drink', 'drinking']),
      _q('They ___ football on Sundays.', ['play', 'plays', 'playing']),
      _q('He ___ to school by bus.', ['goes', 'go', 'gos']),
      _q('I ___ up at seven.', ['get', 'gets', 'getting']),
      _q('My mother ___ in a bank.', ['works', 'work', 'working']),
      _q('The sun ___ in the east.', ['rises', 'rise', 'rising']),
      _q('We ___ English at school.', ['study', 'studies', 'studying']),
      _q('She ___ her homework after dinner.', ['does', 'do', 'dos']),
    ],
  ),
  GrammarTopic(
    'do_does',
    'A1',
    'do / does: soru ve olumsuz',
    'Geniş zamanda soru ve olumsuz için yardımcı fiil gerekir: I, you, we, they ile do / don\'t; he, she, it ile does / doesn\'t. Bunlardan sonra fiil yalın kalır (s almaz).',
    ['Do you like pizza?', 'Does she play tennis?', 'He doesn\'t like fish.'],
    [
      _q('___ you like pizza?', ['Do', 'Does', 'Are']),
      _q('___ she play tennis?', ['Does', 'Do', 'Is']),
      _q('He ___ not like fish.', ['does', 'do', 'is']),
      _q('They ___ not live here.', ['do', 'does', 'are']),
      _q('Does he ___ English?', ['speak', 'speaks', 'speaking']),
      _q('I don\'t ___ coffee.', ['drink', 'drinks', 'drinking']),
      _q('What time ___ the shop open?', ['does', 'do', 'is']),
      _q('She doesn\'t ___ TV at night.', ['watch', 'watches', 'watching']),
    ],
  ),
  GrammarTopic(
    'continuous',
    'A1',
    'Şimdiki zaman (-ing)',
    'Şu anda olan şeyleri anlatır: am / is / are + fiil-ing. Look! (Bak!) ve now (şimdi) gibi kelimeler ipucudur.',
    ['I am reading a book now.', 'She is writing a letter.', 'They are playing football.'],
    [
      _q('I ___ reading a book now.', ['am', 'is', 'are']),
      _q('She is ___ a letter.', ['writing', 'writes', 'write']),
      _q('They are ___ football.', ['playing', 'plays', 'play']),
      _q('Look! It ___ raining.', ['is', 'are', 'am']),
      _q('We are ___ dinner.', ['having', 'have', 'haves']),
      _q('He ___ sleeping.', ['is', 'are', 'am']),
      _q('What are you ___?', ['doing', 'do', 'does']),
      _q('The kids ___ in the garden.', ['are playing', 'is playing', 'playing are']),
    ],
  ),
  GrammarTopic(
    'wh',
    'A1',
    'Soru kelimeleri',
    'What (ne), where (nerede), who (kim), when (ne zaman), why (neden), how (nasıl), how much / how many (ne kadar / kaç tane), how old (kaç yaşında).',
    ['What is your name?', 'Where do you live?', 'How old are you?'],
    [
      _q('___ is your name?', ['What', 'Where', 'Who']),
      _q('___ do you live? In Izmir.', ['Where', 'When', 'Who']),
      _q('___ is that man? My uncle.', ['Who', 'What', 'Where']),
      _q('___ is your birthday? In May.', ['When', 'Where', 'Why']),
      _q('___ are you late? The bus was slow.', ['Why', 'Who', 'Where']),
      _q('___ old are you?', ['How', 'What', 'Who']),
      _q('___ much is this bag?', ['How', 'What', 'When']),
      _q('___ is the weather like today? Sunny.', ['What', 'Who', 'Where']),
    ],
  ),
];
