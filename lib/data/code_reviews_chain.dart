import '../models/code_review_card.dart';

/// Kararların geri döndüğü takip soruları.
///
/// Bu dosyadaki kartların hiçbiri rastgele havuzda değil
/// ([CodeReviewCard.isFollowUp]). Her biri, haftalar önce verilmiş
/// **doğru** bir cevabın sonucu olarak geliyor.
///
/// Mekaniğin amacı şu: quizlerde cevap verince soru biter, oysa gerçek
/// hayatta karar orada başlar. Singleton'ı doğru seçersin ve sekiz hafta
/// sonra testlerin birbirine karıştığını öğrenirsin. Desenin "doğru"
/// olması bedelsiz olduğu anlamına gelmiyor — oyun bunu anlatmak yerine
/// ödeterek öğretiyor.
const List<CodeReviewCard> kCodeReviewsChain = [
  CodeReviewCard(
    id: 'review_zincir_singleton_test',
    patternId: 'singleton',
    patternName: 'Singleton geri döndü',
    speakerId: 'elif',
    difficulty: ReviewDifficulty.medium,
    isFollowUp: true,
    scenario:
        'Hatırlıyor musun, ayarları Singleton yapmıştık. Testlerde ayarlar '
        'birbirine karışıyor: bir test dili İngilizce yapıyor, sonraki '
        'test onu öyle buluyor. Sıra değişince sonuç da değişiyor.',
    question: 'Singleton\'ın test bedelini hangisi ödüyor?',
    explanation:
        'Singleton yanlış seçim değildi — tek bir ayar nesnesi gerçekten '
        'gerekliydi. Ama Singleton "tek örnek" demek değil, **global '
        'durum** demek. Global durumun bedeli testlerde çıkar: testler '
        'birbirinden yalıtılamaz. Doğru yol tekliği korumak ama erişimi '
        'enjeksiyona çevirmek: üretimde yine tek nesne, testte her '
        'teste kendi nesnesi.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Arayüz arkasına alıp dışarıdan vermek',
        isCorrect: true,
        code: r'''
abstract interface class Ayarlar {
  String get dil;
}

class UygulamaAyarlari implements Ayarlar { /* ... */ }

// Üretimde tek örnek kurulur, testte sahtesi verilir.
class SiparisServisi {
  SiparisServisi(this._ayarlar);
  final Ayarlar _ayarlar;
}
''',
        feedback:
            'Doğru. Üretimde hâlâ tek nesne var ama kimse ona global '
            'olarak uzanmıyor. Her test kendi ayarını veriyor, sıra '
            'bağımlılığı bitiyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Her testten önce çağrılan bir sıfırlama metodu',
        code: r'''
class Ayarlar {
  static Ayarlar ornek = Ayarlar._();
  Ayarlar._();

  static void testIcinSifirla() {
    ornek = Ayarlar._();
  }
}
''',
        feedback:
            'Çalışır ama kırılgan: sıfırlamayı unutan tek bir test bütün '
            'takımı bozar ve hata o testte değil sonrakinde görünür. '
            'Ayrıca üretim kodunda "testIcin" diye bir metot var.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Testleri tek tek, sırayla çalıştırmak',
        code: r'''
// dart_test.yaml
concurrency: 1
''',
        feedback:
            'Bu sorunu gizler, çözmez: testler yine birbirinin bıraktığı '
            'durumu görüyor, sadece daha yavaş görüyor. Üstelik asıl '
            'uyarıyı susturdun — kod gerçekten global duruma bağımlı.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_zincir_observer_sizinti',
    patternId: 'observer',
    patternName: 'Observer geri döndü',
    speakerId: 'elif',
    difficulty: ReviewDifficulty.medium,
    isFollowUp: true,
    scenario:
        'Stok bildirimlerini Observer ile kurmuştuk. Uygulama uzun süre '
        'açık kalınca yavaşlıyor. Baktım: ekran her açılışta yeniden '
        'abone oluyor ama kapanışta kimse abonelikten çıkmıyor. '
        'Dinleyici sayısı binlerde.',
    question: 'Sızıntıyı hangisi durdurur?',
    explanation:
        'Observer\'ın sessiz bedeli bu: abone olmak kolay, çıkmak '
        'unutuluyor. Yayıncı dinleyiciye referans tuttuğu sürece '
        'dinleyici çöp toplanamıyor — ekran kapandı ama nesnesi bellekte '
        'duruyor. Kural basit: **aboneliği kuran, iptalini de kurar.**',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Aboneliği nesnenin yaşam döngüsüne bağlamak',
        isCorrect: true,
        code: r'''
class StokEkrani extends State<StokEkrani> {
  StreamSubscription<Stok>? _abonelik;

  @override
  void initState() {
    super.initState();
    _abonelik = stokYayini.listen(_guncelle);
  }

  @override
  void dispose() {
    _abonelik?.cancel();
    super.dispose();
  }
}
''',
        feedback:
            'Doğru. Abonelik ekranla birlikte doğuyor ve ekranla birlikte '
            'ölüyor. Sızıntının kaynağı kapandı.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Dinleyici listesini belirli aralıklarla temizlemek',
        code: r'''
Timer.periodic(const Duration(minutes: 5), (_) {
  _dinleyiciler.removeWhere((d) => d.olu);
});
''',
        feedback:
            'Dinleyicinin "ölü" olduğunu nereden bileceksin? Yayıncı ona '
            'referans tuttuğu için o nesne hiç ölmüyor. Ayrıca beş dakika '
            'boyunca kapanmış ekranlara bildirim gitmeye devam ediyor.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Dinleyici sayısına üst sınır koymak',
        code: r'''
void abone(Dinleyici d) {
  if (_dinleyiciler.length >= 100) {
    _dinleyiciler.removeAt(0);
  }
  _dinleyiciler.add(d);
}
''',
        feedback:
            'Belleği kurtarır ama yanlış dinleyiciyi atar: en eski abone '
            'hâlâ açık olan ana ekran olabilir. Sızıntıyı rastgele veri '
            'kaybına çevirdin.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_zincir_saga_telafi',
    patternId: 'saga',
    patternName: 'Saga geri döndü',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    isFollowUp: true,
    scenario:
        'Saga\'yı telafi adımlarıyla kurmuştuk. Dün gece ödeme başarısız '
        'oldu, telafi çalıştı ama **telafi de başarısız oldu** — stok '
        'servisi o sırada kapalıydı. Şimdi parası alınmamış ama stoğu '
        'rezerve edilmiş siparişler var.',
    question: 'Telafinin kendisi başarısız olursa ne yapmalı?',
    explanation:
        'Saga\'nın en çok atlanan köşesi: telafi adımı da bir ağ çağrısı, '
        'o da başarısız olabilir. Bu yüzden telafiler **yeniden '
        'denenebilir** (idempotent) yazılır ve son çare olarak bir ölü '
        'mektup kuyruğuna düşer. Oradan insan müdahalesi görür — sessizce '
        'kaybolmaz. "Telafi her zaman başarılı olur" varsayımı Saga\'yı '
        'tek işlem sanmakla aynı hatadır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Telafiyi yeniden denemek, olmazsa ölü mektup kuyruğuna',
        isCorrect: true,
        code: r'''
Future<void> telafiEt(String siparisId) async {
  for (var deneme = 1; deneme <= 5; deneme++) {
    try {
      await stok.rezervasyonuBirak(siparisId); // idempotent
      return;
    } catch (_) {
      await Future<void>.delayed(Duration(seconds: 1 << deneme));
    }
  }
  await oluMektupKuyrugu.gonder(siparisId, 'telafi basarisiz');
}
''',
        feedback:
            'Doğru. Geçici arıza yeniden denemeyle geçiyor, kalıcı arıza '
            'sessizce kaybolmak yerine insanın önüne düşüyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Telafi başarısız olursa hatayı kaydedip geçmek',
        code: r'''
try {
  await stok.rezervasyonuBirak(siparisId);
} catch (hata) {
  log.hata('Telafi basarisiz: $siparisId', hata);
}
''',
        feedback:
            'Log bir kuyruk değil. Kimse o satırı okumayacak ve rezerve '
            'stok sonsuza kadar kilitli kalacak. Sessiz veri bozulması '
            'bu şekilde doğuyor.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Bütün adımları tek veritabanı işlemine almak',
        code: r'''
await db.transaction((islem) async {
  await stokRezerveEt(islem, siparis);
  await odemeAl(islem, siparis);
  await kargoOlustur(islem, siparis);
});
''',
        feedback:
            'Saga\'ya geçmemizin sebebi tam olarak buydu: ödeme ve kargo '
            'ayrı servislerde, aynı veritabanı işlemine giremezler. '
            'Başladığın yere döndün.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_zincir_repository_nplus1',
    patternId: 'repository',
    patternName: 'Repository geri döndü',
    speakerId: 'can',
    difficulty: ReviewDifficulty.medium,
    isFollowUp: true,
    scenario:
        'Repository\'yi kurduk, ekran kodu temizlendi. Ama müşteri listesi '
        'ekranı açılırken 200 ayrı sorgu atıyor: liste için bir sorgu, '
        'sonra her müşterinin siparişi için birer tane daha.',
    question: 'N+1 sorgu problemini hangisi çözer?',
    explanation:
        'Repository veri erişimini gizlediği için **ne kadar pahalı '
        'olduğunu da** gizliyor: `musteri.siparisler` masum bir alan gibi '
        'görünüyor ama her çağrıda ağa çıkıyor. Soyutlamanın bedeli bu. '
        'Çözüm soyutlamayı kaldırmak değil, ona toplu erişim yolu '
        'eklemek — çağıran ne istediğini baştan söylesin.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Repository\'ye toplu yükleme metodu eklemek',
        isCorrect: true,
        code: r'''
abstract interface class MusteriDeposu {
  Future<List<Musteri>> hepsi();

  /// Siparişleri tek sorguda beraber getirir.
  Future<List<Musteri>> hepsiSiparislerle();
}
''',
        feedback:
            'Doğru. Çağıran ihtiyacını baştan bildiriyor, depo tek sorgu '
            'atıyor. Soyutlama duruyor, bedeli görünür oldu.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Her müşterinin siparişlerini önbelleğe almak',
        code: r'''
Future<List<Siparis>> siparisler(String musteriId) async {
  return _onbellek.putIfAbsent(
    musteriId,
    () => _baglanti.sorgu('select * from siparis where musteri_id = ?'),
  );
}
''',
        feedback:
            'İlk açılışta yine 200 sorgu atılıyor — önbellek ancak '
            'ikinci kez yardım ediyor. Üstelik artık bayat veri ve '
            'önbellek geçersizleştirme sorunun var.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Liste ekranında Repository\'yi atlayıp SQL yazmak',
        code: r'''
final satirlar = await baglanti.sorgu(
  'select m.*, s.* from musteri m '
  'left join siparis s on s.musteri_id = m.id',
);
''',
        feedback:
            'Hızlı olur ama Repository\'yi kurma sebebini çöpe atar: '
            'veritabanı bilgisi yeniden ekran koduna sızar. Üstelik bu '
            'kaçamak bir kez yapılınca kural olur.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_zincir_sigorta_firtina',
    patternId: 'circuit_breaker',
    patternName: 'Circuit Breaker geri döndü',
    speakerId: 'elif',
    difficulty: ReviewDifficulty.hard,
    isFollowUp: true,
    scenario:
        'Sigortayı koyduk, ödeme sağlayıcısı çökünce sistem ayakta kaldı. '
        'Ama sağlayıcı toparlanıp sigorta açılınca biriken bütün istekler '
        'aynı anda üstüne gitti ve sağlayıcı yeniden çöktü. Üç kez '
        'tekrarlandı.',
    question: 'Açılma fırtınasını hangisi engeller?',
    explanation:
        'Sigortanın üç durumu var: kapalı, açık ve **yarı açık**. Çoğu '
        'uygulamada yarı açık durum atlanıyor ve sigorta kapalıdan '
        'doğrudan tam geçişe dönüyor — toparlanmakta olan servisi ikinci '
        'kez deviren şey bu. Yarı açıkta yalnızca birkaç deneme geçer; '
        'başarılıysa kapanır, değilse yeniden açılır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Yarı açık durumda yalnızca birkaç isteği geçirmek',
        isCorrect: true,
        code: r'''
enum SigortaDurumu { kapali, acik, yariAcik }

Future<T> calistir<T>(Future<T> Function() islem) async {
  if (_durum == SigortaDurumu.acik && _beklemeBitti) {
    _durum = SigortaDurumu.yariAcik;
    _denemeHakki = 3;
  }
  if (_durum == SigortaDurumu.yariAcik && _denemeHakki-- <= 0) {
    throw SigortaAcik();
  }
  // ... başarı sayısı eşiği geçerse _durum = kapali
}
''',
        feedback:
            'Doğru. Servis üç istekle yoklanıyor; ayaktaysa kapı tam '
            'açılıyor, değilse sigorta yeniden atıyor. Fırtına yok.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Bekleme süresini uzatmak',
        code: r'''
final sigorta = Sigorta(
  esik: 5,
  bekleme: const Duration(minutes: 5),
);
''',
        feedback:
            'Fırtınayı geciktirir, önlemez: beş dakika sonra yine bütün '
            'birikmiş istekler aynı anda gidiyor. Üstelik sağlayıcı bir '
            'dakikada toparlansa bile dört dakika boşuna bekliyorsun.',
      ),
      CodeOption(
        id: 'c',
        summary: 'İsteklere rastgele gecikme eklemek',
        code: r'''
await Future<void>.delayed(
  Duration(milliseconds: Random().nextInt(2000)),
);
return _saglayici.cek(tutar);
''',
        feedback:
            'Dağıtma (jitter) gerçek bir teknik ve yardımcı olur, ama tek '
            'başına yetmez: iki saniyeye yayılmış bin istek hâlâ bin '
            'istek. Sigortanın kendisinin ölçülü açılması gerekiyor.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_zincir_factory_sisme',
    patternId: 'factory_method',
    patternName: 'Factory geri döndü',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    isFollowUp: true,
    scenario:
        'Ödeme fabrikasını kurmuştuk, iki sağlayıcı vardı. Şimdi on dört '
        'sağlayıcı var ve her yeni ülkeye açıldığımızda aynı dosyayı '
        'açıyoruz. Fabrika hepsini tanıyor, hepsini import ediyor.',
    question: 'Fabrikayı her seferinde açmaktan hangisi kurtarır?',
    explanation:
        'Factory Method bağımlılığı tersine çevirdi ama hepsini tek '
        'noktada topladı: fabrika artık on dört sağlayıcıyı tanıyor, yani '
        'açık/kapalı ilkesini fabrika ihlal ediyor. Kayıt tablosuna '
        'geçince yön değişiyor — sağlayıcı fabrikayı tanıyor, fabrika '
        'sağlayıcıları tanımıyor. Yeni sağlayıcı artık yalnızca kendi '
        'dosyasını ekliyor.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Sağlayıcıların kendilerini kaydettiği bir tablo',
        isCorrect: true,
        code: r'''
class OdemeKayit {
  static final _kurucular = <String, Odeme Function()>{};

  static void kaydet(String kod, Odeme Function() kurucu) =>
      _kurucular[kod] = kurucu;

  static Odeme olustur(String kod) =>
      (_kurucular[kod] ?? (throw BilinmeyenSaglayici(kod)))();
}

// iyzico_odeme.dart içinde, fabrikaya dokunmadan:
OdemeKayit.kaydet('iyzico', IyzicoOdeme.new);
''',
        feedback:
            'Doğru. Fabrika hiçbir sağlayıcıyı tanımıyor. Yeni ülke '
            'eklemek tek dosya eklemek demek.',
      ),
      CodeOption(
        id: 'b',
        summary: 'switch yerine if zinciri yazmak',
        code: r'''
Odeme olustur(String kod) {
  if (kod == 'iyzico') return IyzicoOdeme();
  if (kod == 'stripe') return StripeOdeme();
  if (kod == 'paypal') return PayPalOdeme();
  // ... on bir tane daha
  throw BilinmeyenSaglayici(kod);
}
''',
        feedback:
            'Aynı dosya, aynı sorun, daha uzun hâli. Hangi dallanma '
            'yapısını kullandığın önemli değil — mesele fabrikanın '
            'hepsini tanıyor olması.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Bölgelere göre ikinci bir fabrika açmak',
        code: r'''
class AvrupaOdemeFabrikasi { /* 6 saglayici */ }
class AsyaOdemeFabrikasi { /* 8 saglayici */ }

Odeme olustur(String bolge, String kod) => switch (bolge) {
  'eu' => AvrupaOdemeFabrikasi().olustur(kod),
  'asia' => AsyaOdemeFabrikasi().olustur(kod),
  _ => throw BilinmeyenBolge(bolge),
};
''',
        feedback:
            'Bir dosyayı ikiye böldün, üçüncü bölge gelince üçe '
            'böleceksin. Üstelik şimdi hem fabrikayı hem bölge eşlemesini '
            'açman gerekiyor — açılacak dosya sayısı arttı.',
      ),
    ],
  ),
];
