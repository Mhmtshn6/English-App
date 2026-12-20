import 'lesson_help_more.dart';

/// Ders sayfalarına ek anlatım. Anahtar, sayfanın başlığıdır.
/// [more]: sayfada gösterilen ayrıntı. [easy]: "anlamadım" denince gösterilen
/// daha basit anlatım ve bir örnek.
class LessonHelp {
  final String more;
  final String easy;
  final String en;
  final String tr;
  const LessonHelp(this.more, this.easy, this.en, this.tr);
}

const lessonHelp = <String, LessonHelp>{
  ...moreLessonHelp,
  'Geniş zaman nedir?': LessonHelp(
    'Üç işi vardır: alışkanlık (her sabah çay içerim), sürekli durum (bankada çalışıyor) ve değişmeyen gerçek (su 100 derecede kaynar). Ortak nokta: iş tek seferlik değil.',
    'Kendine şunu sor: "Bu işi hep mi yaparım?" Cevap evetse geniş zaman kullan.',
    'I walk to school.',
    'Okula yürürüm. (Her gün böyle.)',
  ),
  'Cümle nasıl kurulur?': LessonHelp(
    'Sıra hep aynıdır: kim + ne yapar + neyi. I (kim) play (ne yapar) football (neyi). Türkçede fiil sonda, İngilizcede öznenin hemen arkasındadır.',
    'Önce kişiyi söyle, sonra işi söyle. O kişi he, she ya da it ise işin sonuna bir s koy.',
    'I swim. She swims.',
    'Ben yüzerim. O yüzer.',
  ),
  'Ne zaman kullanılır?': LessonHelp(
    'Bu kelimeler "bir kere" değil "tekrar tekrar" der. every ile başlayanlar (every day, every week) genelde cümlenin sonuna gelir.',
    'Cümlede "her", "genelde", "bazen", "hiç" varsa büyük ihtimalle geniş zamandır.',
    'I play chess every week.',
    'Her hafta satranç oynarım.',
  ),
  'Şu anda olanlar için değil': LessonHelp(
    'Türkçede "yapıyorum" şu anı, "yaparım" genel olanı anlatır. İngilizcede de aynı ayrım var: am/is/are + -ing şu an, yalın fiil genel.',
    '"Şimdi, şu an" diyebiliyorsan -ing kullan. Diyemiyorsan geniş zaman kullan.',
    'He cooks well. He is cooking now.',
    'İyi yemek yapar. Şu an yemek yapıyor.',
  ),
  'Fiil değişmez': LessonHelp(
    'Kendin (I), karşındaki (you), sizin grubunuz (we) ve ötekiler (they): dördünde de fiil sözlükteki haliyle kalır.',
    'Ben, sen, biz, siz, onlar için fiile dokunma. Olduğu gibi yaz.',
    'We dance.',
    'Dans ederiz.',
  ),
  'Sık kullanılan fiiller': LessonHelp(
    'Bazıları kalıp halinde kullanılır: go to school (okula gitmek), have breakfast (kahvaltı etmek), play football (futbol oynamak), watch TV (televizyon izlemek).',
    'Önce üç tanesini ezberle: go (git), like (sev), eat (ye). Gerisi soruları çözdükçe gelir.',
    'I like apples.',
    'Elma severim.',
  ),
  'Fiilin sonuna -s': LessonHelp(
    'Tek bir isim de he, she ya da it yerine geçer: Ali = he, my mother = she, the dog = it. İsmin yerine zamiri koyup düşün.',
    'Konuştuğun kişi "o" ise (tek bir o), fiile s ekle.',
    'Ali runs. (He runs.)',
    'Ali koşar.',
  ),
  'Kolay bir ipucu': LessonHelp(
    'and ile birleşen iki isim çoğuldur: Ali and Ayşe = they. Bu yüzden -s gelmez: Ali and Ayşe work here.',
    'Bir kişi: s var. İki ya da daha çok kişi: s yok.',
    'The boy plays. The boys play.',
    'Çocuk oynar. Çocuklar oynar.',
  ),
  '-es alan fiiller': LessonHelp(
    'Sebebi söyleyiştir: watchs demek zordur, araya bir e girer ve "vaçiz" diye okunur.',
    'go → goes, do → does, watch → watches. Bu üçünü aklında tut, benzerleri de aynı.',
    'He goes home.',
    'Eve gider.',
  ),
  '-ies: ünsüz + y': LessonHelp(
    'Sesli harfler: a, e, i, o, u. y harfinden önceki harfe bak: study (d ünsüz → studies), play (a sesli → plays).',
    'y den önce a, e, o, u varsa sadece s ekle. Yoksa y yi sil, ies yaz.',
    'She flies. He buys.',
    'O uçar. O satın alır.',
  ),
  "don't ve doesn't": LessonHelp(
    "Türkçede olumsuzluk fiilin içindedir (içmem). İngilizcede ayrı bir kelimedir ve fiilden önce durur.",
    "Olumsuz cümle: kişi + don't (he, she, it ise doesn't) + fiil.",
    "I don't sing. He doesn't sing.",
    'Şarkı söylemem. O şarkı söylemez.',
  ),
  "doesn't'ten sonra -s yok": LessonHelp(
    "does kelimesinin sonunda zaten s sesi var. Cümlede bir tane s yeter, o da doesn't içinde.",
    "doesn't yazdıysan fiilin s sini sil.",
    "She likes tea. She doesn't like tea.",
    'Çay sever. Çay sevmez.',
  ),
  'Do / Does başa gelir': LessonHelp(
    'Do ve Does burada çevrilmez; sadece "bu bir soru" işaretidir, Türkçedeki "mi" gibi. Farkı: Türkçede sonda, İngilizcede başta.',
    'Düz cümleyi al, başına Do ya da Does koy, fiildeki s yi sil. Soru oldu.',
    'He plays. Does he play?',
    'Oynar. Oynar mı?',
  ),
  'Kısa cevaplar ve soru kelimeleri': LessonHelp(
    'Sıra: soru kelimesi + do/does + kişi + fiil. Where + do + you + live?',
    'Nerede, ne zaman gibi bir şey soruyorsan onu en başa yaz, gerisi normal soru.',
    'When do you study?',
    'Ne zaman ders çalışırsın?',
  ),
  'Ne sıklıkla?': LessonHelp(
    'Kabaca: always %100, usually %80, often %60, sometimes %40, rarely %10, never %0.',
    'Önce üçünü öğren: always hep, sometimes bazen, never hiç.',
    'I sometimes cook.',
    'Bazen yemek yaparım.',
  ),
  'Cümlede nereye gelir?': LessonHelp(
    'Soruda özneden sonra gelir: Do you often walk? Olumsuzda don’t ile fiilin arasına girer: I don’t usually eat meat.',
    'Fiil varsa önüne koy. am, is, are varsa arkasına koy.',
    'I never lie. I am never late.',
    'Hiç yalan söylemem. Hiç geç kalmam.',
  ),
  "Past Simple nedir?": LessonHelp(
    "Soru şu: iş bitti mi? Bittiyse ve geçmişteyse Past Simple kullanılır.",
    "Bir arkadaşına \"dün şunu yaptım\" diye anlatıyorsan bu zamanı kullan.",
    "I cooked dinner.",
    "Akşam yemeği pişirdim.",
  ),
  "Zaman ipuçları": LessonHelp(
    "last \"geçen\", ago \"önce\" demektir. yesterday tek başına yeter.",
    "Cümlede dün, geçen, önce varsa fiili geçmiş yap.",
    "I saw him last week.",
    "Onu geçen hafta gördüm.",
  ),
  "Herkeste aynı biçim": LessonHelp(
    "Tek istisna be fiilidir: was ve were diye ikiye ayrılır.",
    "Kim yaparsa yapsın fiil aynı: I played, he played.",
    "He helped me.",
    "Bana yardım etti.",
  ),
  "was mı were mü?": LessonHelp(
    "Tek kişi ya da tek şey was alır. İstisna: you tek kişi de olsa were alır.",
    "Bir kişi was, birden çok kişi were. you her zaman were.",
    "You were right.",
    "Haklıydın.",
  ),
  "Olumsuz ve soru": LessonHelp(
    "be fiili yardımcıya ihtiyaç duymaz: not alır ya da başa geçer.",
    "Soru için was ya da were kelimesini en başa taşı.",
    "Was he there?",
    "Orada mıydı?",
  ),
  "Fiile -ed ekle": LessonHelp(
    "Sözlükteki fiili al, sonuna -ed koy. Özneye bakman gerekmez.",
    "Fiil + ed = geçmiş.",
    "I walked home.",
    "Eve yürüdüm.",
  ),
  "-ed nasıl okunur?": LessonHelp(
    "Ayrı bir hece sadece t ve d sesinden sonra doğar: want-ed, need-ed.",
    "Çoğu zaman -ed sadece t ya da d sesi gibi duyulur.",
    "I needed help.",
    "Yardıma ihtiyacım vardı.",
  ),
  "-d ve -ied": LessonHelp(
    "Sesli harfler: a, e, i, o, u. y harfinden önceki harfe bak.",
    "Sonu e ise sadece d. Ünsüz ve y ise y yerine ied.",
    "He tried again.",
    "Tekrar denedi.",
  ),
  "Harfi çiftle": LessonHelp(
    "Kısa ve vurgulu fiillerde olur: stop, plan, drop.",
    "stop yazarken p iki tane olur: stopped.",
    "I dropped my key.",
    "Anahtarımı düşürdüm.",
  ),
  "Biçimi değişen fiiller": LessonHelp(
    "Bu fiillerde -ed yoktur, kelimenin kendisi değişir.",
    "goed diye bir kelime yok: doğrusu went.",
    "I went out.",
    "Dışarı çıktım.",
  ),
  "Beş fiil daha": LessonHelp(
    "Her gün beş fiil ve birer örnek cümle en kalıcı yoldur.",
    "Fiili tek başına değil, kısa bir cümleyle ezberle.",
    "I told you.",
    "Sana söyledim.",
  ),
  "didn't + yalın fiil": LessonHelp(
    "did geçmişi zaten gösterir, fiile ikinci kez ek koymaya gerek yok.",
    "didn't yazdıysan fiil sözlükteki gibi kalsın.",
    "I didn't know.",
    "Bilmiyordum.",
  ),
  "Did ile soru": LessonHelp(
    "Did burada çevrilmez; geçmiş soru işaretidir.",
    "Düz cümlenin başına Did koy, fiili yalın yap.",
    "Did it rain?",
    "Yağmur yağdı mı?",
  ),
  "Kısa cevaplar": LessonHelp(
    "Cevapta ana fiil tekrarlanmaz.",
    "Evet: Yes, I did. Hayır: No, I didn't.",
    "Did you go? Yes, I did.",
    "Gittin mi? Evet.",
  ),
  "Şu anda ne oluyor?": LessonHelp(
    "Fotoğraf çektiğini düşün: o karede ne oluyorsa -ing ile anlatılır.",
    "\"Şu an ... yapıyor\" diyebiliyorsan bu zamanı kullan.",
    "He is singing.",
    "Şarkı söylüyor.",
  ),
  "Şimdi ipuçları": LessonHelp(
    "Look ve Listen bir şeyin tam o anda olduğunu haber verir.",
    "now görürsen: am, is, are + -ing.",
    "She is dancing now.",
    "Şimdi dans ediyor.",
  ),
  "am / is / are + -ing": LessonHelp(
    "be fiili kim olduğunu, -ing ise ne yaptığını söyler.",
    "I am, he is, you are. Sonra fiile ing ekle.",
    "You are laughing.",
    "Gülüyorsun.",
  ),
  "e düşer": LessonHelp(
    "Sondaki e okunmadığı için yazıda da atılır.",
    "make yaz, e harfini sil, ing ekle.",
    "I am coming.",
    "Geliyorum.",
  ),
  "Son harf çiftlenir": LessonHelp(
    "Harf çiftlenince sesli harf kısa okunmaya devam eder.",
    "stop, sit, run gibi kısa fiillerde son harfi iki kez yaz.",
    "He is sitting.",
    "Oturuyor.",
  ),
  "not, be’den sonra": LessonHelp(
    "Cümlede zaten am, is, are var; not doğrudan onun yanına gelir.",
    "is + not + -ing. Başka yardımcı arama.",
    "I'm not working.",
    "Çalışmıyorum.",
  ),
  "be başa geçer": LessonHelp(
    "Düz cümle: You are coming. Soru: Are you coming?",
    "am, is, are kelimesini en başa al.",
    "Are you okay?",
    "İyi misin?",
  ),
  "Hep mi, şimdi mi?": LessonHelp(
    "every day, usually hep yapılanı; now, today şu anı gösterir.",
    "Her gün: yalın fiil. Şu an: -ing.",
    "I eat eggs. I am eating an egg.",
    "Yumurta yerim. Yumurta yiyorum.",
  ),
  "-ing sevmeyen fiiller": LessonHelp(
    "Bilmek, sevmek, istemek bir hareket değil, bir durumdur.",
    "know, like, want: bunlara ing ekleme.",
    "I like it.",
    "Bunu seviyorum.",
  ),
  "Tam şu an olması gerekmez": LessonHelp(
    "Geçici olması yeter: bir süre sonra bitecek.",
    "\"Bu aralar\" diyebiliyorsan -ing kullan.",
    "I am staying in a hotel.",
    "Bir otelde kalıyorum.",
  ),
  "İki yol var": LessonHelp(
    "Türkçede ikisi de -ecek diye çevrilir.",
    "Plan varsa going to, o an karar veriyorsan will.",
    "I will go.",
    "Gideceğim.",
  ),
  "Gelecek ipuçları": LessonHelp(
    "next \"gelecek\", soon \"yakında\" demektir.",
    "Yarın, gelecek, yakında varsa gelecek zaman kullan.",
    "See you next week.",
    "Haftaya görüşürüz.",
  ),
  "will + yalın fiil": LessonHelp(
    "will fiili gelecek yapar; fiile ek gelmez.",
    "will + sözlükteki fiil.",
    "It will work.",
    "İşe yarayacak.",
  ),
  "won’t ve Will...?": LessonHelp(
    "won’t, will not kelimelerinin kısaltmasıdır.",
    "Olumsuz: won’t. Soru: Will en başa.",
    "He won't stop.",
    "Durmayacak.",
  ),
  "O anda karar verdim": LessonHelp(
    "Kapı çaldı, o an \"ben bakarım\" dedin: bu will.",
    "Aniden karar verdiysen will.",
    "I'll do it.",
    "Ben yaparım.",
  ),
  "be going to": LessonHelp(
    "going to burada \"gitmek\" demek değildir, \"-ecek\" demektir.",
    "am, is, are + going to + fiil.",
    "She is going to read.",
    "Okuyacak.",
  ),
  "Planım hazır": LessonHelp(
    "Aklında önceden varsa bu bir plandır.",
    "Dünden karar verdiysen going to.",
    "I am going to call him.",
    "Onu arayacağım.",
  ),
  "Belirti ortada": LessonHelp(
    "Kara bulut görüyorsun: yağmur geliyor.",
    "Gözünle görüyorsan going to.",
    "He is going to sneeze.",
    "Hapşıracak.",
  ),
  "Bence olacak": LessonHelp(
    "Kanıt yok, sadece fikrin var.",
    "I think ile başlıyorsan will kullan.",
    "I think it will snow.",
    "Bence kar yağacak.",
  ),
  "Shall I, Shall we": LessonHelp(
    "Shall sadece I ve we ile sorulur.",
    "Ben yapayım mı: Shall I. Yapalım mı: Shall we.",
    "Shall we go?",
    "Gidelim mi?",
  ),
};
