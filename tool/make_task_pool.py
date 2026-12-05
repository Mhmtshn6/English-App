"""Günlük görev havuzunu üretir: assets/tasks/pool.json

Görev kelimeleri normal paketlerde OLMAYAN kelimelerden seçilir (çakışanlar elenir).
Satır biçimleri:
  kelime:  ingilizce|türkçe|tür|örnek cümle|örnek çeviri
  cümle:   ingilizce cümle|türkçe çeviri|boşluk kelimesi

Çalıştırma:  python tool/make_task_pool.py
"""
import glob
import json
import re
import sys

HARD_WORDS = """
ubiquitous|her yerde bulunan|adj|Smartphones have become ubiquitous in daily life.|Akıllı telefonlar günlük hayatta her yerde bulunur hale geldi.
meticulous|titiz, çok dikkatli|adj|She keeps meticulous records of her expenses.|Harcamalarının titiz kayıtlarını tutar.
ambivalent|kararsız, karışık duygulu|adj|I feel ambivalent about moving abroad.|Yurt dışına taşınma konusunda kararsızım.
scrutinize|dikkatle incelemek|v|The committee will scrutinize every detail.|Komite her ayrıntıyı dikkatle inceleyecek.
alleviate|hafifletmek|v|This medicine will alleviate the pain.|Bu ilaç ağrıyı hafifletecek.
exacerbate|kötüleştirmek|v|Stress can exacerbate the symptoms.|Stres belirtileri kötüleştirebilir.
ephemeral|kısa ömürlü, geçici|adj|Fame on social media is often ephemeral.|Sosyal medyadaki ün çoğu zaman kısa ömürlüdür.
candid|açık sözlü, samimi|adj|Thank you for your candid answer.|Açık sözlü cevabın için teşekkürler.
diligent|çalışkan, özenli|adj|She is a diligent student who never misses a class.|Hiç ders kaçırmayan çalışkan bir öğrenci.
eloquent|etkili konuşan, belagatli|adj|He gave an eloquent speech at the wedding.|Düğünde etkileyici bir konuşma yaptı.
frivolous|boş, ciddiyetsiz|adj|Don't waste money on frivolous things.|Parayı boş şeylere harcama.
gregarious|sosyal, girişken|adj|My gregarious sister knows everyone in town.|Sosyal kız kardeşim kasabadaki herkesi tanır.
impeccable|kusursuz|adj|His English pronunciation is impeccable.|İngilizce telaffuzu kusursuz.
inadvertently|istemeden, farkında olmadan|adv|I inadvertently deleted the file.|Dosyayı farkında olmadan sildim.
lethargic|uyuşuk, halsiz|adj|I always feel lethargic after a big lunch.|Ağır bir öğle yemeğinden sonra hep uyuşuk hissediyorum.
mundane|sıradan, tekdüze|adj|He was tired of his mundane routine.|Tekdüze rutininden bıkmıştı.
nonchalant|umursamaz, kayıtsız|adj|She gave a nonchalant shrug.|Umursamaz bir şekilde omuz silkti.
obsolete|modası geçmiş, kullanılmayan|adj|Fax machines are almost obsolete now.|Faks makineleri artık neredeyse kullanılmıyor.
paradox|çelişki, paradoks|n|It is a paradox that the busiest people get the most done.|En meşgul insanların en çok iş bitirmesi bir paradoks.
quintessential|en tipik, özünü yansıtan|adj|Tea is the quintessential Turkish drink.|Çay en tipik Türk içeceğidir.
resilience|dayanıklılık, toparlanma gücü|n|Children often show remarkable resilience.|Çocuklar çoğu zaman şaşırtıcı bir dayanıklılık gösterir.
serendipity|güzel tesadüf|n|Meeting my best friend was pure serendipity.|En yakın arkadaşımla tanışmam tam bir güzel tesadüftü.
tenacious|azimli, inatçı|adj|She is tenacious and never gives up.|Azimlidir ve asla pes etmez.
unprecedented|eşi görülmemiş|adj|The city faced an unprecedented heatwave.|Şehir eşi görülmemiş bir sıcak dalgasıyla karşılaştı.
vindicate|haklı çıkarmak|v|The results vindicated her decision.|Sonuçlar onun kararını haklı çıkardı.
wary|temkinli, ihtiyatlı|adj|Be wary of messages asking for your password.|Şifreni isteyen mesajlara karşı temkinli ol.
zealous|gayretli, hevesli|adj|He is a zealous supporter of the local team.|Yerel takımın hevesli bir taraftarı.
abhor|nefret etmek, tiksinmek|v|I abhor any kind of cruelty to animals.|Hayvanlara yapılan her türlü zulümden nefret ederim.
belligerent|kavgacı, saldırgan|adj|The customer became belligerent and started shouting.|Müşteri saldırganlaştı ve bağırmaya başladı.
cajole|tatlı dille kandırmak|v|She cajoled her father into buying a puppy.|Babasını tatlı dille kandırıp yavru köpek aldırdı.
debilitating|güç tüketen, zayıf düşüren|adj|Migraines can be debilitating.|Migren insanı çok zayıf düşürebilir.
embellish|süslemek, abartmak|v|He tends to embellish his stories.|Hikâyelerini abartma eğilimindedir.
fastidious|titiz, mızmız|adj|My cat is fastidious about her food.|Kedim yemeği konusunda çok titizdir.
galvanize|harekete geçirmek|v|The speech galvanized the students.|Konuşma öğrencileri harekete geçirdi.
haphazard|gelişigüzel, plansız|adj|The books were stacked in a haphazard way.|Kitaplar gelişigüzel üst üste konmuştu.
idiosyncrasy|kişisel tuhaflık, huy|n|Talking to plants is one of his idiosyncrasies.|Bitkilerle konuşmak onun tuhaf huylarından biri.
juxtapose|yan yana koymak (karşılaştırmak)|v|The exhibition juxtaposes old and new photos.|Sergi eski ve yeni fotoğrafları yan yana koyuyor.
kudos|övgü, takdir|n|Kudos to the team for finishing early.|Erken bitirdiği için ekibe tebrikler.
lucid|açık, anlaşılır|adj|She gave a lucid explanation of the problem.|Sorunu açık ve anlaşılır biçimde açıkladı.
magnanimous|yüce gönüllü|adj|He was magnanimous in victory.|Zaferde yüce gönüllü davrandı.
nefarious|alçakça, kötü niyetli|adj|The villain had a nefarious plan.|Kötü adamın alçakça bir planı vardı.
ostentatious|gösterişçi|adj|They live in an ostentatious mansion.|Gösterişli bir malikânede yaşıyorlar.
placate|yatıştırmak, gönlünü almak|v|He bought flowers to placate his wife.|Karısının gönlünü almak için çiçek aldı.
quandary|ikilem|n|I'm in a quandary about which job to accept.|Hangi işi kabul edeceğim konusunda ikilemdeyim.
rebuke|azarlamak|v|The teacher rebuked him for being late.|Öğretmen geç kaldığı için onu azarladı.
superfluous|gereksiz, fazlalık|adj|Remove any superfluous words from your essay.|Kompozisyonundaki gereksiz kelimeleri çıkar.
trepidation|korku, endişe|n|She opened the letter with trepidation.|Mektubu endişeyle açtı.
unequivocal|kesin, net|adj|The answer was an unequivocal no.|Cevap kesin bir hayırdı.
venerable|saygıdeğer|adj|The venerable professor retired last year.|Saygıdeğer profesör geçen yıl emekli oldu.
whimsical|tuhaf ve eğlenceli, kaprisli|adj|The café has a whimsical design.|Kafenin tuhaf ve eğlenceli bir tasarımı var.
acrimonious|sert, kırıcı|adj|They had an acrimonious divorce.|Sert ve kırıcı bir boşanma yaşadılar.
benevolent|iyiliksever|adj|A benevolent stranger paid for our meal.|İyiliksever bir yabancı yemeğimizin parasını ödedi.
circumvent|atlatmak, etrafından dolanmak|v|They found a way to circumvent the rules.|Kuralları atlatmanın bir yolunu buldular.
deference|saygı, hürmet|n|He lowered his voice out of deference to the elderly.|Yaşlılara saygıdan sesini alçalttı.
esoteric|anlaşılması zor, az kişiye hitap eden|adj|The lecture was too esoteric for most students.|Ders çoğu öğrenci için fazla anlaşılmazdı.
fortuitous|tesadüfi, şans eseri|adj|Our meeting was entirely fortuitous.|Karşılaşmamız tamamen şans eseriydi.
gullible|saf, kolay kandırılan|adj|Don't be so gullible; it's a scam.|Bu kadar saf olma; bu bir dolandırıcılık.
hackneyed|basmakalıp, beylik|adj|The film was full of hackneyed jokes.|Film basmakalıp esprilerle doluydu.
impetuous|aceleci, düşüncesiz|adj|It was an impetuous decision.|Aceleyle verilmiş bir karardı.
laconic|az ve öz konuşan|adj|His laconic reply was just one word.|Az ve öz cevabı tek bir kelimeydi.
mitigate|azaltmak, hafifletmek|v|Trees help mitigate the effects of heat.|Ağaçlar sıcağın etkilerini azaltmaya yardım eder.
nostalgia|özlem, geçmişe duyulan hasret|n|Old songs fill me with nostalgia.|Eski şarkılar içimi geçmişe özlemle doldurur.
obstinate|inatçı|adj|The obstinate child refused to eat.|İnatçı çocuk yemeyi reddetti.
precarious|tehlikeli, güvencesiz|adj|The vase was in a precarious position.|Vazo tehlikeli bir yerde duruyordu.
relentless|amansız, aralıksız|adj|The rain was relentless all week.|Yağmur bütün hafta aralıksız yağdı.
sycophant|dalkavuk|n|The boss is surrounded by sycophants.|Patronun etrafı dalkavuklarla dolu.
tantamount|eşdeğer, aynı anlama gelen|adj|His silence was tantamount to a confession.|Sessizliği bir itirafla eşdeğerdi.
unscathed|yara almadan, zarar görmeden|adj|Everyone escaped the accident unscathed.|Herkes kazadan yara almadan kurtuldu.
vicarious|başkası aracılığıyla yaşanan|adj|I get vicarious pleasure from travel videos.|Seyahat videolarından başkası aracılığıyla keyif alırım.
wistful|hüzünlü bir özlemle|adj|She gave a wistful smile.|Hüzünlü bir özlemle gülümsedi.
conundrum|bilmece, çıkmaz|n|Choosing a name was a real conundrum.|İsim seçmek gerçek bir çıkmazdı.
dexterity|el becerisi, ustalık|n|Playing the piano requires dexterity.|Piyano çalmak el becerisi ister.
epiphany|aydınlanma anı|n|I had an epiphany in the shower.|Duşta bir aydınlanma anı yaşadım.
furtive|sinsi, gizlice yapılan|adj|He cast a furtive glance at his phone.|Telefonuna gizlice bir göz attı.
indelible|silinmez|adj|The trip left an indelible mark on me.|Gezi bende silinmez bir iz bıraktı.
inundate|boğmak, sel gibi gelmek|v|We were inundated with messages.|Mesaj yağmuruna tutulduk.
myriad|sayısız|adj|The city offers a myriad of options.|Şehir sayısız seçenek sunuyor.
plausible|akla yatkın, makul|adj|That's a plausible explanation.|Bu akla yatkın bir açıklama.
procrastinate|ertelemek (işi sürekli)|v|Stop procrastinating and start your homework.|Ertelemeyi bırak ve ödevine başla.
reticent|suskun, ketum|adj|He is reticent about his private life.|Özel hayatı hakkında ketumdur.
sporadic|ara sıra olan, düzensiz|adj|There were sporadic showers in the afternoon.|Öğleden sonra ara ara sağanak oldu.
tentative|geçici, kesin olmayan|adj|We made a tentative plan for Friday.|Cuma için kesin olmayan bir plan yaptık.
verbose|lafı uzatan, sözü bol|adj|His emails are always verbose.|E-postaları hep gereksiz uzundur.
"""

