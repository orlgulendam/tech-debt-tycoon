import '../models/code_review_card.dart';

/// Mülakat kartları: soruyu sen seçiyorsun.
///
/// Diğer türlerde oyuncu cevap verir; burada **soruyu** verir. Ölçülen
/// şey teknik bilgi değil, bilgiyi ortaya çıkarma becerisi: yanlış soru
/// adayın gerçek seviyesini göstermez, herkesin ezberlediği cevabı
/// getirir. Sen de bilmeden işe alırsın.
///
/// Birkaç kartta yanlış soru haftalar sonra kötü işe alım olarak geri
/// dönüyor (bkz. [CodeOption.followUpId]) — mülakattaki yüzeysel sorunun
/// bedeli mülakatta değil, aylar sonra ödenir.
const List<CodeReviewCard> kCodeReviewsInterview = [
  CodeReviewCard(
    id: 'review_mulakat_senior_saga',
    patternId: 'mulakat_derinlik',
    patternName: 'Senior aday: Saga',
    kind: ReviewKind.interview,
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 7,
    scenario:
        'Aday özgeçmişinde "dağıtık işlemler, Saga deseni" yazmış ve '
        'senior maaşı istiyor. Yarım saatimiz var. Hangi soruyu '
        'soracağız?',
    question: 'Adaya hangi soruyu sorarsın?',
    explanation:
        'Mülakat sorusunun değeri, **doğru ve yanlış cevabı ayırt edip '
        'etmediğiyle** ölçülür. "Saga nedir" sorusunun cevabı ilk arama '
        'sonucunda yazıyor — hiç Saga kurmamış biri de kusursuz '
        'anlatır. Yani soru ayırt etmiyor.\n\n'
        'Yaşanmış bir olay sorulduğunda uydurmak zorlaşır: telafi adımı '
        'başarısız olunca ne yaptıklarını yalnızca gerçekten yaşayan '
        'anlatabilir, çünkü cevap kitapta yok. İyi mülakat sorusu '
        'bilgiyi değil **izi** arar.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Kurduğun bir Saga\'da telafi başarısız olunca ne oldu?',
        isCorrect: true,
        feedback:
            'Doğru. Bu sorunun cevabı hiçbir kitapta yok; yalnızca '
            'gerçekten yaşayan anlatabilir. Üstelik anlatırken takım '
            'içindeki rolü de ortaya çıkıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Saga deseni nedir, anlatır mısın?',
        followUpId: 'review_mulakat_sonuc_yuzeysel',
        followUpDelayWeeks: 8,
        feedback:
            'Bu soruyu hiç Saga kurmamış biri de kusursuz cevaplar — '
            'tanım her yerde yazıyor. Ayırt etmeyen soru, mülakatı '
            'sohbete çevirir.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Saga mı iki aşamalı commit mi daha iyi?',
        feedback:
            'Cevabı "duruma göre" olan bir görüş sorusu. Aday hangi '
            'tarafı seçerse seçsin haklı çıkabilir, yani sen hiçbir şey '
            'öğrenmezsin.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_mulakat_junior',
    patternId: 'mulakat_potansiyel',
    patternName: 'Junior aday',
    kind: ReviewKind.interview,
    speakerId: 'elif',
    difficulty: ReviewDifficulty.easy,
    minWeek: 5,
    scenario:
        'Aday yeni mezun, deneyimi yok. Bizim aradığımız şey hazır bilgi '
        'değil, öğrenme hızı. Hangi soruyu soralım?',
    question: 'Adaya hangi soruyu sorarsın?',
    explanation:
        'Deneyimsiz adayda ölçülmesi gereken şey ne bildiği değil, '
        '**nasıl düşündüğü**. Desen listesi ezberle gelir ve altı ay '
        'sonra hiçbir şey ifade etmez.\n\n'
        'Takıldığı bir hatayı nasıl bulduğunu anlatması ise doğrudan '
        'işin kendisidir: nereye baktı, neyi denedi, ne zaman yardım '
        'istedi. Hiç deneyimi olmayan biri bile okul ödevinden bir '
        'hata anlatabilir — yani soru herkese açık ama ayırt edici.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Son takıldığın hatayı nasıl buldun, adım adım anlat',
        isCorrect: true,
        feedback:
            'Doğru. Düşünme biçimini, sabrını ve ne zaman yardım '
            'istediğini aynı anda gösteriyor. Deneyim gerektirmiyor '
            'ama ayırt ediyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Hangi tasarım desenlerini biliyorsun?',
        feedback:
            'Liste sayma sorusu. Ezberlenmiş on desen adı, bir tanesini '
            'bile yerinde kullanabileceğini göstermez — hele junior '
            'adayda hiç.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Tahtada bir ağaç dengeleme algoritması yazdır',
        feedback:
            'Bizim işimizde ağaç dengelemiyoruz. Bu soru hazırlık '
            'yapmış olmayı ölçer; hazırlık yapmamış ama iyi olacak '
            'adayı eler.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_mulakat_devops',
    patternId: 'mulakat_devops',
    patternName: 'DevOps adayı',
    kind: ReviewKind.interview,
    speakerId: 'elif',
    difficulty: ReviewDifficulty.medium,
    minWeek: 9,
    scenario:
        'Aday "büyük ölçekli Kubernetes kümeleri yönettim" diyor. Bizde '
        'gece üçte kim ayağa kalkacaksa o kişi olacak.',
    question: 'Adaya hangi soruyu sorarsın?',
    explanation:
        'İşin gerçeği gece üçte alarm çalmasıysa, mülakat da onu '
        'ölçmeli. Küme büyüklüğü bir sayıdır ve sayı dayanıklılık '
        'anlatmaz — küçük bir kümede üç kesinti yaşamış kişi, büyük ama '
        'sakin bir kümede duran kişiden daha hazırlıklıdır.\n\n'
        'Kesinti hikâyesi sorulduğunda üç şey birden görünür: teknik '
        'derinlik, baskı altındaki davranış ve **sonrasında ne '
        'değiştirdiği**. Üçüncüsü en önemlisi; suçlamadan ders çıkaran '
        'kişi aradığın kişidir.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Son üretim kesintisini anlat: ne oldu, sonra ne değişti?',
        isCorrect: true,
        feedback:
            'Doğru. Teknik derinliği, baskı altındaki davranışı ve ders '
            'çıkarma alışkanlığını aynı anda gösteriyor. Gece üçte '
            'yanında isteyeceğin kişiyi bu soru bulur.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Kaç node\'luk küme yönettin?',
        feedback:
            'Bir sayı duyarsın ve o sayı hiçbir şey anlatmaz. Üstelik '
            'doğrulaması da imkânsız. Ölçek deneyim demek değil.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Kubernetes YAML\'ı ezbere yazabilir misin?',
        feedback:
            'Kimse ezbere yazmıyor, herkes belgeye bakıyor — doğrusu da '
            'bu. Ezber ölçmek işi değil, hafızayı ölçer.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_mulakat_rakipten_aday',
    patternId: 'mulakat_etik',
    patternName: 'Scaleflow\'dan gelen aday',
    kind: ReviewKind.interview,
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 13,
    scenario:
        'Aday doğrudan Scaleflow\'dan geliyor — bizi geçmek üzere olan '
        'rakipten. Mert "onlar ne yapıyor öğren" dedi. Odadayız.',
    question: 'Adaya hangi soruyu sorarsın?',
    explanation:
        'Rakipten gelen adaydan onların iç bilgisini istemek iki kere '
        'yanlış: hukuken riskli (adayın gizlilik sözleşmesi var ve '
        'bilerek ihlale yönlendirmek sana da sorumluluk doğurur) ve '
        'pratikte ters — sana rahatça anlatan aday, yarın senin '
        'bilgini de anlatır. Odadaki herkes bunu görür.\n\n'
        'Doğru soru adayın **kendi yargısını** ölçer: bizim mimarimize '
        'bakıp ne değiştireceğini sormak hem derinliğini gösterir hem '
        'hiçbir sınırı zorlamaz. Mert\'in merakını da dolaylı olarak '
        'karşılar, çünkü iyi aday önceliklerini kendi deneyiminden '
        'kurar.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Bizim mimarimizde ilk neyi değiştirirdin, neden?',
        isCorrect: true,
        feedback:
            'Doğru. Derinliğini ve önceliklendirmesini gösteriyor, '
            'hiçbir gizlilik sınırını zorlamadan. Mert\'in sorusuna da '
            'dolaylı cevap veriyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Scaleflow\'un altyapısı nasıl kurulu, anlatır mısın?',
        followUpId: 'review_mulakat_sonuc_gizlilik',
        followUpDelayWeeks: 6,
        feedback:
            'Adayı gizlilik sözleşmesini ihlale davet ediyorsun. '
            'Hukuki risk bir yana: anlatıyorsa yarın seninkini de '
            'anlatır, anlatmıyorsa mülakatı kötü bir yerden başlattın.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Neden Scaleflow\'dan ayrılıyorsun?',
        feedback:
            'Standart ve zararsız ama sinyali düşük: cevabı herkes '
            'hazırlar. Yarım saatin varken ayırt etmeyen bir soruya '
            'harcamayın.',
      ),
    ],
  ),

  // --- Yanlış sorunun haftalar sonraki bedeli -------------------------
  CodeReviewCard(
    id: 'review_mulakat_sonuc_yuzeysel',
    patternId: 'mulakat_derinlik',
    patternName: 'Mülakat geri döndü',
    kind: ReviewKind.argument,
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    isFollowUp: true,
    scenario:
        'İşe aldığımız senior, Saga\'yı tanımıyla biliyormuş ama hiç '
        'kurmamış. Sipariş akışını iki aydır toparlayamıyor ve senior '
        'maaşı alıyor. Mülakatta ona desenin tanımını sormuştuk.',
    question: 'Şimdi ne yapıyoruz?',
    explanation:
        'Bu durumun sebebi adayın yalanı değil — tanımı gerçekten '
        'biliyordu ve sorduğumuz soru tam olarak onu ölçtü. Hata '
        'bizim: ayırt etmeyen bir soru sorduk ve cevabını deneyim '
        'sandık.\n\n'
        'Çıkarmak pahalı ve çoğu zaman haksız; asıl mesele kişinin '
        'kötü olması değil, **yanlış role** alınmış olması. Beklentiyi '
        'gerçeğe çekip ona zemin vermek hem dürüst hem ucuz. Ve bir '
        'daha aynı hataya düşmemek için mülakat sorularını '
        'değiştirmek, bu olayın asıl kazancı.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Rolü gerçeğe çek, eşleştir ve mülakat sorularını değiştir',
        isCorrect: true,
        feedback:
            'Doğru. Kişiyi suçlamak yerine yanlış yerleştirmeyi '
            'düzeltiyorsun ve asıl sorunu — kendi mülakat sorularını — '
            'tamir ediyorsun. Bu olayın tek gerçek kazancı o.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Deneme süresi dolmadan çıkaralım',
        feedback:
            'Hızlı ama pahalı: işe alım maliyetini yeniden ödüyorsun, '
            'ekip moralini düşürüyorsun ve asıl hatayı — mülakat '
            'sorunu — hiç düzeltmiyorsun. Sonraki işe alımda aynı yere '
            'düşersin.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Zaman tanıyalım, kendi kendine öğrenir',
        feedback:
            'İki ay zaten tanındı. Beklentiyi açıkça konuşmadan '
            'beklemek hem ona haksızlık — kendisinden ne beklendiğini '
            'bilmiyor — hem de sipariş akışı duruyor.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_mulakat_sonuc_gizlilik',
    patternId: 'mulakat_etik',
    patternName: 'Mülakattaki soru geri döndü',
    kind: ReviewKind.argument,
    speakerId: 'elif',
    difficulty: ReviewDifficulty.hard,
    isFollowUp: true,
    scenario:
        'Scaleflow\'dan gelen adaya altyapılarını sormuştuk. Aday işe '
        'girmedi ama mülakatı sektör sohbetlerinde anlatıyor: '
        '"rakibin iç bilgisini soruyorlar" diye. İki aday görüşmeyi '
        'reddetti.',
    question: 'Şimdi ne yapıyoruz?',
    explanation:
        'İşe alım tek yönlü bir değerlendirme değil: aday da seni '
        'değerlendiriyor ve anlattıkları senden önce odaya giriyor. '
        'Küçük sektörlerde itibar, maaştan daha belirleyici bir işe '
        'alım aracıdır.\n\n'
        'Doğrusu olanı kabul edip süreci yazılı hâle getirmek: hangi '
        'soruların sorulmayacağı dahil. Savunmaya geçmek ya da '
        'görmezden gelmek hikâyeyi büyütür; düzeltildiğini duyurmak '
        'ise kapatır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Hatayı kabul et, mülakat kurallarını yazılı hâle getir',
        isCorrect: true,
        feedback:
            'Doğru. Sorulmayacak soruları yazıya dökmek hem tekrarı '
            'önler hem anlatılacak yeni bir hikâye verir: '
            '"düzelttiler".',
      ),
      CodeOption(
        id: 'b',
        summary: 'Önemsiz, zamanla unutulur',
        feedback:
            'Küçük bir sektörde unutulmaz. Üstelik iki aday şimdiden '
            'reddetti; bu, maaş bütçenden çok daha pahalı bir kayıp.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Adayı arayıp anlatmamasını rica et',
        feedback:
            'Birinci hatanın üstüne ikincisini koyuyorsun: aday bunu da '
            'anlatır ve bu kez hikâye çok daha kötü olur.',
      ),
    ],
  ),
];
