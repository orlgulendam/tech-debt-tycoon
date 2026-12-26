import '../models/code_review_card.dart';

/// Tartışma kartları: iki kişi haklı, hakem sensin.
///
/// Diğer türlerde doğru cevap mutlaktır — Saga ya Saga'dır ya değildir.
/// Burada doğru cevap **bağlamsaldır**: aynı öneri dört kişilik bir
/// ekipte yanlış, kırk kişilik ekipte doğru olabilir. Oyuncunun
/// öğrenmesi gereken şey desenin kendisi değil, deseni ne zaman
/// kullanacağı.
///
/// Çoğu kartta doğru cevap taraflardan birinin söylediği değil, ikisinin
/// de görmediği üçüncü yol. Çünkü kıdemli olmak taraf tutmak değil,
/// tartışmayı doğru soruya çevirmektir.
const List<CodeReviewCard> kCodeReviewsArgument = [
  CodeReviewCard(
    id: 'review_tartisma_mikroservis',
    patternId: 'tartisma_mikroservis',
    patternName: 'Mikroservise geçelim mi?',
    kind: ReviewKind.argument,
    speakerId: 'mert',
    difficulty: ReviewDifficulty.medium,
    minWeek: 6,
    scenario:
        'Can mikroservise geçmek istiyor: "Monolit ölçeklenmez, herkes '
        'mikroservis kullanıyor." Zeynep karşı çıkıyor: "Dört kişiyiz, '
        'sekiz servisi kim ayakta tutacak?" İkisi de bana bakıyor.',
    question: 'Kararı sen ver.',
    explanation:
        'Mikroservis bir ölçeklenme çözümü değil, bir **ekip '
        'organizasyonu** çözümüdür. Asıl kazancı, ayrı takımların '
        'birbirini beklemeden dağıtım yapabilmesidir. Dört kişilik tek '
        'bir takımda bekleyecek kimse yok — yani kazanç sıfır, bedel '
        'tam: sekiz dağıtım hattı, ağ üzerinden hata ayıklama, dağıtık '
        'işlem derdi.\n\n'
        'Doğru hamle sınırları şimdiden çizmek ama onları süreç içinde '
        'tutmak: modüler monolit. Ekip büyüyünce modül çizgisinden '
        'ayırmak kolay olur; hiç çizgi çizilmemişse hiçbir zaman '
        'ayrılamaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Modüler monolit: sınırları çiz, ayırmayı sonraya bırak',
        isCorrect: true,
        feedback:
            'Doğru. Can\'ın korktuğu şeyi (ileride ayıramamak) sınırları '
            'şimdiden çizerek çözüyorsun, Zeynep\'in korktuğu bedeli '
            '(işletme yükü) ödemeden. Ekip büyüyünce ayırmak bir yeniden '
            'yazma değil, bir taşıma işi olur.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Can haklı: şimdi geçmezsek sonra hiç geçemeyiz',
        feedback:
            '"Sonra zor olur" doğru bir sezgi ama yanlış ilaç. Dört '
            'kişiyle sekiz servisi işletmek özellik hızını düşürür; '
            'ölçeklenecek bir ürün bulamadan ölçeklenme altyapısı '
            'kurmuş olursun.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Zeynep haklı: monolit kalsın, konuyu kapat',
        feedback:
            'Bugün için doğru ama Can\'ın endişesini havada bırakıyor. '
            'Sınır çizilmemiş bir monolit iki yıl sonra gerçekten '
            'ayrılamaz hâle gelir — o zaman Can haklı çıkar.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_tartisma_sigorta_zamani',
    patternId: 'tartisma_sigorta',
    patternName: 'Sigorta şimdi mi?',
    kind: ReviewKind.argument,
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 8,
    scenario:
        'Ödeme sağlayıcısı geçen ay iki kez çöktü, ikisinde de bütün site '
        'kilitlendi. Ben Circuit Breaker istiyorum. Can "iki yüz '
        'kullanıcımız var, erken optimizasyon" diyor.',
    question: 'Kararı sen ver.',
    explanation:
        'Erken optimizasyon **hız** için yapılan tahminlere denir. '
        'Burada tahmin yok: kesinti geçen ay iki kez yaşandı ve her '
        'seferinde bütün site durdu. Bu optimizasyon değil, yaşanmış bir '
        'arızaya karşı önlem.\n\n'
        'Ayrım şu: kullanıcı sayısı az olduğunda **başarım** işleri '
        'bekleyebilir, ama **hata yalıtımı** bekleyemez — iki yüz '
        'kullanıcının hepsini aynı anda kaybetmek iki yüz bin '
        'kullanıcıyı kaybetmekle aynı oranda kötüdür.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Zeynep haklı: yaşanmış arıza tahmin değildir',
        isCorrect: true,
        feedback:
            'Doğru. İki kez gerçekleşmiş bir kesinti için önlem almak '
            'erken optimizasyon değil. Can\'ın kuralı doğru ama bu '
            'duruma uymuyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Can haklı: önce büyüyelim, sonra sağlamlaştıralım',
        feedback:
            'Bu kural başarım için geçerli, dayanıklılık için değil. '
            'Üstelik "sonra" dediğin an, kesinti üçüncü kez olduğunda '
            've müşteri kaybederken gelir.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Sağlayıcıyı değiştirelim, sigorta gereksiz kalsın',
        feedback:
            'Yeni sağlayıcı da çöker — sigortanın varlık sebebi belirli '
            'bir sağlayıcının kötülüğü değil, ağın doğası. Üstelik '
            'sağlayıcı değiştirmek haftalar sürer, sigorta bir gün.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_tartisma_yeniden_yazma',
    patternId: 'tartisma_yeniden_yazma',
    patternName: 'Baştan mı yazalım?',
    kind: ReviewKind.argument,
    speakerId: 'can',
    difficulty: ReviewDifficulty.hard,
    minWeek: 11,
    scenario:
        'Devraldığımız sipariş modülü berbat. Ben sıfırdan yazmak '
        'istiyorum, üç haftada biter. Zeynep "o modül beş yıllık iş '
        'kuralı taşıyor, üç haftada yazamazsın" diyor.',
    question: 'Kararı sen ver.',
    explanation:
        'Çirkin kodun içinde genellikle **yazılı olmayan bilgi** vardır: '
        'her tuhaf `if`, bir zamanlar gerçekten yaşanmış bir uç durumdur. '
        'Sıfırdan yazarken o `if`\'leri bilmediğin için koymazsın ve o uç '
        'durumlar tek tek geri gelir — ama bu kez üretimde.\n\n'
        'Strangler Fig bu riski ortadan kaldırır: yeni kod eskisinin '
        'önüne geçer, trafik parça parça aktarılır, her parça kendi '
        'başına geri alınabilir. Üç hafta yerine altı hafta sürebilir ama '
        'hiçbir gün sistem tamamen yeni koda bağlı olmaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Parça parça kuşat: Strangler Fig ile taşı',
        isCorrect: true,
        feedback:
            'Doğru. Her parça taşındıkça eski koddan bir dilim ölüyor ve '
            'yanlış giderse yalnızca o dilim geri alınıyor. Can yeni kod '
            'yazıyor, Zeynep\'in korktuğu "kayıp iş kuralı" riski de '
            'ortadan kalkıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Can haklı: üç hafta göze alınır, temiz başlangıç değerli',
        feedback:
            'Yeniden yazma tahminleri neredeyse her zaman ikiye katlanır, '
            'çünkü bilmediğin iş kurallarını tahmine katamazsın. Üstelik '
            'geçiş günü tek seferlik ve geri dönüşsüzdür.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Zeynep haklı: dokunmayalım, çalışıyor',
        feedback:
            'Dokunmamak da bir karar ve bedeli var: her yeni özellik o '
            'modülde biraz daha pahalıya mal oluyor. Can\'ın şikâyeti '
            'gerçek, yalnızca ilacı yanlış.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_tartisma_test_kapsami',
    patternId: 'tartisma_test',
    patternName: 'Nereyi test edelim?',
    kind: ReviewKind.argument,
    speakerId: 'elif',
    difficulty: ReviewDifficulty.medium,
    minWeek: 7,
    scenario:
        'Hiç testimiz yok. Ben "%80 kapsam hedefleyelim" diyorum, Mert '
        '"iki hafta test yazacağımıza özellik çıkaralım" diyor. İkimiz de '
        'ikna olmadık.',
    question: 'Kararı sen ver.',
    explanation:
        'Kapsam yüzdesi yanlış bir hedef: %80 kapsam, kodun %80\'inin '
        '**çalıştırıldığı** anlamına gelir, doğru olduğu anlamına değil. '
        'Üstelik en kolay test edilen yerler (getter\'lar, basit '
        'dönüşümler) yüzdeyi hızlı yükselttiği için ekip oraya kayar.\n\n'
        'Doğru hedef yüzde değil **risk**: paranın aktığı yolu ve geri '
        'alınamayan işlemleri test et. Beş iyi test, dağınık iki yüz '
        'testten fazla koruma sağlar ve Mert\'in itirazını da '
        'karşılar — iki hafta değil iki gün sürer.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Yüzdeyi bırak, paranın aktığı yolu test et',
        isCorrect: true,
        feedback:
            'Doğru. Ödeme, iade ve stok düşümü — geri alınamayan ne varsa '
            'önce o. Elif korumayı alıyor, Mert iki haftasını geri '
            'alıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Elif haklı: %80 kapsam hedefini koyalım',
        feedback:
            'Yüzde hedefi ekibi kolay test yazmaya iter ve yanlış '
            'güven verir: yüksek kapsamlı projelerde de üretim hatası '
            'olur, çünkü ölçülen şey doğruluk değil çalıştırılma.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Mert haklı: önce ürün, test sonra',
        feedback:
            'Testsiz hız geçicidir: her yeni özellik elle denemeyi '
            'uzatır, bir noktada özellik çıkarmak testsizlik yüzünden '
            'yavaşlar. Ama Mert\'in asıl itirazı "iki hafta" — ona hak '
            'vermek gerek.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_tartisma_inceleme_zorunlu',
    patternId: 'tartisma_inceleme',
    patternName: 'Kod incelemesi zorunlu mu?',
    kind: ReviewKind.argument,
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 5,
    scenario:
        'Her değişiklik için onay beklemek beni yavaşlatıyor; bazen iki '
        'satırlık düzeltme için yarım gün bekliyorum. Zeynep "istisna '
        'olmaz, hepsi incelenecek" diyor.',
    question: 'Kararı sen ver.',
    explanation:
        'Can\'ın şikâyeti gerçek ama sebebi incelemenin kendisi değil, '
        '**bekleme süresi**. Zeynep\'in kuralı da gerçek bir ihtiyaç: '
        'incelemesiz giden tek satır, en pahalı hataların çıktığı yerdir '
        '(çünkü "bu kadar küçük" diye kimse bakmaz).\n\n'
        'Çözüm kuralı gevşetmek değil, döngüyü kısaltmak: küçük PR, '
        'günde iki kez sabit inceleme saati, net bir süre sözü. '
        'İncelemenin asıl değeri hata bulmak bile değil — bilginin '
        'ekipte yayılması. Tek kişinin bildiği kod, o kişi ayrılınca '
        'teknik borç olur.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Kural kalsın, bekleme süresine söz verelim',
        isCorrect: true,
        feedback:
            'Doğru. "Her PR dört saat içinde incelenir" sözü Can\'ın '
            'sorununu çözer, Zeynep\'in kuralını bozmadan. Asıl sorun '
            'inceleme değildi, belirsiz bekleyişti.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Küçük değişiklikleri incelemeden geçirelim',
        feedback:
            '"Küçük" tanımı hızla genişler ve en pahalı hatalar tam da '
            'kimsenin bakmadığı iki satırdan çıkar. Ayrıca bilgi '
            'paylaşımı da duruyor.',
      ),
      CodeOption(
        id: 'c',
        summary: 'İncelemeyi kaldırıp testlere güvenelim',
        feedback:
            'Test ile inceleme farklı şeyler yakalar: test davranışı, '
            'inceleme niyeti ve tasarımı. Üstelik testi de yazan kişi '
            'kendisi — yanlış anladığı kuralı yanlış test eder.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_tartisma_log_seviyesi',
    patternId: 'tartisma_log',
    patternName: 'Üretimde ayrıntılı kayıt',
    kind: ReviewKind.argument,
    speakerId: 'elif',
    difficulty: ReviewDifficulty.hard,
    minWeek: 12,
    scenario:
        'Can üretimde ayrıntılı kaydı açık bıraktı, hata ayıklaması '
        'kolaylaştı. Ama kayıt faturası üç katına çıktı ve kayıtlarda '
        'müşteri e-postaları görünüyor. Can "görünürlüğü kaybetmeyelim" '
        'diyor.',
    question: 'Kararı sen ver.',
    explanation:
        'Burada iki ayrı mesele var ve karıştırılmamalı. **Maliyet** bir '
        'ayar meselesi: örnekleme ile çözülür, ayrıntılı kaydın yüzde '
        'biri bile hata ayıklamaya yeter. **Kişisel veri** ise ayar '
        'meselesi değil, hukuki bir mesele — e-posta kayda hiç '
        'girmemeli, örneklense bile girmemeli.\n\n'
        'Can\'ın görünürlük ihtiyacı meşru; cevap kaydı kısmak değil, '
        'doğru kaydı tutmak: kimlikle izleme (correlation id), '
        'maskelenmiş alanlar ve hata anında artan ayrıntı.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Örnekleme + maskeleme: görünürlük kalsın, veri çıksın',
        isCorrect: true,
        feedback:
            'Doğru. İki sorunu ayrı ayrı çözüyorsun: örnekleme faturayı '
            'düşürüyor, maskeleme kişisel veriyi kayıttan çıkarıyor. '
            'Can\'ın görünürlüğü duruyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Ayrıntılı kaydı tamamen kapatalım',
        feedback:
            'Maliyeti ve veri sorununu çözer ama Can\'ın haklı '
            'endişesini doğrular: bir sonraki üretim hatasında elinde '
            'hiçbir şey olmaz. Kişisel veri sorunu ayrıntı seviyesinden '
            'değil, ne yazdığından kaynaklanıyor.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Kayıtları daha kısa süre saklayalım',
        feedback:
            'Faturayı bir miktar düşürür ama e-posta yine kayda giriyor — '
            'yalnızca daha kısa süre duruyor. Kişisel veri açısından '
            '"az süre sızdırmak" diye bir şey yok.',
      ),
    ],
  ),
];
