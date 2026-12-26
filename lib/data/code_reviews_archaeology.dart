import '../models/code_review_card.dart';

/// Kod arkeolojisi: tuhaf görünen eski kod neden böyle yazılmış?
///
/// Bu kartların ortak dersi tek bir cümle: **çitin neden orada olduğunu
/// bilmeden çiti kaldırma.** Devralınan kodda saçma görünen her satırın
/// arkasında, o satırı yazanın o gün altında çalıştığı bir kısıt vardır.
/// Kısıt hâlâ geçerliyse silmek üretimi bozar.
///
/// Oyun açısından değerli olan yanı şu: burada doğru cevap "bu kötü kod"
/// demek değil. Kıdemsiz geliştiricinin ilk refleksi silmektir; kıdemli
/// olmak önce sormaktır.
const List<CodeReviewCard> kCodeReviewsArchaeology = [
  CodeReviewCard(
    id: 'review_arkeoloji_odeme_bekleme',
    patternId: 'arkeoloji_bekleme',
    patternName: 'İki saniyelik bekleme',
    kind: ReviewKind.archaeology,
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 4,
    scenario:
        'Ödeme döngüsünde her çağrıdan önce iki saniye bekleyen bir satır '
        'buldum. Toplu tahsilatı resmen sürüncemede bırakıyor. Silelim mi?',
    question: 'Bu beklemeyi yazan ne düşünmüş olabilir?',
    code: r'''
for (final siparis in bekleyenler) {
  await Future<void>.delayed(const Duration(seconds: 2));
  await odemeSaglayici.cek(siparis.tutar);
}
''',
    explanation:
        'Ödeme sağlayıcılarının neredeyse hepsinde istek limiti vardır ve '
        'limiti aşan istemci genelde hata değil **geçici blok** yer. '
        'Beklemeyi silersen ilk toplu tahsilatta sağlayıcı kapıyı kapatır '
        've bunu ancak müşteri şikâyetinden öğrenirsin.\n\n'
        'Doğru hamle silmek değil, kısıtı koda yazmak: sabit bekleme '
        'yerine gerçek bir hız sınırlayıcı koy, sağlayıcının limitini de '
        'yorumda belirt. Böylece bir sonraki kişi aynı soruyu sormaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Sağlayıcının istek limitine takılmamak için konmuş',
        isCorrect: true,
        feedback:
            'Doğru. Saniyede bir istek sınırı olan bir sağlayıcıyla '
            'çalışıldığında en kaba çözüm budur. Silmek yerine düzgün bir '
            'hız sınırlayıcıya çevir ve limiti yorumda yaz.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Hata ayıklarken konup unutulmuş',
        feedback:
            'Mümkün ama ihtimal düşük: hata ayıklama beklemesi genelde '
            'tek bir yere konur, döngünün tam ödeme çağrısının önüne '
            'değil. Buradaki yer seçimi bilinçli duruyor.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Veritabanının yetişmesi için konmuş',
        feedback:
            'Bekleme ödeme çağrısının önünde, veritabanı yazmasının '
            'değil. Üstelik "biraz bekleyelim de yetişsin" bir çözüm '
            'değil; o tür sorunlar işlem sınırıyla çözülür.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_arkeoloji_fatura_isim',
    patternId: 'arkeoloji_kopya_alan',
    patternName: 'Faturadaki kopya isim',
    kind: ReviewKind.archaeology,
    speakerId: 'can',
    difficulty: ReviewDifficulty.medium,
    minWeek: 6,
    scenario:
        'Fatura tablosunda `musteri_adi` diye bir sütun var. Müşteri '
        'tablosunda zaten var! Veri tekrarı bu, normalleştirip birleştirme '
        'ile çekeyim mi?',
    question: 'Bu kopya sütun neden duruyor olabilir?',
    code: r'''
create table fatura (
  id            uuid primary key,
  musteri_id    uuid references musteri(id),
  musteri_adi   text not null,   -- kopya gibi duruyor
  tutar_kurus   bigint not null,
  kesim_tarihi  timestamptz not null
);
''',
    explanation:
        'Bu veri tekrarı değil, **zaman içinde donmuş gerçek**. Fatura '
        'kesildiği andaki unvanı taşımak zorundadır: müşteri şirket adını '
        'değiştirse bile üç yıl önceki fatura eski adla kalmalı. '
        'Birleştirme ile çekersen bütün geçmiş faturalar bugünkü adı '
        'göstermeye başlar — yasal olarak da yanlış olur.\n\n'
        'Genel kural: parasal ve yasal kayıtlar **o anki** değeri '
        'kopyalar. Canlı veriye bağlamak geçmişi değiştirmek demektir.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Fatura kesildiği andaki unvanı dondurmak için',
        isCorrect: true,
        feedback:
            'Doğru. Müşteri adını değiştirse bile eski faturalar eski '
            'adla kalmalı. Bu sütun tekrar değil, tarihsel kayıt.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Birleştirme sorgusundan kaçınmak için (başarım)',
        feedback:
            'Bu da bir sebep olabilirdi ama birincil sebep değil — hem '
            'birleştirme indeksle zaten ucuz. Başarım için kopyalamakla '
            'yasal doğruluk için kopyalamak farklı şeyler; buradaki '
            'ikincisi.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Normalleştirme bilinmediği için yazılmış',
        feedback:
            'Acemilik olsaydı `musteri_id` zaten olmazdı. İkisinin birden '
            'olması bilinçli bir karar: biri bağlantı, diğeri dondurulmuş '
            'değer.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_arkeoloji_yutulan_hata',
    patternId: 'arkeoloji_yutulan_hata',
    patternName: 'Yutulan tek bir hata',
    kind: ReviewKind.archaeology,
    speakerId: 'elif',
    difficulty: ReviewDifficulty.medium,
    minWeek: 7,
    scenario:
        'Kargo entegrasyonunda yalnızca tek bir hata türünü yakalayıp '
        'sessizce geçen bir blok var. Hata yutmak kötü diye biliyorum ama '
        'bu çok hedefli yazılmış.',
    question: 'Bu blok neden böyle yazılmış olabilir?',
    code: r'''
try {
  await kargo.etiketOlustur(siparis);
} on EtiketZatenVar catch (_) {
  // bilerek sessiz
}
''',
    explanation:
        'Genel `catch` yutmak kötüdür; **tek bir beklenen durumu** '
        'yakalamak ise tasarımdır. Kargo servisi aynı sipariş için ikinci '
        'kez etiket istendiğinde hata dönüyorsa, ama bizim açımızdan '
        '"etiket zaten var" başarıyla aynı anlama geliyorsa, bu blok '
        'çağrıyı idempotent hâle getiriyor demektir.\n\n'
        'Fark şurada: `catch (_)` her şeyi yutar ve hatayı gizler. '
        '`on EtiketZatenVar` yalnızca bir durumu yutar, geri kalan bütün '
        'hatalar yukarı çıkmaya devam eder. Eksik olan tek şey yorumun '
        '"neden" demiyor olması.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Yeniden denemelerde aynı etiketi hata saymamak için',
        isCorrect: true,
        feedback:
            'Doğru. Çağrı yeniden denenince ikinci istek "zaten var" '
            'diyor ve bu bizim için başarı. Blok çağrıyı idempotent '
            'yapıyor. Yorumu "neden" diyecek şekilde düzelt, yeter.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Kargo servisi güvenilmez olduğu için hatalar bastırılmış',
        feedback:
            'Öyle olsaydı `catch (_)` yazılır, bütün hatalar yutulurdu. '
            'Burada yalnızca tek bir tür yakalanıyor — bu bastırma değil, '
            'seçici bir karar.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Testler kırmızı yanmasın diye konmuş',
        feedback:
            'Mümkün olsa da bu açıklama bloğun neden **bu kadar dar** '
            'olduğunu açıklamıyor. Testi susturmak isteyen kişi genelde '
            'en geniş yakalamayı yazar.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_arkeoloji_cift_yazma',
    patternId: 'arkeoloji_cift_yazma',
    patternName: 'İki tabloya birden yazma',
    kind: ReviewKind.archaeology,
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 10,
    scenario:
        'Sipariş kaydı hem `siparis` hem `siparis_v2` tablosuna yazılıyor. '
        'İki yere aynı veriyi yazmak hata gibi duruyor.',
    question: 'Bu çift yazma neden var olabilir?',
    code: r'''
Future<void> kaydet(Siparis siparis) async {
  await db.ekle('siparis', siparis.eskiSema());
  await db.ekle('siparis_v2', siparis.yeniSema());
}
''',
    explanation:
        'Bu, yaşayan bir sisteme şema değiştirmenin standart yolu: '
        '**çift yazma geçişi** (Strangler Fig\'in veri tarafı). Sıra şu: '
        'önce iki yere de yaz, sonra eski veriyi yeni tabloya taşı, sonra '
        'okumaları yeniye çevir, en son eski yazmayı kaldır.\n\n'
        'Yani bu kod bir hata değil, **yarım kalmış bir göçün ortası**. '
        'Tehlikeli olan şey çift yazmanın kendisi değil, bu durumda '
        'aylarca kalınması: kimse hangi tablonun gerçek olduğunu '
        'bilmemeye başlar. Doğru hamle göçü bitirmek.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Şema göçü sürüyor, okumalar henüz taşınmamış',
        isCorrect: true,
        feedback:
            'Doğru. Çift yazma geçici olmalıydı: yeni tabloyu doldurup '
            'okumaları çevirince eski yazma kaldırılacaktı. Sormamız '
            'gereken soru "silelim mi" değil, "göç neden bitmedi".',
      ),
      CodeOption(
        id: 'b',
        summary: 'Yedekleme amaçlı ikinci bir kopya tutuluyor',
        feedback:
            'Yedek aynı veritabanında, farklı şemayla tutulmaz — o zaman '
            'veritabanı çökünce ikisi birden gider. `_v2` adı da yedek '
            'değil sürüm işaret ediyor.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Eski rapor sorguları bozulmasın diye',
        feedback:
            'Yakın bir tahmin ve geçiş sırasında işe de yarar, ama asıl '
            'sebep bu olsaydı eski tablo bir görünüm (view) olurdu. İki '
            'ayrı yazma işlemi devam eden bir göçü gösteriyor.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_arkeoloji_sifir_tutar',
    patternId: 'arkeoloji_sifir_tutar',
    patternName: 'Sıfır tutar kontrolü',
    kind: ReviewKind.archaeology,
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 5,
    scenario:
        'Tahsilat fonksiyonunun başında sıfır tutarı erkenden geri dönen '
        'bir kontrol var. Zaten sıfır çekince bir şey olmaz, gereksiz '
        'görünüyor.',
    question: 'Bu kontrol neden konmuş olabilir?',
    code: r'''
Future<void> tahsilEt(Siparis siparis) async {
  if (siparis.tutarKurus == 0) return;
  await odemeSaglayici.cek(siparis.tutarKurus);
}
''',
    explanation:
        'Çoğu ödeme sağlayıcısında sıfır tutarlı çekim "hiçbir şey '
        'yapmamak" demek değildir: ya hata döner, ya da **doğrulama '
        'işlemi** olarak kaydedilir. İkincisi daha sinsi — müşterinin '
        'ekstresinde sıfır tutarlı satırlar görünür, mutabakat raporları '
        'şişer.\n\n'
        'Yüzde yüz indirim kuponu ya da ücretsiz deneme gibi tamamen '
        'geçerli durumlar sıfır tutar üretir. Yani bu kontrol uç durum '
        'kapatmıyor, sık görülen bir durumu doğru ele alıyor.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Sıfır çekim sağlayıcıda gereksiz kayıt oluşturuyor',
        isCorrect: true,
        feedback:
            'Doğru. Tam indirimli siparişlerde sağlayıcıya hiç gitmemek '
            'gerekiyor; yoksa ekstrede ve mutabakatta sıfır tutarlı '
            'satırlar birikiyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Gereksiz; savunmacı programlama alışkanlığı',
        feedback:
            'Savunmacı kontroller genelde `null` ya da negatif için '
            'yazılır. Tam olarak sıfırı hedefleyen bir kontrol, sıfırın '
            'gerçekten olabildiği bir iş kuralını gösterir.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Negatif tutar hatasını yakalamak için',
        feedback:
            'Negatifi yakalamıyor: `tutarKurus` eksi olsaydı kontrolden '
            'geçip sağlayıcıya giderdi. Hedef açıkça sıfır.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_arkeoloji_sabit_liste',
    patternId: 'arkeoloji_sabit_liste',
    patternName: 'Koda gömülü kimlik listesi',
    kind: ReviewKind.archaeology,
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 8,
    scenario:
        'Raporlama kodunda koda gömülü on iki müşteri kimliği var, '
        'üstünde "geçici" yazıyor ve tarih iki yıl öncesine ait. Sabit '
        'kimlik listesi kokuyor.',
    question: 'Bu liste neden konmuş olabilir?',
    code: r'''
// geçici - 2024-03
const _haricTutulanlar = {
  'c-1041', 'c-1042', 'c-1043', 'c-1044', 'c-1045', 'c-1046',
  'c-1047', 'c-1048', 'c-1049', 'c-1050', 'c-1051', 'c-1052',
};

Iterable<Musteri> raporaGirenler(Iterable<Musteri> hepsi) =>
    hepsi.where((m) => !_haricTutulanlar.contains(m.id));
''',
    explanation:
        'Ardışık kimlikler ve tek bir tarih bunun elle açılmış hesaplar '
        'ya da bozuk bir veri göçünün kalıntısı olduğunu söylüyor: o '
        'kayıtlar gerçek müşteri değil, rapora girerse sayılar yanlış '
        'çıkıyor.\n\n'
        'Burada kod değil **veri** bozuk. Listeyi silmek raporları '
        'bozar; asıl çözüm o kayıtları veritabanında işaretleyip '
        '(`test_hesabi = true`) süzmeyi oraya taşımak. "Geçici" notunun '
        'iki yıldır durması da ayrı bir ders: geçici çözümler bitiş '
        'tarihi yazılmadığında kalıcı olur.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Bozuk göçten kalan sahte kayıtları rapor dışı tutuyor',
        isCorrect: true,
        feedback:
            'Doğru. Ardışık kimlikler ve tek tarih bunu ele veriyor. '
            'Listeyi silmeden önce o kayıtları veritabanında işaretle, '
            'sonra süzmeyi oraya taşı.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Ödeme yapmayan müşterileri rapordan çıkarıyor',
        feedback:
            'İş kuralı olsaydı koda gömülü kimlik yerine bir sorgu '
            'koşulu yazılırdı — ödeme durumu zamanla değişir, sabit '
            'liste değişmez.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Kurumsal müşterilere özel rapor hazırlanıyor',
        feedback:
            'Öyle olsaydı liste "hariç tutulanlar" değil "dahil '
            'edilenler" olurdu ve zamanla büyürdü. Hariç tutma + '
            '"geçici" notu bir temizlik işine işaret ediyor.',
      ),
    ],
  ),
];
