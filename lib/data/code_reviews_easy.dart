import '../models/code_review_card.dart';

/// Temel tasarım desenleri — kolay kademe.
///
/// Buradaki sorular kitap örneğine yakın: desen tek bakışta tanınır.
/// Soran kişi Can (junior); oyuncu CTO olarak doğru olanı gösteriyor.
/// Yanlış seçenekler rastgele değil, her biri ya sık yapılan bir hatayı ya
/// da karıştırılan komşu bir deseni temsil ediyor.
const List<CodeReviewCard> kCodeReviewsEasy = [
  CodeReviewCard(
    id: 'review_singleton_ayarlar',
    patternId: 'singleton',
    patternName: 'Singleton',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    scenario:
        'Ayarları her yerden okuyoruz ama her çağrıda dosya yeniden '
        'açılıyor. Tek bir örnek olsun istiyoruz.',
    question: 'Singleton desenine uyan hangisi?',
    explanation:
        'Singleton, bir sınıftan uygulama boyunca tek bir örnek olmasını '
        've ona ortak bir noktadan erişilmesini sağlar. İki parçası var: '
        'dışarıdan kurulumu engelleyen özel kurucu ve örneği tutan statik '
        'alan. Statik metot yığını tek örnek üretmez — hiç örnek üretmez; '
        'fabrika ise her çağrıda yenisini verir.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Özel kurucu, örneği statik alanda tutan sınıf',
        isCorrect: true,
        // Doğru cevap bedelsiz değil: bu seçim 8 hafta sonra
        // takip sorusunu doğuruyor (bkz. code_reviews_chain.dart).
        followUpId: 'review_zincir_singleton_test',
        followUpDelayWeeks: 8,
        code: r'''
class Ayarlar {
  Ayarlar._();

  static final Ayarlar instance = Ayarlar._();

  final Map<String, String> _degerler = {};

  String? oku(String anahtar) => _degerler[anahtar];
}
''',
        feedback:
            'Doğru. Özel kurucu (`Ayarlar._()`) dışarıdan kurulumu kapatıyor, '
            '`instance` tek örneği tutuyor. Erişim tek noktadan.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Sadece statik metotlardan oluşan yardımcı sınıf',
        code: r'''
class Ayarlar {
  static final Map<String, String> _degerler = {};

  static String? oku(String anahtar) => _degerler[anahtar];

  static void yaz(String anahtar, String deger) {
    _degerler[anahtar] = deger;
  }
}
''',
        feedback:
            'Bu bir statik yardımcı sınıf, Singleton değil. Ortada bir nesne '
            'yok: arayüz uygulayamaz, testte sahtesiyle değiştirilemez, '
            'kalıtılamaz. Singleton\'ın amacı "tek nesne", "hiç nesne" değil.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Her çağrıda yeni nesne döndüren fabrika',
        code: r'''
class Ayarlar {
  Ayarlar();

  static Ayarlar olustur() => Ayarlar();

  final Map<String, String> _degerler = {};

  String? oku(String anahtar) => _degerler[anahtar];
}
''',
        feedback:
            'Bu Factory Method\'a yakın ve sorunu çözmüyor: `olustur()` her '
            'çağrıda yeni bir nesne veriyor, dolayısıyla ayarlar yine '
            'paylaşılmıyor.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_factory_odeme',
    patternId: 'factory_method',
    patternName: 'Factory Method',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 2,
    scenario:
        'Üç ödeme sağlayıcısıyla çalışıyoruz. Dördüncüsü geldiğinde her '
        'yeri tek tek düzeltmek istemiyorum.',
    question: 'Factory Method desenine uyan hangisi?',
    explanation:
        'Factory Method, hangi somut sınıfın kurulacağı kararını tek bir '
        'yere toplar ve çağıran tarafa ortak arayüzü verir. Yeni sağlayıcı '
        'eklemek fabrikaya bir satır eklemek olur; çağıran kod hiç '
        'değişmez.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Ortak arayüz döndüren tek bir kurucu nokta',
        isCorrect: true,
        // Doğru cevap bedelsiz değil: bu seçim 10 hafta sonra
        // takip sorusunu doğuruyor (bkz. code_reviews_chain.dart).
        followUpId: 'review_zincir_factory_sisme',
        followUpDelayWeeks: 10,
        code: r'''
abstract interface class Odeme {
  Future<bool> tahsilEt(int kurus);
}

class OdemeFabrikasi {
  static Odeme olustur(String saglayici) => switch (saglayici) {
    'iyzico' => IyzicoOdeme(),
    'stripe' => StripeOdeme(),
    _ => throw ArgumentError('Bilinmeyen sağlayıcı: $saglayici'),
  };
}
''',
        feedback:
            'Doğru. Karar tek yerde, çağıran taraf yalnızca `Odeme` '
            'arayüzünü görüyor. Yeni sağlayıcı = fabrikaya bir satır.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Çağrı yerinde if/else ile doğrudan kurulum',
        code: r'''
Future<bool> siparisiTamamla(String saglayici, int kurus) async {
  if (saglayici == 'iyzico') {
    return IyzicoOdeme().tahsilEt(kurus);
  } else if (saglayici == 'stripe') {
    return StripeOdeme().tahsilEt(kurus);
  }
  throw ArgumentError('Bilinmeyen sağlayıcı');
}
''',
        feedback:
            'Burada desen yok. Aynı if/else zinciri iade, iptal ve raporlama '
            'için de kopyalanacak; dördüncü sağlayıcı geldiğinde hepsini '
            'bulman gerekecek. Factory Method tam olarak bunu engeller.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Tek örnek tutan sınıf',
        code: r'''
class OdemeServisi {
  OdemeServisi._();

  static final OdemeServisi instance = OdemeServisi._();

  Future<bool> tahsilEt(int kurus) => IyzicoOdeme().tahsilEt(kurus);
}
''',
        feedback:
            'Bu Singleton. Tek örnek veriyor ama sağlayıcı seçimini '
            'çözmüyor: iyzico hâlâ koda gömülü.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_observer_stok',
    patternId: 'observer',
    patternName: 'Observer',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 2,
    scenario:
        'Stok değişince arama dizini, önbellek ve bildirim servisi haberdar '
        'olmalı. Yarın dördüncüsü eklenecek.',
    question: 'Observer desenine uyan hangisi?',
    explanation:
        'Observer, bir nesnedeki değişikliği önceden tanımadığı dinleyicilere '
        'duyurur. Kaynak yalnızca "bir şey değişti" der; kimin dinlediğini '
        'bilmez. Yeni dinleyici eklemek kaynağa dokunmadan olur.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Dinleyici listesi tutup değişimi duyuran kaynak',
        isCorrect: true,
        // Doğru cevap bedelsiz değil: bu seçim 9 hafta sonra
        // takip sorusunu doğuruyor (bkz. code_reviews_chain.dart).
        followUpId: 'review_zincir_observer_sizinti',
        followUpDelayWeeks: 9,
        code: r'''
class StokDeposu {
  final List<void Function(String, int)> _dinleyiciler = [];

  void dinle(void Function(String, int) geriCagri) {
    _dinleyiciler.add(geriCagri);
  }

  void guncelle(String urunId, int adet) {
    for (final dinleyici in _dinleyiciler) {
      dinleyici(urunId, adet);
    }
  }
}
''',
        feedback:
            'Doğru. Depo dinleyicilerin kim olduğunu bilmiyor; yeni dinleyici '
            'eklemek `dinle()` çağırmaktan ibaret.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Değişimden sonra ilgili servisleri tek tek çağırmak',
        code: r'''
class StokDeposu {
  final AramaDizini _dizin;
  final Onbellek _onbellek;
  final BildirimServisi _bildirim;

  void guncelle(String urunId, int adet) {
    _dizin.yenile(urunId);
    _onbellek.sil(urunId);
    _bildirim.gonder(urunId, adet);
  }
}
''',
        feedback:
            'Bu sıkı bağ. Depo üç servisi de tanımak zorunda; dördüncüsü '
            'geldiğinde bu sınıf yeniden değişir. Observer\'ın kaçındığı '
            'durum tam olarak bu.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Belirli aralıklarla değişiklik var mı diye bakmak',
        code: r'''
Timer.periodic(const Duration(seconds: 5), (_) {
  final yeniAdet = depo.adetOku(urunId);
  if (yeniAdet != sonBilinenAdet) {
    dizin.yenile(urunId);
    sonBilinenAdet = yeniAdet;
  }
});
''',
        feedback:
            'Bu yoklama (polling), Observer değil. Değişiklik olmasa da '
            'çalışır, olduğunda da beş saniye geç fark eder.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_strategy_kargo',
    patternId: 'strategy',
    patternName: 'Strategy',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 3,
    scenario:
        'Kargo ücreti kampanyaya göre değişiyor. Kural sayısı her ay '
        'artıyor ve hesaplama metodu şişti.',
    question: 'Strategy desenine uyan hangisi?',
    explanation:
        'Strategy, birbirinin yerine geçebilen algoritmaları ayrı sınıflara '
        'alır ve çalışma anında değiştirilebilir kılar. Yeni kural eklemek '
        'yeni bir sınıf yazmaktır; mevcut kodun hiçbiri açılmaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Ortak arayüzü uygulayan, dışarıdan verilen hesaplayıcılar',
        isCorrect: true,
        code: r'''
abstract interface class KargoKurali {
  int ucret(int tutar, int agirlikGram);
}

class UcretsizKargo implements KargoKurali {
  @override
  int ucret(int tutar, int agirlikGram) => 0;
}

class SepetTutarinaGore implements KargoKurali {
  @override
  int ucret(int tutar, int agirlikGram) => tutar > 50000 ? 0 : 2999;
}

class Sepet {
  Sepet(this._kural);
  final KargoKurali _kural;
}
''',
        feedback:
            'Doğru. Her kural kendi sınıfında, sepet hangi kuralla '
            'çalıştığını dışarıdan alıyor. Yeni kampanya = yeni sınıf.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Tek metotta büyüyen switch',
        code: r'''
int kargoUcreti(String kampanya, int tutar, int agirlikGram) {
  switch (kampanya) {
    case 'ucretsiz':
      return 0;
    case 'sepet_tutari':
      return tutar > 50000 ? 0 : 2999;
    case 'agirlik':
      return (agirlikGram / 1000).ceil() * 1500;
    default:
      return 2999;
  }
}
''',
        feedback:
            'Her yeni kampanya bu metodu yeniden açtırıyor. Strategy\'nin '
            'çözdüğü sorun bu: değişen parçayı sınıfa taşımak.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Her kampanya için sepetin alt sınıfı',
        code: r'''
class Sepet {
  int kargoUcreti(int tutar) => 2999;
}

class UcretsizKargoSepeti extends Sepet {
  @override
  int kargoUcreti(int tutar) => 0;
}
''',
        feedback:
            'Burada algoritma değil sepetin kendisi çoğalıyor. İki kampanyayı '
            'birlikte uygulamak gerektiğinde çıkmaza girersin; Strategy '
            'davranışı nesneden ayırır.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_adapter_sms',
    patternId: 'adapter',
    patternName: 'Adapter',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 3,
    scenario:
        'Eski SMS kütüphanesinin arayüzü bizim `Bildirim` arayüzümüze '
        'uymuyor ama kütüphaneyi değiştiremiyoruz.',
    question: 'Adapter desenine uyan hangisi?',
    explanation:
        'Adapter, uyumsuz bir arayüzü beklenen arayüze çevirir. Eski koda '
        'dokunmadan, çağıran tarafı da değiştirmeden iki tarafı '
        'buluşturur — tek iş çeviri yapmaktır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Hedef arayüzü uygulayıp eskisine çeviren sarmalayıcı',
        isCorrect: true,
        code: r'''
abstract interface class Bildirim {
  Future<void> gonder(String kime, String mesaj);
}

class SmsAdaptoru implements Bildirim {
  SmsAdaptoru(this._eski);
  final EskiSmsIstemcisi _eski;

  @override
  Future<void> gonder(String kime, String mesaj) {
    return _eski.sendSms(phone: kime, body: mesaj, encoding: 'utf8');
  }
}
''',
        feedback:
            'Doğru. Adaptör `Bildirim` arayüzünü uyguluyor, içeride eski '
            'kütüphanenin kendi imzasına çeviriyor. İki taraf da değişmedi.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Çağrı yerlerini eski kütüphaneye göre düzeltmek',
        code: r'''
Future<void> sifreSifirla(String telefon) async {
  await EskiSmsIstemcisi().sendSms(
    phone: telefon,
    body: 'Kodunuz: 123456',
    encoding: 'utf8',
  );
}
''',
        feedback:
            'Eski kütüphanenin imzası bütün koda yayılıyor. Kütüphaneyi '
            'değiştirmen gerektiğinde her çağrıyı bulman gerekecek — '
            'Adapter\'ın engellediği şey bu.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Eski istemciden kalıtıp metot eklemek',
        code: r'''
class GelismisSmsIstemcisi extends EskiSmsIstemcisi {
  Future<void> topluGonder(List<String> numaralar, String mesaj) async {
    for (final numara in numaralar) {
      await sendSms(phone: numara, body: mesaj, encoding: 'utf8');
    }
  }
}
''',
        feedback:
            'Bu yetenek ekliyor ama arayüz çevirmiyor; sınıf hâlâ '
            '`Bildirim` değil. Üstelik eski sınıfın iç yapısına bağlandın.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_builder_rapor',
    patternId: 'builder',
    patternName: 'Builder',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 4,
    scenario:
        'Rapor nesnesinin on bir alanı var, çoğu isteğe bağlı. Kurucu '
        'çağrıları okunmaz hâle geldi.',
    question: 'Builder desenine uyan hangisi?',
    explanation:
        'Builder, karmaşık bir nesneyi adım adım kurar ve kurulumu '
        'nesnenin kendisinden ayırır. Her adım ne yaptığını adıyla söyler; '
        'nesne ancak `build()` çağrıldığında, tek parça hâlinde doğar.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Adım adım kurup sonunda nesneyi veren kurucu sınıf',
        isCorrect: true,
        code: r'''
class RaporKurucu {
  String _baslik = '';
  DateTime? _baslangic;
  bool _grafikEkle = false;

  RaporKurucu baslik(String deger) => this.._baslik = deger;
  RaporKurucu tarihAraligi(DateTime bas) => this.._baslangic = bas;
  RaporKurucu grafikli() => this.._grafikEkle = true;

  Rapor build() => Rapor(_baslik, _baslangic, _grafikEkle);
}
''',
        feedback:
            'Doğru. Okunur: `RaporKurucu().baslik("Q4").grafikli().build()`. '
            'Nesne tek seferde ve tamamlanmış hâlde doğuyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Gittikçe uzayan kurucu aşırı yüklemeleri',
        code: r'''
class Rapor {
  Rapor(this.baslik);
  Rapor.tarihli(this.baslik, this.baslangic);
  Rapor.tarihliGrafikli(this.baslik, this.baslangic, this.grafikEkle);

  final String baslik;
  DateTime? baslangic;
  bool grafikEkle = false;
}
''',
        feedback:
            'Buna teleskopik kurucu denir: her yeni alan kombinasyonu yeni '
            'bir kurucu doğurur. Builder tam olarak bu patlamayı önler.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Hazır rapor türleri döndüren fabrika',
        code: r'''
class RaporFabrikasi {
  static Rapor aylik() => Rapor('Aylık', DateTime.now(), true);
  static Rapor yillik() => Rapor('Yıllık', DateTime.now(), false);
}
''',
        feedback:
            'Bu Factory: hazır birkaç türü veriyor. Oysa sorun serbest '
            'kombinasyonlarla kurulum; on bir alanın her birleşimi için '
            'fabrika metodu yazamazsın.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_decorator_onbellek',
    patternId: 'decorator',
    patternName: 'Decorator',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 4,
    scenario:
        'Ürün servisine loglama, sonra önbellek eklemek istiyoruz. '
        'Yarın ikisi birden gerekebilir.',
    question: 'Decorator desenine uyan hangisi?',
    explanation:
        'Decorator, aynı arayüzü uygulayan bir sarmalayıcıyla nesneye '
        'çalışma anında davranış ekler. Sarmalayıcılar üst üste '
        'dizilebildiği için kombinasyon patlaması olmaz: loglama + '
        'önbellek, iki sınıfı iç içe geçirmekten ibaret.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Aynı arayüzü uygulayıp içtekine devreden sarmalayıcı',
        isCorrect: true,
        code: r'''
class OnbellekliUrunServisi implements UrunServisi {
  OnbellekliUrunServisi(this._ic);
  final UrunServisi _ic;
  final Map<String, Urun> _kutu = {};

  @override
  Future<Urun> getir(String id) async {
    final hazir = _kutu[id];
    if (hazir != null) return hazir;
    return _kutu[id] = await _ic.getir(id);
  }
}
''',
        feedback:
            'Doğru. `OnbellekliUrunServisi(LoglayanUrunServisi(gercek))` '
            'yazarak ikisini birden kullanabilirsin — sıralamayı da sen '
            'seçersin.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Her kombinasyon için ayrı alt sınıf',
        code: r'''
class LoglayanUrunServisi extends UrunServisi {}
class OnbellekliUrunServisi extends UrunServisi {}
class LoglayanVeOnbellekliUrunServisi extends UrunServisi {}
''',
        feedback:
            'Sınıf patlaması. Üçüncü yetenek (ör. yeniden deneme) '
            'eklendiğinde sekiz sınıf gerekir. Decorator bunu önlemek için '
            'var.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Metodun içinde bayraklarla dallanmak',
        code: r'''
class UrunServisi {
  UrunServisi({this.logla = false, this.onbellekle = false});
  final bool logla;
  final bool onbellekle;

  Future<Urun> getir(String id) async {
    if (logla) print('getir $id');
    if (onbellekle && _kutu.containsKey(id)) return _kutu[id]!;
    return _veritabanindanGetir(id);
  }
}
''',
        feedback:
            'Bütün yetenekler tek sınıfa yığılıyor ve her biri her çağrıda '
            'kontrol ediliyor. Yeni yetenek yine bu sınıfı açtırır.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_repository_musteri',
    patternId: 'repository',
    patternName: 'Repository',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 5,
    scenario:
        'SQL sorguları ekran kodunun içine dağılmış. Testlerde gerçek '
        'veritabanı açmak zorunda kalıyoruz.',
    question: 'Repository desenine uyan hangisi?',
    explanation:
        'Repository, veriye erişimi arkasına saklayan bir arayüz koyar. '
        'Üst katman "müşteriyi getir" der, verinin nereden geldiğini '
        'bilmez. Testte sahte bir uygulama vererek veritabanı olmadan '
        'çalışabilirsin.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Veri kaynağını gizleyen arayüz ve uygulaması',
        isCorrect: true,
        // Doğru cevap bedelsiz değil: bu seçim 7 hafta sonra
        // takip sorusunu doğuruyor (bkz. code_reviews_chain.dart).
        followUpId: 'review_zincir_repository_nplus1',
        followUpDelayWeeks: 7,
        code: r'''
abstract interface class MusteriDeposu {
  Future<Musteri?> bul(String id);
  Future<void> kaydet(Musteri musteri);
}

class SqlMusteriDeposu implements MusteriDeposu {
  SqlMusteriDeposu(this._baglanti);
  final Baglanti _baglanti;

  @override
  Future<Musteri?> bul(String id) async {
    final satir = await _baglanti.sorgu('select * from musteri where id=?', [id]);
    return satir == null ? null : Musteri.fromRow(satir);
  }
}
''',
        feedback:
            'Doğru. Üst katman yalnızca `MusteriDeposu` arayüzünü görüyor; '
            'testte `BellekteMusteriDeposu` verip veritabanısız koşarsın.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Ekran kodunun doğrudan sorgu çalıştırması',
        code: r'''
class MusteriEkrani extends StatelessWidget {
  Future<Musteri?> _getir(String id) async {
    final satir = await baglanti.sorgu(
      'select * from musteri where id = ?',
      [id],
    );
    return satir == null ? null : Musteri.fromRow(satir);
  }
}
''',
        feedback:
            'Sorgu ekrana sızmış. Tablo adı değişirse ekranları dolaşman '
            'gerekir ve bu ekranı test etmek için veritabanı şart olur.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Yalnızca veriyi taşıyan sınıf',
        code: r'''
class Musteri {
  Musteri({required this.id, required this.ad, required this.email});

  final String id;
  final String ad;
  final String email;

  factory Musteri.fromRow(Map<String, Object?> satir) =>
      Musteri(id: satir['id']! as String, ad: satir['ad']! as String,
              email: satir['email']! as String);
}
''',
        feedback:
            'Bu bir veri modeli (entity/DTO). Gerekli ama Repository değil: '
            'veriyi nereden alacağını hâlâ kimse söylemiyor.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_di_bildirim',
    patternId: 'dependency_injection',
    patternName: 'Dependency Injection',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 5,
    scenario:
        'Sipariş servisi testte gerçekten e-posta gönderiyor. Bağımlılığı '
        'sahtesiyle değiştiremiyoruz.',
    question: 'Dependency Injection desenine uyan hangisi?',
    explanation:
        'Bağımlılık enjeksiyonunda sınıf ihtiyacı olan şeyi kendisi '
        'kurmaz, dışarıdan alır. Böylece üretimde gerçeği, testte sahtesi '
        'verilir ve sınıf kimi kullandığını bilmez.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Bağımlılığı kurucudan alan sınıf',
        isCorrect: true,
        code: r'''
class SiparisServisi {
  SiparisServisi(this._posta);
  final PostaServisi _posta;

  Future<void> tamamla(Siparis siparis) async {
    await _kaydet(siparis);
    await _posta.gonder(siparis.email, 'Siparişiniz alındı');
  }
}
''',
        feedback:
            'Doğru. Testte `SiparisServisi(SahtePostaServisi())` yazıp '
            'gerçekten posta göndermeden doğrulayabilirsin.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Bağımlılığı kendi içinde kuran sınıf',
        code: r'''
class SiparisServisi {
  final PostaServisi _posta = SmtpPostaServisi(
    sunucu: 'smtp.sirket.com',
    port: 587,
  );

  Future<void> tamamla(Siparis siparis) async {
    await _posta.gonder(siparis.email, 'Siparişiniz alındı');
  }
}
''',
        feedback:
            'Sınıf somut uygulamaya çivilenmiş. Testte araya giremezsin; '
            'sorunun kaynağı tam olarak bu satır.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Bağımlılığı global bir kayıt noktasından çekmek',
        code: r'''
class SiparisServisi {
  Future<void> tamamla(Siparis siparis) async {
    final posta = ServisDeposu.al<PostaServisi>();
    await posta.gonder(siparis.email, 'Siparişiniz alındı');
  }
}
''',
        feedback:
            'Bu Service Locator. Testte değiştirilebilir ama bağımlılık '
            'imzada görünmüyor: sınıfın neye ihtiyacı olduğunu ancak '
            'gövdesini okuyarak anlarsın.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_facade_siparis',
    patternId: 'facade',
    patternName: 'Facade',
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 6,
    scenario:
        'Sipariş vermek için stok, ödeme, kargo ve bildirim servislerini '
        'doğru sırayla çağırmak gerekiyor. Üç ekranda da aynı sıra '
        'kopyalanmış.',
    question: 'Facade desenine uyan hangisi?',
    explanation:
        'Facade, karmaşık bir alt sistem kümesinin önüne tek ve sade bir '
        'arayüz koyar. Çağıran taraf sırayı, ayrıntıyı ve alt sistemleri '
        'bilmez; tek bir metot çağırır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Alt sistemleri tek metotta toplayan sade arayüz',
        isCorrect: true,
        code: r'''
class SiparisCephesi {
  SiparisCephesi(this._stok, this._odeme, this._kargo, this._bildirim);

  Future<SiparisSonucu> ver(Sepet sepet) async {
    await _stok.rezerveEt(sepet);
    final odendi = await _odeme.tahsilEt(sepet.tutar);
    if (!odendi) {
      await _stok.rezervasyonuBirak(sepet);
      return SiparisSonucu.odemeBasarisiz;
    }
    await _kargo.olustur(sepet);
    await _bildirim.gonder(sepet.musteriId);
    return SiparisSonucu.tamam;
  }
}
''',
        feedback:
            'Doğru. Ekranlar artık yalnızca `cephe.ver(sepet)` çağırıyor; '
            'sıra ve geri alma mantığı tek yerde.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Her ekranın alt sistemleri sırayla çağırması',
        code: r'''
Future<void> satinAlButonu(Sepet sepet) async {
  await stok.rezerveEt(sepet);
  final odendi = await odeme.tahsilEt(sepet.tutar);
  if (odendi) {
    await kargo.olustur(sepet);
    await bildirim.gonder(sepet.musteriId);
  }
}
''',
        feedback:
            'Sıra üç ekrana kopyalanmış durumda ve burada rezervasyonu geri '
            'bırakmak unutulmuş. Facade bu tekrarı ortadan kaldırır.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Tek bir alt sistemi sarmalayan sınıf',
        code: r'''
class KargoSarmalayici implements KargoArayuzu {
  KargoSarmalayici(this._eskiKargo);
  final EskiKargoApi _eskiKargo;

  @override
  Future<void> olustur(Sepet sepet) =>
      _eskiKargo.createShipment(sepet.toJson());
}
''',
        feedback:
            'Bu Adapter: tek bir sistemin arayüzünü çeviriyor. Facade ise '
            'birden çok alt sistemi tek kapının arkasına alır.',
      ),
    ],
  ),
];