MID_WORDS = """
cluttered|dağınık, eşya dolu|adj|My desk is always cluttered.|Masam hep dağınıktır.
grumpy|huysuz, aksi|adj|He is grumpy before his morning coffee.|Sabah kahvesinden önce huysuzdur.
thrifty|tutumlu|adj|My grandmother was very thrifty.|Büyükannem çok tutumluydu.
nosy|meraklı, burnunu sokan|adj|Our nosy neighbor watches everyone.|Meraklı komşumuz herkesi izler.
clumsy|sakar, beceriksiz|adj|I'm so clumsy; I dropped my phone again.|Çok sakarım, telefonumu yine düşürdüm.
drowsy|uykulu, mahmur|adj|This medicine may make you drowsy.|Bu ilaç uyku yapabilir.
gloomy|kasvetli|adj|It was a gloomy winter day.|Kasvetli bir kış günüydü.
picky|seçici, titiz (yemekte)|adj|My son is a picky eater.|Oğlum yemek seçer.
hectic|yoğun, telaşlı|adj|I had a hectic week at work.|İş yerinde çok yoğun bir hafta geçirdim.
soggy|sırılsıklam, yumuşamış|adj|The cereal got soggy in the milk.|Gevrek sütte yumuşadı.
sturdy|sağlam|adj|We need a sturdy box for the books.|Kitaplar için sağlam bir kutu lazım.
bland|tatsız, yavan|adj|The soup was a bit bland.|Çorba biraz yavandı.
chilly|serin, soğukça|adj|It's chilly outside; take a jacket.|Dışarısı serin, ceket al.
fussy|mızmız, titiz|adj|The baby is fussy today.|Bebek bugün mızmız.
giddy|başı dönen, çok heyecanlı|adj|The kids were giddy with excitement.|Çocuklar heyecandan yerlerinde duramıyordu.
hoarse|kısık (ses)|adj|I'm hoarse from shouting at the match.|Maçta bağırmaktan sesim kısıldı.
itchy|kaşıntılı|adj|This sweater is itchy.|Bu kazak kaşındırıyor.
jittery|tedirgin, gergin|adj|Too much coffee makes me jittery.|Fazla kahve beni gerginleştiriyor.
knack|hüner, yatkınlık|n|She has a knack for languages.|Dillere yatkınlığı var.
lukewarm|ılık|adj|The tea is lukewarm now.|Çay artık ılık.
mellow|yumuşak, sakin|adj|The music had a mellow tone.|Müziğin yumuşak bir tınısı vardı.
nag|dır dır etmek|v|Stop nagging me about my room.|Odam hakkında dır dır etmeyi bırak.
outspoken|açık sözlü|adj|She is outspoken about her opinions.|Fikirlerini açıkça söyler.
peckish|biraz acıkmış|adj|I'm feeling a bit peckish.|Biraz acıktım.
quirky|ilginç, alışılmadık|adj|He has a quirky sense of humor.|Alışılmadık bir mizah anlayışı var.
rummage|karıştırmak, eşelemek|v|She rummaged in her bag for her keys.|Anahtarları için çantasını karıştırdı.
sloppy|özensiz, dağınık|adj|His handwriting is sloppy.|El yazısı özensiz.
tipsy|çakırkeyif|adj|He was a little tipsy after the party.|Partiden sonra biraz çakırkeyifti.
upbeat|neşeli, iyimser|adj|She stayed upbeat despite the problems.|Sorunlara rağmen neşeli kaldı.
vague|belirsiz, muğlak|adj|He gave a vague answer.|Belirsiz bir cevap verdi.
wobbly|sallanan, oynak|adj|This table is wobbly.|Bu masa sallanıyor.
yearn|hasret çekmek, özlemek|v|She yearned for her hometown.|Memleketine hasret çekti.
blunt|dobra, kör (bıçak)|adj|To be blunt, I didn't like it.|Açık konuşmak gerekirse beğenmedim.
cranky|huysuz|adj|The kids get cranky when they're tired.|Çocuklar yorulunca huysuzlaşır.
dread|korkmak, çekinmek|v|I dread going to the dentist.|Dişçiye gitmekten korkuyorum.
errand|ayak işi|n|I have a few errands to run.|Halletmem gereken birkaç ayak işi var.
flaky|güvenilmez, sözünde durmayan|adj|He is flaky; he always cancels plans.|Güvenilmezdir, planları hep iptal eder.
gadget|alet, küçük cihaz|n|He loves kitchen gadgets.|Mutfak aletlerine bayılır.
hunch|önsezi|n|I have a hunch she will call.|Arayacağına dair bir önsezim var.
jot down|not almak|phr|Let me jot down your number.|Numaranı not edeyim.
leftovers|artık yemek|n|We had leftovers for dinner.|Akşam yemeğinde artan yemekleri yedik.
mumble|mırıldanmak|v|Don't mumble; speak clearly.|Mırıldanma, açık konuş.
nap|şekerleme, kısa uyku|n|I took a short nap after lunch.|Öğle yemeğinden sonra kısa bir şekerleme yaptım.
overwhelmed|bunalmış|adj|I feel overwhelmed by all this work.|Bu kadar işten bunaldım.
pal|kanka, arkadaş|n|He's been my pal since school.|Okuldan beri kankamdır.
queasy|midesi bulanan|adj|I feel queasy on boats.|Teknede midem bulanır.
rant|söylenmek, veryansın etmek|v|He ranted about the traffic.|Trafik hakkında veryansın etti.
scruffy|pejmürde, dağınık|adj|He looked scruffy after the trip.|Yolculuktan sonra pejmürde görünüyordu.
tidy up|toparlamak|phr|Please tidy up your room.|Lütfen odanı topla.
unwind|gevşemek, kafa dinlemek|v|I unwind by reading.|Kitap okuyarak kafa dinlerim.
whine|sızlanmak|v|Stop whining and help me.|Sızlanmayı bırak da yardım et.
binge|aşırıya kaçmak (izleme, yeme)|v|We binged the whole series.|Bütün diziyi bir oturuşta izledik.
cozy|sıcak, rahat|adj|The café was small and cozy.|Kafe küçük ve sıcacıktı.
dawdle|oyalanmak|v|Don't dawdle; we're late.|Oyalanma, geç kaldık.
fidget|kıpır kıpır olmak|v|The kids fidgeted during the speech.|Çocuklar konuşma sırasında yerinde duramadı.
glimpse|bir anlık görüş|n|I caught a glimpse of the singer.|Şarkıcıyı bir anlığına gördüm.
"""

