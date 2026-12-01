# Tech Debt Tycoon — Kullanım Kılavuzu

Bir yazılım girişiminin CTO'susun. Her hafta tek bir karar veriyorsun ve
o kararın bedelini sen ödüyorsun. Hedef: şirket değerlemesini
**1.000.000$**'a çıkarmak.

---

## 1. Oyunun amacı

| | |
| --- | --- |
| **Kazanma** | Değerleme 1.000.000$'a **rakipten önce** ulaşır (Unicorn 🦄) |
| **Süre** | Dengeli oynarsan ortalama **28 hafta** |
| **Kaybetme** | Dört yoldan biri (aşağıda) |

### Rakip: Scaleflow

Aynı pazarda, altı ay önce kurulmuş bir şirket var ve arka planda o da
büyüyor. **1.000.000$'a senden önce ulaşırsa kaybedersin.**

Rakip senin ne yaptığına bakmıyor; kendi işini yapıyor ve büyümesi
bileşik — her hafta biraz daha hızlanıyor. Ofis ekranının en üstündeki
değerleme çubuğunda bir işaret olarak duruyor: işaret senin yeşil
çubuğunun önündeyse geridesin ve kırmızı yanar.

Bu oyundaki tek zaman baskısı. Onsuz "yavaş ama risksiz" oynamak her
zaman kazanıyordu — ölçtük, **%100**. Gerçek bir girişimde de yavaşlık
bedava değildir.

Birkaç olay kartı rakibe doğrudan dokunuyor: ekibinle açık konuşmak
onların transfer girişimini boşa çıkarıyor, basına abartılı konuşmak
rakibi harekete geçiriyor.

Oyun tamamen çevrimdışı çalışır, internet istemez ve ilerlemeni
otomatik kaydeder. Uygulamayı kapatıp açtığında kaldığın haftadan devam
edersin — hatta bir olay kartı ekranındayken kapatsan bile aynı kararla
karşılaşırsın.

---

## 2. Senin karakterin

Oyuna ilk girdiğinde kendine bir **ad** ve **avatar** seçersin. Bu
sadece süs değil:

- Ofis ekranı sana adınla sesleniyor.
- Skor karnende senin adın ve yüzün var — paylaştığında "birinin"
  karnesi oluyor, anonim bir tablo değil.
- Profil oyuna değil **sana** ait: yeni oyun başlattığında sıfırlanmaz.

Sağ üstteki avatarına dokunarak istediğin zaman değiştirebilirsin.

## 3. Beş kaynak

Ekranın üstündeki panelde her zaman beş sayı var. Oyun bu beşinin
birbirine bağlı olması üzerine kurulu.

### 💰 Bütçe
Kasandaki nakit. Her hafta gelir girer, maaşlar çıkar.
**0$'a düşerse iflas edersin.**

### 📈 Değerleme
Şirketin değeri. Kazanmak için 1.000.000$ olmalı.
**Ana büyüme kaynağı tek tek aksiyonlar değil, gelirin kendisidir.**
Her hafta değerleme, haftalık gelirinin bir katı kadar büyür — ama bu
büyüme teknik borç ve moral tarafından kısılır.

### 💵 Haftalık Gelir
Ürünün her hafta kazandırdığı para. Aksiyonlarla ve işe alımlarla
büyür. Değerleme büyümesinin motorudur: **geliri büyütmek, değerlemeyi
büyütmenin en sağlam yoludur.**

### ⚠️ Teknik Borç (%0–100)
Kod kalitesi açığı. Üç şekilde zarar verir:

- **%60 üstünde** gelirinin bir kısmını yemeye başlar ve ekip her hafta
  moral kaybeder.
- **%80 üstünde** moral kaybı ikiye katlanır.
- **%100'e ulaşırsa sunucular yanar ve oyun biter.**

Ve en önemlisi: **hiçbir şey yapmasan bile her hafta kendiliğinden
artar.** Başta haftada 3 puan, oyun ilerledikçe 8 puana kadar çıkar —
kod tabanı büyüdükçe aynı özen daha az yetiyor.

