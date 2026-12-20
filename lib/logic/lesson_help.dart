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
};