HARD_SENTENCES = """
Had I known, I would have called you.|Bilseydim seni arardım.|known
Not only did he win, he also broke the record.|Sadece kazanmakla kalmadı, rekoru da kırdı.|broke
Hardly had we arrived when it started to rain.|Daha yeni varmıştık ki yağmur başladı.|arrived
She is said to have lived in Paris for years.|Yıllarca Paris'te yaşadığı söyleniyor.|said
I'd rather you didn't tell anyone about this.|Bunu kimseye söylemesen daha iyi olur.|rather
No sooner had I sat down than the phone rang.|Oturur oturmaz telefon çaldı.|sooner
Were I in your shoes, I would apologize.|Senin yerinde olsam özür dilerdim.|shoes
It's high time we started saving money.|Para biriktirmeye başlamamızın vakti çoktan geldi.|time
Little did they know what was about to happen.|Neler olacağından hiç haberleri yoktu.|Little
The more you practice, the easier it gets.|Ne kadar çok pratik yaparsan o kadar kolaylaşır.|easier
He must have forgotten about our meeting.|Toplantımızı unutmuş olmalı.|forgotten
You needn't have bought me a present.|Bana hediye almana gerek yoktu.|needn't
By the time you arrive, we will have left.|Sen gelene kadar biz çoktan gitmiş olacağız.|left
Seldom have I seen such a beautiful sunset.|Nadiren böyle güzel bir gün batımı gördüm.|Seldom
I wish I had studied harder for the exam.|Keşke sınava daha çok çalışsaydım.|wish
Under no circumstances should you open this door.|Bu kapıyı hiçbir koşulda açmamalısın.|circumstances
She couldn't help laughing at his joke.|Onun şakasına gülmeden edemedi.|help
The project, despite many setbacks, was a success.|Proje, birçok aksiliğe rağmen, başarılı oldu.|despite
He denied having taken the money.|Parayı aldığını inkâr etti.|denied
It was not until midnight that he came home.|Eve ancak gece yarısı geldi.|until
I'm used to getting up early now.|Artık erken kalkmaya alışkınım.|used
Should you need anything, just let me know.|Bir şeye ihtiyacın olursa haber ver yeter.|Should
They had the car repaired last week.|Arabayı geçen hafta tamir ettirdiler.|repaired
He talks as if he knew everything.|Her şeyi biliyormuş gibi konuşuyor.|if
Rarely does she complain about anything.|Nadiren bir şeyden şikâyet eder.|Rarely
I'd have helped you if you had asked.|Sorsaydın sana yardım ederdim.|asked
There is no point in waiting any longer.|Daha fazla beklemenin anlamı yok.|point
She ended up moving to another city.|Sonunda başka bir şehre taşındı.|ended
Much as I like him, I can't trust him.|Onu ne kadar sevsem de ona güvenemem.|Much
The meeting has been put off until Monday.|Toplantı pazartesiye ertelendi.|off
"""