### ❤️ Ekip Morali (%0–100)
Ekibin hâli — ve **her hafta kendiliğinden düşen** bir kaynak:

- **Her hafta -1** doğal aşınma. Ekip 3 kişiyi geçince -2, 6 kişiyi
  geçince -3: büyüyen ekibin koordinasyon maliyeti.
- **Ekibin pasif moral katkısı %75'in üstünde işlemez.** İyi bir ekip
  seni batmaktan korur, coşkuya çıkarmaz. O eşiğin üstüne çıkmak
  bilinçli bir karar gerektirir (Ekip Motivasyonu, refactoring, bazı
  olay seçenekleri).
- **%70 altında** hem nakit girişin hem değerleme büyümen azalmaya
  başlar. %0'da üretkenlik 0,55 katına iner.
- **%0'a düşerse ekip toplu istifa eder ve oyun biter.**

> Üst üste feature çıkarmak morali eritir: her feature -6, üstüne
> haftalık aşınma. Durmadan hız yapan ekip tükenir — simülasyonda
> "hep hızlı git" oynayan oyuncuların **%67'si moralden** kaybediyor.

> **Net Nakit Akışı** satırı en çok gözden kaçan sayıdır: gelir eksi
> maaşlar. Negatifse her hafta para kaybediyorsun demektir.

---

## 3.5. Nereden başlıyorsun?

Yeni oyuna başlarken üç senaryodan birini seçiyorsun. Seçim oyunu
baştan değiştiriyor: ilk beş haftada sorduğun soru farklı oluyor.

| Senaryo | Başlangıç | İlk sorun |
| --- | --- | --- |
| **Garaj** | 15.000$ · %10 borç · ekip yok | Nasıl büyümeye başlarım? |
| **Yatırım Almış** | 55.000$ · %15 borç · 1 kişi · rakip önde | Bu parayı ne kadar hızlı harcamalıyım? |
| **Devralınan Kod** | 25.000$ · **%45 borç** · 2 kişi · 4.500$ gelir | Bu borcu nasıl ödeyeceğim? |

Üçü de kazanılabilir ve hiçbiri "kolay mod" değil — binlerce simülasyonla
ölçüldü. Garaj temel denge (%94 kazanma), Yatırım daha hızlı ama rakip
gerçek bir tehdit (%76), Devralınan Kod borçla boğuşuyor (%89).

Oyunu bitirdikten sonra **"Yeniden Dene"** dediğinde yine senaryo
seçimi açılır. Beşinci kez aynı açılışla başlamak kimseyi geri
getirmiyor.

---

## 3.6. Ofis sahnesi

Ofis ekranının üstünde şirketinin görüntüsü var ve bu görüntü süs
değil — bütün sayıların tek bakışta okunan hâli:

