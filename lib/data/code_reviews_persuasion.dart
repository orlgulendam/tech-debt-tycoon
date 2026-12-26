import '../models/code_review_card.dart';

/// İkna kartları: teknik kararı karşıdakinin diline çevir.
///
/// Bu kartlarda seçeneklerin **hepsi teknik olarak doğrudur**. Fark,
/// yalnızca birinin karşıdakine geçmesidir. Doğru olmakla anlatabilmek
/// farklı beceriler ve ikincisi öğretilmez — oysa CTO'nun günlerinin
/// çoğu bununla geçer.
///
/// Ortak kural şu: karşındakinin para birimiyle konuş. Mert'in para
/// birimi zaman, gelir ve risk; teknik borç yüzdesi değil.
const List<CodeReviewCard> kCodeReviewsPersuasion = [
  CodeReviewCard(
    id: 'review_ikna_refactor_butcesi',
    patternId: 'ikna_refactor',
    patternName: 'İki haftalık refactor',
    kind: ReviewKind.persuasion,
    speakerId: 'mert',
    difficulty: ReviewDifficulty.medium,
    minWeek: 6,
    scenario:
        'İki hafta refactor istiyorsun. Müşteri yeni özellik bekliyor, '
        'yatırımcı sunum istiyor. Bana bu iki haftayı anlat — ama '
        '"kod kalitesi" deme, onu anlamıyorum.',
    question: 'Mert\'e ne dersin?',
    explanation:
        'Mert kötü bir dinleyici değil; yalnızca senin para biriminle '
        'düşünmüyor. "Kod kalitesi" onun için ölçülemez bir iyi niyet '
        'beyanı. Aynı gerçeği onun ölçebildiği birimde söylersen itiraz '
        'da kalmıyor: **özellik başına gün**.\n\n'
        'Geri ödeme süresi vererek konuşmak kararı duygudan çıkarıp '
        'hesaba taşıyor. Mert artık "refactor mı özellik mi" diye '
        'değil, "iki hafta yatırıp sonrasında iki kat hız mı" diye '
        'düşünüyor — ve o soruya kendisi evet diyor.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Geri ödeme süresiyle anlat: iki haftada kendini amorti eder',
        isCorrect: true,
        feedback:
            'Doğru. "Şu an her özellik üç gün sürüyor, refactor sonrası '
            'bir gün sürecek. Üç özellik sonra iki haftayı geri almış '
            'oluyoruz." Mert bunu takvime koyabiliyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Sayıyla anlat: teknik borç %70\'e çıktı',
        feedback:
            'Teknik olarak doğru ama Mert için anlamsız bir sayı: '
            '%70 iyi mi kötü mü, %50 olsa ne değişirdi? Ölçemediği bir '
            'sayı onu ikna etmez, yalnızca suçlu hissettirir.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Risk diliyle anlat: böyle devam edersek sistem çöker',
        feedback:
            'Korku kısa vadede işe yarar ama bir kez çökme olmayınca '
            'güvenilirliğini kaybedersin. Üstelik Mert haklı olarak '
            '"ne zaman çöker" diye sorar ve cevabın yok.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_ikna_kesinti_sonrasi',
    patternId: 'ikna_kesinti',
    patternName: 'Kesintiden sonra',
    kind: ReviewKind.persuasion,
    speakerId: 'mert',
    difficulty: ReviewDifficulty.hard,
    minWeek: 10,
    scenario:
        'Dün altı saat kapalı kaldık, üç büyük müşteri aradı. Yatırımcıyla '
        'yarın toplantım var. Bana "bir daha olmayacak" de, ben de ona '
        'öyle diyeyim.',
    question: 'Mert\'e ne dersin?',
    explanation:
        'Veremeyeceğin sözü vermek kısa vadede rahatlatır, ikinci '
        'kesintide ise hem sistemin hem senin güvenilirliğin gider. Ama '
        '"söz veremem" demek de yetmez — Mert\'in yarın söyleyecek bir '
        'şeye ihtiyacı var.\n\n'
        'Doğru cevap sözü **değiştirmek**: olmayacağına değil, olduğunda '
        'ne olacağına söz ver. Ciddi şirketler de böyle konuşur; '
        'yatırımcı sıfır kesinti duymayı değil, ölçülen bir hedef ve '
        'somut bir plan duymayı bekler.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Olmayacağına değil, kurtarma süresine söz ver',
        isCorrect: true,
        feedback:
            'Doğru. "Kesinti olmayacak diyemem ama altı saat yerine '
            'yirmi dakikada toparlanacağız — şu üç adımla." Mert '
            'yatırımcıya bunu anlatabilir, sen de tutabilirsin.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Söz ver, sonra önlemleri sessizce al',
        feedback:
            'İlk kesintide söz bozulur ve bu kez sorun teknik değil '
            'güven sorunu olur. Mert bir daha sana soru sormaz, doğrudan '
            'tarih verir.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Teknik nedeni ayrıntısıyla anlat',
        feedback:
            'Bağlantı havuzunun tükenmesini anlatmak dürüst ama Mert\'in '
            'sorusuna cevap değil: yarın yatırımcıya ne söyleyeceğini '
            'sordu. Doğru bilgi, yanlış soruya.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_ikna_teknik_borc_nedir',
    patternId: 'ikna_borc',
    patternName: 'Teknik borç ne demek?',
    kind: ReviewKind.persuasion,
    speakerId: 'mert',
    difficulty: ReviewDifficulty.easy,
    minWeek: 4,
    scenario:
        'Sürekli "teknik borç" diyorsun. Dürüst olayım: ne demek '
        'olduğunu tam anlamıyorum ve yatırımcıya açıklayamıyorum.',
    question: 'Mert\'e ne dersin?',
    explanation:
        'Teknik borç terimi zaten bir benzetme — ve iyi bir benzetme, '
        'çünkü gerçek borç gibi davranır: bilinçli alınır, faiz öder, '
        'ödenmezse büyür. Mert finans dilini biliyor, o yüzden '
        'benzetmeyi sulandırmadan kullanmak en kısa yol.\n\n'
        'Önemli olan ikinci yarısı: borç **kötü değildir**. Hızlı '
        'gitmek için bilinçli borç almak doğru bir karardır; yanlış '
        'olan borcu hiç ödememek ve ne kadar olduğunu bilmemektir. Bunu '
        'söylemek Mert\'i savunmaya geçmekten çıkarır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Borç benzetmesini sonuna kadar kullan: faizi de anlat',
        isCorrect: true,
        feedback:
            'Doğru. "Hızlı gitmek için borç aldık, bu normal. Faizi şu: '
            'her yeni özellik artık bir gün yerine üç gün sürüyor. '
            'Anaparayı ödemezsek faiz artmaya devam eder." Mert bunu '
            'yatırımcıya aynen aktarabilir.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Teknik örnekle anlat: aynı kod beş yerde kopyalanmış',
        feedback:
            'Somut ama Mert için anlamı yok — beş kopya neden pahalı, '
            'nasıl ölçülür bilmiyor. Örnek, benzetmeden sonra gelirse '
            'işe yarar; onun yerine geçerse değil.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Basitleştir: kötü yazılmış kod demek',
        feedback:
            'Hem yanlış hem zararlı: borcun çoğu kötü yazımdan değil '
            'bilinçli hızdan doğar. Üstelik ekibi suçlu gösteriyor ve '
            'Mert bir sonraki konuşmada "kim yazdı bunu" diye sorar.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_ikna_cuma_ozelligi',
    patternId: 'ikna_erteleme',
    patternName: 'Cuma yetişmiyor',
    kind: ReviewKind.persuasion,
    speakerId: 'mert',
    difficulty: ReviewDifficulty.medium,
    minWeek: 9,
    scenario:
        'Özelliği cumaya söz verdim, müşteri bekliyor. Ekip "test '
        'edilmedi, ödeme akışına dokunuyor" diyor. Cuma çıkabilir '
        'değil mi?',
    question: 'Mert\'e ne dersin?',
    explanation:
        '"Hayır" demek bir cevap ama Mert\'in sorununu çözmüyor; onun '
        'sorunu kod değil, verdiği söz. Düz ret seni engel gibi '
        'gösterir ve bir sonraki sefer sana sormadan söz verir.\n\n'
        'İşe yarayan yol kapsamı bölmek: özelliğin test edilmiş, parasal '
        'riski olmayan kısmı cuma çıkar, ödemeye dokunan kısmı bir hafta '
        'sonra. Müşteri bir şey görür, risk alınmaz, söz de tam olarak '
        'bozulmaz. Seçenek sunmak, ret ile evetin arasındaki üçüncü '
        'yoldur.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Kapsamı böl: risksiz kısmı cuma, ödeme kısmı sonra',
        isCorrect: true,
        feedback:
            'Doğru. Mert müşteriye bir şey gösterebiliyor, sen ödeme '
            'akışını test edilmemiş hâlde göndermiyorsun. İkiniz de '
            'kazanıyorsunuz.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Net ol: test edilmeden çıkmaz',
        feedback:
            'Doğru bir sınır ama tek başına bırakılırsa Mert seni '
            'çözümün değil engelin parçası sayar. Sınır koyarken yanına '
            'bir yol da koy.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Çıkaralım, sorun olursa hafta sonu düzeltiriz',
        feedback:
            'Ödeme akışında "sorun olursa" demek müşterinin parası '
            'demek. Üstelik hafta sonu düzeltme sözü, ekibin moralinden '
            'ödediğin bir borç.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_ikna_senior_maliyeti',
    patternId: 'ikna_ise_alim',
    patternName: 'Bir senior mı iki junior mı?',
    kind: ReviewKind.persuasion,
    speakerId: 'mert',
    difficulty: ReviewDifficulty.medium,
    minWeek: 8,
    scenario:
        'Senior istiyorsun ama bütçesiyle iki junior alırım. İki kişi '
        'bir kişiden çok iş çıkarır, değil mi?',
    question: 'Mert\'e ne dersin?',
    explanation:
        'Mert\'in mantığı kendi içinde tutarlı — yanlış olan varsayımı: '
        'yazılımda üretkenliğin kişi sayısıyla doğru orantılı olduğu. '
        'Juniorlar yalnızca iş üretmez, aynı zamanda **inceleme ve '
        'yönlendirme tüketir**; o yükü taşıyacak kişi de sensin.\n\n'
        'Doğru cevap seniorun daha hızlı kod yazdığını iddia etmek değil '
        '(şart değil). Seniorun farkı, iki junioru da çalıştırabilir '
        'hâle getirmesi. Yani soru "kim çok iş çıkarır" değil, '
        '"ekibin toplam hızı ne olur".',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Toplam hızı konuş: juniorlar inceleme süresi tüketir',
        isCorrect: true,
        feedback:
            'Doğru. "İki junior alırsak günümün yarısı incelemeye gider '
            've benim çıkardığım iş düşer. Senior alırsak o yükü o '
            'taşır, sonraki iki juniora da zemin hazır olur." Mert '
            'toplamı görüyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Senior daha hızlı kod yazar diye anlat',
        feedback:
            'Tartışmalı ve ölçülemez bir iddia; Mert "nereden '
            'biliyorsun" derse cevabın yok. Üstelik asıl fark hızda '
            'değil, başkalarını hızlandırmakta.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Kalite argümanı: junior daha çok hata yapar',
        feedback:
            'Hem ölçülemez hem haksız — juniorlar iyi zeminde çok iyi iş '
            'çıkarır. Ayrıca bu cümle ekibe sızarsa Can\'ın moralini '
            'bozar; o da bir junior.',
      ),
    ],
  ),
];