MID_SENTENCES = """
I have been learning English for two years.|İki yıldır İngilizce öğreniyorum.|learning
Could you turn down the music, please?|Müziğin sesini kısabilir misin lütfen?|turn
I'm looking forward to seeing you again.|Seni tekrar görmeyi dört gözle bekliyorum.|forward
She has never been to London before.|Daha önce hiç Londra'ya gitmedi.|never
If it rains tomorrow, we will stay home.|Yarın yağmur yağarsa evde kalacağız.|rains
We ran out of milk this morning.|Bu sabah sütümüz bitti.|ran
He gave up smoking last year.|Geçen yıl sigarayı bıraktı.|gave
I can't afford a new car right now.|Şu an yeni bir araba almaya gücüm yetmez.|afford
The film was so boring that I fell asleep.|Film o kadar sıkıcıydı ki uyuyakaldım.|boring
You should take care of yourself.|Kendine iyi bakmalısın.|care
I didn't expect to see you here.|Seni burada görmeyi beklemiyordum.|expect
She is good at solving problems.|Sorun çözmekte iyidir.|solving
Let's get together this weekend.|Bu hafta sonu buluşalım.|together
He apologized for being late.|Geç kaldığı için özür diledi.|apologized
I need to pick up my sister from school.|Kız kardeşimi okuldan almam gerekiyor.|pick
They are planning to move abroad.|Yurt dışına taşınmayı planlıyorlar.|planning
Don't forget to lock the door.|Kapıyı kilitlemeyi unutma.|lock
It took me an hour to get here.|Buraya gelmem bir saatimi aldı.|took
I'm not sure what to do next.|Sırada ne yapacağımdan emin değilim.|sure
We should have left earlier.|Daha erken çıkmalıydık.|should
She reminded me to call my mother.|Annemi aramamı bana hatırlattı.|reminded
This is the best book I have ever read.|Bu okuduğum en iyi kitap.|ever
He is used to working at night.|Gece çalışmaya alışkın.|used
Would you mind opening the window?|Pencereyi açar mısın?|mind
I'm sorry to keep you waiting.|Seni beklettiğim için üzgünüm.|waiting
They called off the match because of rain.|Yağmur yüzünden maçı iptal ettiler.|called
How long does it take to get there?|Oraya gitmek ne kadar sürer?|take
I wish you a happy birthday.|Sana mutlu bir doğum günü dilerim.|wish
Can you look after my cat this weekend?|Bu hafta sonu kedime bakabilir misin?|after
It depends on the weather.|Havaya bağlı.|depends
"""