| Gördüğün | Anlamı |
| --- | --- |
| **Masa sayısı** | Kadron (5'ten fazlaysa fazlası `+N` olarak yazılı) |
| **Ekran rengi** | Teknik borç: yeşil terminal → sarı uyarı → kırmızı |
| **Sunucu rafı ışıkları** | Borç yükseldikçe kırmızıya döner; %80'i geçince raftan duman çıkar |
| **Oturuş** | Moral düştükçe omuzlar düşer |
| **Yerdeki kahve bardakları** | Moral %60'ın altına indiğinde birikmeye başlar |
| **Penceredeki bina** | Scaleflow. Sen büyüdükçe kısalır; o öne geçtiğinde kırmızıya döner |

Mavi olan sensin.

---

## 4. Hedefler seni yönlendirir

Ofis ekranında her zaman **tek bir hedef** görürsün ve o hedefi sana
**bir ekip arkadaşın anlatır**. Kim anlattığı hedefin konusuna göre
değişir: büyüme ve işe alım Mert'ten, refactoring ve teknik borç
Zeynep'ten, kriz ve moral Elif'ten gelir.

> 🧔 **Mert** · Vizyoner CEO
> "Tek başına 1.000.000$'a çıkamazsın. Önce bir mühendis."

Hedefin işaret ettiği aksiyon kartı yeşil çerçeveyle vurgulanır, yani
nereye dokunacağını aramak zorunda kalmazsın.

### Hedefi tamamlayınca ne oluyor

Hedef tamamlandığında karşına kuru bir "tebrikler" çıkmaz; **ne olduğunu
gösteren bir sahne** açılır:

1. **Terminal paneli** — arka planda olan işin dökümü satır satır akar.
   İlk feature'ını çıkardığında `git push`, CI boru hattı, geçen build,
   düşük test kapsamı uyarısı ve production'a çıkış; bir refactoring
   sprintinde taranan satırlar, bölünen dosyalar, eklenen testler.
   Beklemek istemezsen panele dokunup atlarsın.
2. **Karakterin yorumu** — hedefi sana veren kişi sonucu anlatır.
3. **Sıradaki hedefin brifingi** — bir sonraki aşamayı kim verecekse o
   kişi devralır, böylece boşlukta kalmazsın.

Her tamamlanan hedef ayrıca **danışman hakkı kazandırır** (en fazla 4).

Aynı anda tek hedef gösterilmesi bilinçli: liste hâlinde vermek
yönlendirme olmaktan çıkıp yapılacaklar listesine dönüşürdü.

## 5. Haftalık aksiyonlar

Her hafta **tek bir** aksiyon seçersin. Kartların üstünde etkileri
yazılıdır — oyun sürpriz ceza üzerine değil, bilinçli ödün verme
üzerine kuruludur.

| Aksiyon | Ne yapar | Bedeli |
| --- | --- | --- |
| 🚀 **Hızlı Feature Çıkar** | En yüksek gelir ve değerleme sıçraması | `+%15` teknik borç, `-%6` moral |
| ✅ **Temiz Kod & Test Yaz** | Dengeli gelir, borç üretmez | Daha az gelir |
| 🔧 **Refactoring Sprinti** | `-%25` teknik borç, `+%8` moral | O hafta kayda değer gelir yok |
| ❤️ **Ekip Motivasyonu** | `+%20` moral | `-3.000$` bütçe |
| 👤 **İşe Alım** | Ekibe kalıcı biri katılır | Tek seferlik ücret + haftalık maaş |

**Altın kural:** Sadece "Hızlı Feature Çıkar" oynayan oyuncu **her zaman**
kaybeder. Simülasyonda bu stratejinin kazanma oranı %0'dır — teknik borç
her seferinde sunucuları yakar.

---

## 6. İşe alım

Dört rol var ve **dördü de ayrı bir şeyde en iyi** — "her zaman doğru
olan" bir seçim yok:

| Rol | Maaş | Gelir | Borç | Moral | Neden alınır |
| --- | --- | --- | --- | --- | --- |
| **Junior** | 800$ | 500$ | **+3** | **+2** | En ucuzu ve ekibe en çok moral katanı. Karşılığında en çok borcu da o üretir |
| **Mid** | 1.500$ | **1.400$** | 0 | 0 | **Gelir makinesi**: maaş başına en çok geliri o getirir (0,93). Borca ve morale dokunmaz |
| **Senior** | 2.600$ | 2.000$ | -2 | +2 | Her işi yapar. Ekibin en pahalı üyesi |
| **DevOps** | 2.300$ | 1.400$ | **-4** | +1 | Teknik borcu en hızlı eriten rol |

İşe alımın tek seferlik maliyeti haftalık maaşın iki katıdır.

### Aday pazarı

Karşına her zaman **5 aday** çıkar ve bunlar sabit değildir:

- **İsimleri ve unvanları var.** Aynı rolden iki aday aynı kişi
  değildir; maaşları ±%15, gelir katkıları ±%20 oynar. Aynı isim
  havuzda iki kez çıkmaz.
- **Havuz tek bir role yığılmaz.** Aynı seviyeden en fazla 2 aday
  bulunur, yani her zaman en az üç farklı rol arasından seçersin.
- **Şirketin durumu havuzu değiştirir.** Değerlemen yükseldikçe
  kıdemli aday ağırlığı artar (junior ağırlığı düşer); **moralin
  düşükse adaylar daha yüksek maaş ister** — kötü ün bedava değil.
- **Süreleri farklı.** Her aday 1–4 hafta durur, hepsi aynı anda
  değişmez. Almazsan gider ve hafta özetinde yazar: *"Nehir Sarı
  başka şirkete gitti."* Son haftasında kart kırmızı uyarı verir.
  Pratikte her hafta birkaç yeni yüz görürsün.

Bazı adayların **özelliği** olur:

| Özellik | Etkisi |
| --- | --- |
| 🏳 Scaleflow'dan geliyor | İşe alırsan rakibin değerlemesi 15.000$ düşer |
| ⚡ Hızlı öğreniyor | Junior 6 değil 4 haftada yükselir |
| ⭐ Yıldız | Gelir +%50, maaş +%40 |
| 🔋 Tükenmiş | Ucuz, ama ekibin moralini aşağı çeker |

### Pazarlık

Bir adaya dokununca üç teklif çıkar ve **üçü de bedelini önceden
söyler**:

| Teklif | Sonuç |
| --- | --- |
| **İstediğini öde** | Kesin kabul eder |
| **Pazarlık et** | Maaş %20 düşer, ama reddedebilir — ekranda kabul ihtimali yazılıdır |
| **Yüksek teklif** | Maaş %20 artar, kesin kabul eder ve **ekip morali yükselir** |

Pazarlık reddedilirse **haftan yanmaz, adayı kaybedersin**. Pazarlık
büyük ve itibarlı bir şirkette kolay, moralin düşükken zor; yıldızlar
nazlı, tükenmişler razıdır.

### Junior'lar yükselir

İşe aldığın junior **6 hafta sonra Mid seviyesine çıkar** (hızlı
öğrenense 4): geliri artar, borç üretmeyi bırakır, maaşı bir miktar
yükselir. Ucuz ve borçlu bir başlangıç, beklemeye değer bir yatırıma
dönüşebilir.

### Aynı rolden çok almak işe yaramıyor

Pasif etkilerde **azalan verim** var: en güçlü katkı tam sayılır,
ikincisi %60'ı, üçüncüsü %35'i, dördüncüsü %20'si kadar.

| DevOps sayısı | Borç etkisi |
| --- | --- |
| 1 | -4 |
| 2 | -6 |
| 3 | -7 |
| 4 | -8 |

Üstüne, **ekip büyüdükçe teknik borcun doğal artışı da büyüyor** (her
3 kişiye +1). Daha çok mühendis, daha çok kod, daha çok borç.

Bunlar bir denge yaması değil, bir ders: tek bir rolü istifleyerek
teknik borcu "kapatamazsın". Dört DevOps'la borcu dizginleyebilirsin
ama haftada 9.200$ maaş öderken büyüyemezsin.

## 7. Bölümler ve sonuçlar

Oyun dört bölüme ayrılıyor; bölüm değerlemene göre ilerliyor ve her
birinde bir karakter sahneyi açıyor:

| Bölüm | Eşik | Ton |
| --- | --- | --- |
| **1. Garaj** | 0$ | Bir oda, bir fikir |
| **2. Tohum** | 150.000$ | Para geldi, izleyen var |
| **3. Büyüme** | 400.000$ | Kullanıcılar geldi, sistem zorlanıyor |
| **4. Ölçeklenme** | 700.000$ | Unicorn mesafede, her hata pahalı |

Bölümler mekaniği değiştirmiyor, tonu değiştiriyor. Hangi bölümde
olduğun ofis ekranının üstünde yazılı.

**Seçimlerin geri döner.** Bazı kararlar anında bedel ödetmiyor ama
haftalar sonra kapıyı çalıyor. Güvenlik açığını görmezden gelirsen dört
hafta sonra ifşa edilir; Zeynep'in istifa sinyaline zamla karşılık
verirsen üç hafta sonra gerçekten gider; Can'ın yetkilerini kısmazsan
ikinci kazayı yapar. Bu takip olayları rastgele çıkmaz — **senin
seçiminin sonucudur.**

## 8. Olay kartları

Hafta kapandığında bir olay çıkabilir (ilk hafta hariç). Teknik borcun
yüksekse olay çıkma ihtimali artar — borçlu kod daha çok sürpriz üretir.

Her kartın 2–3 seçeneği vardır ve **her seçeneğin bedeli önceden
görünür**. Bedava doğru cevap yoktur.

Bazı seçenekler krizi "çözmüş" sayılır ve skoruna **çözülen kriz** olarak
yazılır. Genelde bunlar kısa vadede daha pahalı, uzun vadede daha ucuz
olanlardır.

Örnek: *Cuma 17:55'te deploy baskısı.* Hemen çıkarsan gelir ve değerleme
kazanırsın ama teknik borç ve moral bedelini ödersin. Pazartesiye
ertelersen daha az kazanır, krizi çözmüş olursun.

### Her oyunda aynı kartlar gelmiyor

Havuzda 23 rastgele kart var ve hepsi her oyunda çıkmıyor. Kartlar
**durumuna bağlı**: nöbet sırası tartışması ancak ekip büyüdüğünde
çıkar, "baştan yazalım" teklifi ancak teknik borç yükseldiğinde gelir,
geçilen güvenlik denetimi ancak açığı zamanında kapattıysan görünür.

Yani tek başına ve borçsuz ilerleyen oyuncuyla kalabalık ve borçlu
ilerleyen oyuncu **farklı kartlar görüyor**.

### Verdiğin karar haftalar sonra geri dönüyor

İki tür gecikmeli sonuç var.

**Olay zincirleri.** Bir seçim iz bırakır, sonucu sonra gelir. Güvenlik
açığını örtbas edersen birkaç hafta sonra ifşa edilirsin. Zeynep'e zam
yapıp sorununu çözmezsen istifa eder.

**Aksiyon yankıları.** Aynı haftalık kararı üst üste vermek de iz
bırakır:

| Kalıp | Birkaç hafta sonra |
| --- | --- |
| 2× Hızlı Feature Çıkar | Prod'da ödeme bug'ı |
| 3× Temiz Kod & Test Yaz | Test altyapısı oturur (ödül) |
| 3× Refactoring Sprinti | Yatırımcı "ne çıkardınız" diye arar |
| 2× Ekip Motivasyonu | İyilik beklentiye dönüşür |

İlk seferinde haberin olmaz — bu kasıtlı, çünkü önceden söylense yine
kartın altındaki yeşil/kırmızı satırlara bakıp karar verirdin. Bir kez
yaşadıktan sonra kartta uyarı çıkar: *"Bunu 2 hafta üst üste oynadın.
Nasıl bittiğini biliyorsun."* Ondan sonrası bilinçli tercih.

---

## 9. Danışman (ipucu sistemi)

Ofis ekranındaki **Danışman** satırına dokunursan o anki durumunun en
kritik sorununu ve ne yapman gerektiğini söyler.

- Her oyunda **3 ücretsiz ipucu** hakkın var.
- Hak, paneli açtığında değil **"Danışmana sor"a bastığında** harcanır —
  yanlışlıkla açıp kapatmak hak yakmaz.
- **Bir hafta, bir hak.** Aynı hafta ikinci kez sorarsan hak harcanmaz
  ve aynı tavsiye açık gelir. Tavsiye zaten o anki durumdan türetiliyor;
  durum değişmediyse aynı cümle için ikinci kez ödemek anlamsız olurdu.
  Danışman satırı "Bu hafta zaten sordun" yazar.
- Haklar bitince reklam izleyip danışman tutabilirsin (her reklam +1 hak).
- Danışmanın önerdiği aksiyon kartı ofis ekranında yeşil çerçeveyle
  **vurgulanır**.

Danışman tek bir şey söyler, liste vermez: en acil olan ne ise onu.

---

## 10. Ekranlar

### 🖥 Ofis
Ana ekran. Metrikler, duruma göre konuşan karakterler, danışman ve
haftalık aksiyonlar. Okunacak şeyler üstte, dokunulacak şeyler altta —
tek elle oynanabilsin diye.

### 👥 Ekip
Kadron, herkesin net katkısı ve işe alım. Ekibin toplam pasif borç/moral
etkisini de burada görürsün.

### 📖 Sözlük
17 yazılım terimi. Her birinde üç parça var: **nedir**, **gerçek hayatta
neye benzer** ve **oyunda hangi sayıya dokunur**. Arama Türkçe karaktere
duyarsızdır — "borc" yazarsan "borç" içerenleri bulur.

### 🕘 Log & Kariyer
Geçmiş oyunların, en yüksek değerlemen, Unicorn sayın ve her oyunun
sonundaki CTO notu.

---

## 11. Karakterler

| | |
| --- | --- |
| **Mert** — Vizyoner CEO | Hızlı büyüme baskısı yapar. Teknik borcun ne olduğunu bilir, sadece önemsemez. |
| **Zeynep** — Senior Backend Architect | Temiz kod savunucusu. Teknik borç %60'ı geçince kibarlığı bırakır. |
| **Can** — Stajyer / Junior | Son derece hevesli, son derece tehlikeli. Production'a erişimi olmamalıydı. |
| **Elif** — QA & DevOps | Test kapsamını, pipeline'ı ve sunucu sağlığını bir ebeveyn gibi takip eder. |

Kim konuşacağı duruma göre seçilir: borç yüksekse Zeynep, moral düşükse
Elif, bütçe kritikse Mert.

---

## 12. Kazanmak için strateji

1. **Erken işe al.** Tek başına 1.000.000$'a çıkamazsın. Bütçen uygunsa
   ilk haftalarda birini al; gelir katkısı erken başlasın.
2. **Geliri büyüt.** Değerleme gelirden besleniyor. Erken gelir artışı
   sonraki her haftaya faiz gibi işler.
3. **Teknik borcu %60'ın altında tut.** Bu eşiği geçince gelirin kesilir
   ve moral erimeye başlar. İki "Hızlı Feature" sonrası bir
   "Refactoring Sprinti" iyi bir ritimdir.
4. **Morali %70'in üstünde tut.** Altına inince her şey yavaşlar.
5. **Net nakit akışına bak.** Negatifse bordro seni yiyor demektir.
6. **Oyalanma.** Teknik borcun doğal artışı zamanla hızlanır; uzayan
   oyun giderek zorlaşır.

> Ölçüm sonucu: dengeli oynayan oyuncuların **%99'u** kazanıyor,
> rastgele oynayanların **%56'sı**, sadece feature çıkaranların **%0'ı**.

---

## 13. Oyun sonu

Oyun bittiğinde bir **CTO Karnesi** çıkar: kaç hafta dayandığın, final
değerlemen, çözdüğün kriz sayısı ve son teknik borç/moral durumun.
Karneyi görsel olarak paylaşabilirsin.

Her tamamlanan oyun "Log & Kariyer" sekmesine kaydedilir. Yarıda
bıraktığın oyun kaydedilmez — yarıda bırakılan oyun bir sonuç değildir.

---

## 14. Sık sorulanlar

**İnternet gerekiyor mu?**
Hayır. Oyun tamamen çevrimdışı çalışır. Reklamlar bile sahtedir.

**İlerlemem kaybolur mu?**
Hayır, her karardan sonra otomatik kaydedilir.

**Yeni oyuna nasıl başlarım?**
Sağ üstteki yenile simgesi. Onay ister, çünkü devam eden oyun silinir.

**Animasyonlar rahatsız ediyor.**
Telefonunun erişilebilirlik ayarlarından "hareketi azalt" seçeneğini
açarsan oyundaki bütün animasyonlar kapanır.

**Oyun çok kolay/zor.**
Denge `lib/data/game_balance.dart` dosyasındaki tek bir sınıfta toplanmış
durumda; `dart run tool/balance_sim.dart` ile değişikliğin etkisini
ölçebilirsin.