def existing_words():
    s = set()
    for f in glob.glob('assets/words/*.json') + glob.glob('assets/packs/*.json') + glob.glob('packs/*.json'):
        try:
            d = json.load(open(f, encoding='utf-8'))
        except Exception:
            continue
        ws = d.get('words', []) if isinstance(d, dict) else d
        for w in ws:
            if isinstance(w, dict) and 'en' in w:
                s.add(w['en'].lower())
    return s


def slug(t):
    return re.sub(r'[^a-z0-9]+', '_', t.lower()).strip('_')


def words(block, kind, have):
    out, dropped = [], []
    for line in block.strip().splitlines():
        en, tr, pos, ex, ex_tr = [p.strip() for p in line.split('|')]
        if en.lower() in have:
            dropped.append(en)
            continue
        out.append({'id': f'tw_{slug(en)}', 'en': en, 'tr': tr, 'pos': pos,
                    'ex': ex, 'exTr': ex_tr, 'k': kind})
    return out, dropped


def sentences(block, kind):
    out = []
    for i, line in enumerate(block.strip().splitlines()):
        en, tr, key = [p.strip() for p in line.split('|')]
        tokens = [re.sub(r"[^\w']", '', t) for t in en.split()]
        if key not in tokens:
            sys.exit(f'Boşluk kelimesi cümlede yok: {key} / {en}')
        if len(en.split()) > 11:
            sys.exit(f'Cümle dizme için fazla uzun: {en}')
        out.append({'id': f'ts_{kind[0]}{i + 1:03d}', 'en': en, 'tr': tr, 'key': key, 'k': kind})
    return out


def main():
    have = existing_words()
    hard, d1 = words(HARD_WORDS, 'hard', have)
    mid, d2 = words(MID_WORDS, 'mid', have)
    ids = [w['id'] for w in hard + mid]
    if len(ids) != len(set(ids)):
        sys.exit('Aynı kelime iki kez var')
    pool = {
        'version': 1,
        'words': hard + mid,
        'sentences': sentences(HARD_SENTENCES, 'hard') + sentences(MID_SENTENCES, 'mid'),
    }
    with open('assets/tasks/pool.json', 'w', encoding='utf-8') as f:
        json.dump(pool, f, ensure_ascii=False, separators=(',', ':'))
    print(f'zor kelime {len(hard)}, orta kelime {len(mid)}, cümle {len(pool["sentences"])}')
    if d1 or d2:
        print('paketlerde olduğu için elenen:', ', '.join(d1 + d2))


if __name__ == '__main__':
    main()
