import '../models/code_review_card.dart';

/// Komşu desenlerin ayrıldığı yer — zor kademe.
///
/// Buradaki yanlış seçenekler "kötü kod" değil: çoğu kendi başına geçerli
/// bir desen. Soru hangisinin **istenen** desen olduğunu sorar, çünkü
/// gerçek hayatta hata genelde yanlış kod yazmak değil, yakın bir deseni
/// yanlış yerde kullanmaktır.
const List<CodeReviewCard> kCodeReviewsHard = [
  CodeReviewCard(
    id: 'review_saga_koreografi',
    patternId: 'saga',
    patternName: 'Saga — koreografi biçimi',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 12,
    scenario:
        'Saga\'ya geçtik ama merkezdeki düzenleyici sınıf bütün servisleri '
        'tanıyor ve her değişiklikte o açılıyor. Servisler birbirinden '
        'habersiz ilerlesin istiyoruz.',
    question: 'Saga\'nın koreografi (choreography) biçimine uyan hangisi?',
    explanation:
        'Saga\'nın iki biçimi var. **Orkestrasyon**: merkezî bir '
        'düzenleyici adımları sırayla çağırır — izlemesi kolay, ama '
        'merkez bütün servisleri tanır. **Koreografi**: merkez yoktur; '
        'her servis bir olay yayınlar, ilgilenen servis o olayı dinleyip '
        'kendi adımını atar ve kendi olayını yayınlar. Bağ gevşer, '
        'karşılığında akışın tamamını tek yerden okumak zorlaşır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Her servisin olayı dinleyip kendi olayını yayınlaması',
        isCorrect: true,
        code: r'''
// Ödeme servisi
kuyruk.dinle('SiparisOlusturuldu', (olay) async {
  try {
    await tahsilEt(olay.tutar);
    await kuyruk.yayinla('OdemeAlindi', olay.siparisId);
  } catch (_) {
    await kuyruk.yayinla('OdemeBasarisiz', olay.siparisId);
  }
});

// Stok servisi: telafiyi kendisi dinler
kuyruk.dinle('OdemeBasarisiz', (olay) async {
  await rezervasyonuBirak(olay.siparisId);
});
''',
        feedback:
            'Doğru. Merkez yok: ödeme servisi stoktan, stok servisi '
            'ödemeden habersiz. İkisi de yalnızca olayları tanıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Merkezî bir düzenleyicinin adımları sırayla çağırması',
        code: r'''
class SiparisDuzenleyici {
  Future<void> calistir(Siparis siparis) async {
    await stok.rezerveEt(siparis);
    try {
      await odeme.tahsilEt(siparis.tutar);
    } catch (_) {
      await stok.rezervasyonuBirak(siparis);
      rethrow;
    }
    await kargo.olustur(siparis);
  }
}
''',
        feedback:
            'Bu Saga\'nın **orkestrasyon** biçimi — geçerli bir desen, ama '
            'şikâyet ettiğin durumun kendisi: merkez üç servisi de '
            'tanıyor.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Servislerin birbirini doğrudan çağırması',
        code: r'''
class OdemeServisi {
  Future<void> tahsilEt(Siparis siparis) async {
    final sonuc = await _saglayici.cek(siparis.tutar);
    if (sonuc.basarili) {
      await kargoServisi.olustur(siparis);
    } else {
      await stokServisi.rezervasyonuBirak(siparis);
    }
  }
}
''',
        feedback:
            'Merkez kalktı ama bağ gevşemedi: ödeme servisi artık kargo ve '
            'stok servislerini doğrudan tanıyor. Koreografide servisler '
            'birbirini değil olayları tanır.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_event_sourcing_bakiye',
    patternId: 'event_sourcing',
    patternName: 'Event Sourcing',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 12,
    scenario:
        'Cüzdan bakiyesinde tutarsızlık var ve "bu bakiye nasıl oluştu" '
        'sorusunu cevaplayamıyoruz. Geçmişi de denetlenebilir istiyoruz.',
    question: 'Event Sourcing desenine uyan hangisi?',
    explanation:
        'Event Sourcing\'de kaynak gerçek, durumun kendisi değil onu '
        'oluşturan **olaylar dizisidir**. Bakiye saklanmaz, olaylar '
        'yeniden oynatılarak hesaplanır. Geçmiş değiştirilemez olduğu için '
        '"nasıl bu hâle geldi" sorusunun cevabı her zaman elde olur.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Durumu saklamayıp olayları oynatarak hesaplamak',
        isCorrect: true,
        code: r'''
sealed class CuzdanOlayi {}
class ParaYatirildi extends CuzdanOlayi {
  ParaYatirildi(this.kurus);
  final int kurus;
}
class ParaCekildi extends CuzdanOlayi {
  ParaCekildi(this.kurus);
  final int kurus;
}

class Cuzdan {
  Cuzdan(this.olaylar);
  final List<CuzdanOlayi> olaylar;

  int get bakiye => olaylar.fold(0, (toplam, olay) => switch (olay) {
    ParaYatirildi(:final kurus) => toplam + kurus,
    ParaCekildi(:final kurus) => toplam - kurus,
  });
}
''',
        feedback:
            'Doğru. Bakiye bir alan değil, olayların toplamı. Herhangi bir '
            'ana geri sarıp o günkü bakiyeyi de hesaplayabilirsin.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Bakiyeyi tutup yanına değişiklik günlüğü yazmak',
        code: r'''
class Cuzdan {
  int bakiye = 0;

  Future<void> yatir(int kurus) async {
    bakiye += kurus;
    await gunluk.ekle('yatirma', kurus, DateTime.now());
  }
}
''',
        feedback:
            'Bu bir denetim günlüğü (audit log). Faydalı ama gerçek kaynak '
            'hâlâ `bakiye` alanı: günlükle alan birbirinden ayrı '
            'düşebilir — tutarsızlığın sebebi tam olarak bu.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Her değişiklikte satırın yeni sürümünü yazmak',
        code: r'''
Future<void> yatir(String cuzdanId, int kurus) async {
  final su = await db.sonSurum(cuzdanId);
  await db.ekle('cuzdan_surum', {
    'cuzdan_id': cuzdanId,
    'surum': su.surum + 1,
    'bakiye': su.bakiye + kurus,
  });
}
''',
        feedback:
            'Bu sürümleme (temporal table). Geçmiş bakiyeleri verir ama '
            '**neden** değiştiğini vermez: yatırma mı, iade mi, düzeltme mi '
            'olduğu kayıtta yok.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_bulkhead_havuz',
    patternId: 'bulkhead',
    patternName: 'Bulkhead',
    speakerId: 'elif',
    difficulty: ReviewDifficulty.hard,
    minWeek: 13,
    scenario:
        'Rapor servisi yavaşlayınca bütün bağlantı havuzunu tüketiyor ve '
        'ödeme istekleri de bekliyor. Raporun ödemeyi batırmasını '
        'istemiyorum.',
    question: 'Bulkhead desenine uyan hangisi?',
    explanation:
        'Bulkhead, geminin su geçirmez bölmelerinden geliyor: kaynakları '
        'bölmelere ayırır, böylece bir bölmenin dolması diğerlerini '
        'etkilemez. Her iş türüne kendi havuzu verilir; rapor kendi '
        'havuzunu tüketir, ödemeninkine dokunamaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Her iş türüne ayrı, sınırlı kaynak havuzu vermek',
        isCorrect: true,
        code: r'''
class Bolme {
  Bolme(this.adet) : _bosluk = adet;
  final int adet;
  int _bosluk;
  final _kuyruk = <Completer<void>>[];

  Future<T> calistir<T>(Future<T> Function() islem) async {
    if (_bosluk == 0) {
      final bekle = Completer<void>();
      _kuyruk.add(bekle);
      await bekle.future;
    }
    _bosluk--;
    try {
      return await islem();
    } finally {
      _bosluk++;
      if (_kuyruk.isNotEmpty) _kuyruk.removeAt(0).complete();
    }
  }
}

final raporBolmesi = Bolme(5);
final odemeBolmesi = Bolme(20);
''',
        feedback:
            'Doğru. Rapor en fazla beş eşzamanlı iş çalıştırabiliyor; '
            'yavaşlasa bile ödemenin yirmi kişilik havuzuna '
            'dokunamıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Hata üst üste gelince rapor çağrılarını kesmek',
        code: r'''
final raporSigortasi = Sigorta(esik: 5, bekleme: Duration(seconds: 30));

Future<Rapor> raporGetir(Sorgu sorgu) =>
    raporSigortasi.calistir(() => raporServisi.uret(sorgu));
''',
        feedback:
            'Bu Circuit Breaker. Rapor servisi **hata verirse** korur, ama '
            'senin derdin yavaşlık: hata vermeden yavaş çalışan servis '
            'sigortayı attırmaz, havuzu yine doldurur.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Saniyedeki rapor isteği sayısını sınırlamak',
        code: r'''
final raporLimiti = HizSiniri(saniyede: 10);

Future<Rapor> raporGetir(Sorgu sorgu) async {
  if (!raporLimiti.izinVer()) throw CokFazlaIstek();
  return raporServisi.uret(sorgu);
}
''',
        feedback:
            'Bu hız sınırlama (rate limiting). Girişi kısar ama eşzamanlı '
            '**çalışan** iş sayısını sınırlamaz: saniyede on istek de her '
            'biri bir dakika sürerse havuz yine dolar.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_specification_musteri',
    patternId: 'specification',
    patternName: 'Specification',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 13,
    scenario:
        '"Kurumsal ve riskli müşteri" tanımı üç yerde farklı yazılmış. '
        'Kuralı hem bellekte süzmek hem sorguya çevirmek istiyoruz.',
    question: 'Specification desenine uyan hangisi?',
    explanation:
        'Specification, bir iş kuralını nesneye dönüştürür. Nesne olduğu '
        'için kural tek yerde tanımlanır, `ve` / `veya` ile birleştirilebilir '
        've hem bellekteki nesneye uygulanabilir hem sorguya çevrilebilir.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Kuralı birleştirilebilir bir nesne hâline getirmek',
        isCorrect: true,
        code: r'''
abstract class Sart<T> {
  bool saglar(T aday);
  Sart<T> ve(Sart<T> diger) => _Ve(this, diger);
}

class _Ve<T> extends Sart<T> {
  _Ve(this.sol, this.sag);
  final Sart<T> sol, sag;

  @override
  bool saglar(T aday) => sol.saglar(aday) && sag.saglar(aday);
}

class Kurumsal extends Sart<Musteri> {
  @override
  bool saglar(Musteri m) => m.vergiNo != null;
}

class Riskli extends Sart<Musteri> {
  @override
  bool saglar(Musteri m) => m.gecikmisOdeme > 2;
}

final hedef = Kurumsal().ve(Riskli());
''',
        feedback:
            'Doğru. Kural tek yerde ve birleştirilebilir: `Kurumsal().ve('
            'Riskli())`. Aynı nesneden SQL üreten bir ziyaretçi de '
            'yazabilirsin.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Kuralı bir fonksiyon olarak geçmek',
        code: r'''
bool kurumsalVeRiskli(Musteri m) => m.vergiNo != null && m.gecikmisOdeme > 2;

final hedefler = musteriler.where(kurumsalVeRiskli).toList();
''',
        feedback:
            'Tekrarı önler ama nesne değil: parçalara ayırıp yeniden '
            'birleştiremezsin ve bir fonksiyonun içini okuyup SQL\'e '
            'çeviremezsin. Milyonlarca satırı belleğe çekmek zorunda '
            'kalırsın.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Sorguyu kuran bir sınıf yazmak',
        code: r'''
class MusteriSorgusu {
  final _kosullar = <String>[];

  MusteriSorgusu kurumsal() => this.._kosullar.add('vergi_no is not null');
  MusteriSorgusu riskli() => this.._kosullar.add('gecikmis_odeme > 2');

  String sql() => 'select * from musteri where ${_kosullar.join(' and ')}';
}
''',
        feedback:
            'Bu Query Object. Veritabanı tarafını güzel çözüyor ama kuralı '
            'bellekteki bir `Musteri` nesnesine uygulayamazsın — kural '
            'SQL metnine gömülü.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_chain_of_responsibility_istek',
    patternId: 'chain_of_responsibility',
    patternName: 'Chain of Responsibility',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 14,
    scenario:
        'Gelen isteği sırayla kimlik, yetki ve hız sınırı kontrolünden '
        'geçirmek istiyoruz. Herhangi biri reddederse zincir orada '
        'durmalı.',
    question: 'Chain of Responsibility desenine uyan hangisi?',
    explanation:
        'Chain of Responsibility, isteği bir halkalar zincirinden geçirir. '
        'Her halka ya isteği işler ve zinciri **durdurur**, ya da bir '
        'sonrakine devreder. Gönderen kimin cevap vereceğini bilmez; '
        'halkalar birbirini de tanımaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Her halkanın ya cevaplaması ya sonrakine devretmesi',
        isCorrect: true,
        code: r'''
abstract class Halka {
  Halka? sonraki;

  Cevap? isle(Istek istek) => sonraki?.isle(istek);
}

class KimlikHalkasi extends Halka {
  @override
  Cevap? isle(Istek istek) {
    if (istek.token == null) return Cevap.reddet(401);
    return super.isle(istek);
  }
}

class HizSiniriHalkasi extends Halka {
  @override
  Cevap? isle(Istek istek) {
    if (_asildi(istek.ip)) return Cevap.reddet(429);
    return super.isle(istek);
  }
}
''',
        feedback:
            'Doğru. Her halka ya reddedip zinciri kesiyor ya `super.isle` '
            'ile devrediyor. Sıra dışarıdan kuruluyor, halkalar birbirini '
            'tanımıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Kontrolleri tek metotta sırayla çağırmak',
        code: r'''
Cevap isle(Istek istek) {
  final kimlik = kimlikKontrol(istek);
  if (kimlik != null) return kimlik;

  final yetki = yetkiKontrol(istek);
  if (yetki != null) return yetki;

  return calistir(istek);
}
''',
        feedback:
            'Aynı işi yapıyor ama zincir nesneleşmedi: sırayı çalışma '
            'anında değiştiremez, bir halkayı yalnızca bazı yollara '
            'ekleyemezsin. Her yeni kontrol bu metodu açtırır.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Her kontrolün isteği sarmalayıp zenginleştirmesi',
        code: r'''
class LoglayanIsleyici implements Isleyici {
  LoglayanIsleyici(this._ic);
  final Isleyici _ic;

  @override
  Cevap isle(Istek istek) {
    final basladi = DateTime.now();
    final cevap = _ic.isle(istek);
    _logla(istek, DateTime.now().difference(basladi));
    return cevap;
  }
}
''',
        feedback:
            'Bu Decorator — çok benzer görünür. Fark şu: Decorator her '
            'zaman içtekini çağırır ve davranış **ekler**; zincirde ise bir '
            'halka akışı durdurup kendisi cevap verebilir.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_mediator_form',
    patternId: 'mediator',
    patternName: 'Mediator',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 14,
    scenario:
        'Formdaki alanlar birbirini tetikliyor: ülke seçilince şehir '
        'yüklensin, kargo tipi değişince tutar güncellensin. Alanlar '
        'birbirini doğrudan çağırıyor ve çorba oldu.',
    question: 'Mediator desenine uyan hangisi?',
    explanation:
        'Mediator, birbiriyle konuşan nesneleri doğrudan bağ kurmaktan '
        'kurtarır: hepsi yalnızca aracıyı tanır, aracı da kimin neye '
        'tepki vereceğini bilir. Observer\'dan farkı, aracının '
        '**koordinasyon mantığını kendi içinde taşımasıdır**; Observer '
        'sadece duyurur.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Bütün etkileşimi bilen tek bir aracı',
        isCorrect: true,
        code: r'''
class FormAracisi {
  FormAracisi(this.ulke, this.sehir, this.kargo, this.tutar);
  final Alan ulke, sehir, kargo, tutar;

  void degisti(Alan kaynak) {
    if (kaynak == ulke) {
      sehir.secenekleriYukle(ulke.deger);
      sehir.temizle();
    } else if (kaynak == kargo) {
      tutar.ayarla(_hesapla(kargo.deger, ulke.deger));
    }
  }
}

// Alanlar yalnızca aracıyı tanır:
// ulke.onChanged = () => araci.degisti(ulke);
''',
        feedback:
            'Doğru. Alanlar birbirini hiç tanımıyor; "ülke değişince şehir '
            'temizlenir" kuralı tek yerde okunuyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Alanların birbirini dinlemesi',
        code: r'''
ulke.dinle((deger) {
  sehir.secenekleriYukle(deger);
  sehir.temizle();
});

kargo.dinle((deger) {
  tutar.ayarla(_hesapla(deger, ulke.deger));
});
''',
        feedback:
            'Bu Observer. Bağ biraz gevşedi ama koordinasyon mantığı yine '
            'dağınık ve `kargo` dinleyicisi `ulke`\'yi okuduğu için gizli '
            'bir bağ kalmış. Mediator bu mantığı tek nesnede toplar.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Formu tek metotla dışarı açmak',
        code: r'''
class FormCephesi {
  Future<void> gonder(FormVerisi veri) async {
    await _dogrula(veri);
    await _kaydet(veri);
    await _bildir(veri);
  }
}
''',
        feedback:
            'Bu Facade: dışarıya sade bir kapı açıyor. Oysa senin sorunun '
            'dışarıyla değil, nesnelerin **kendi aralarındaki** '
            'konuşmasıyla ilgili.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_proxy_tembel',
    patternId: 'proxy',
    patternName: 'Proxy — tembel yükleme',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 15,
    scenario:
        'Rapor nesnesi kurulurken 40 MB\'lık ek dosyayı da yüklüyor. '
        'Çoğu durumda o dosyaya hiç bakılmıyor.',
    question: 'Proxy desenine (tembel yükleme) uyan hangisi?',
    explanation:
        'Proxy, gerçek nesnenin yerine geçen ve ona **erişimi denetleyen** '
        'aynı arayüzü sunan bir vekildir: tembel yükleme, yetki kontrolü, '
        'uzak çağrı. Decorator\'dan farkı amacıdır — Decorator yetenek '
        'ekler, Proxy erişimi yönetir ve gerçek nesneyi genellikle '
        'kendisi yaratır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Gerçeğini ilk kullanımda kuran, aynı arayüzlü vekil',
        isCorrect: true,
        code: r'''
class EkDosyaVekili implements EkDosya {
  EkDosyaVekili(this._yol);
  final String _yol;
  EkDosya? _gercek;

  EkDosya get _ic => _gercek ??= DiskEkDosya(_yol);

  @override
  int get boyut => _ic.boyut;

  @override
  List<int> icerik() => _ic.icerik();
}
''',
        feedback:
            'Doğru. Vekil kurulurken disk okunmuyor; gerçek nesne ancak '
            'içeriğe ilk erişimde doğuyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Gerçeğini dışarıdan alıp üstüne yetenek ekleyen sarmal',
        code: r'''
class OlculenEkDosya implements EkDosya {
  OlculenEkDosya(this._ic);
  final EkDosya _ic;

  @override
  List<int> icerik() {
    final basladi = DateTime.now();
    final veri = _ic.icerik();
    _metrik.kaydet(DateTime.now().difference(basladi));
    return veri;
  }
}
''',
        feedback:
            'Bu Decorator: gerçek nesneyi dışarıdan alıyor (demek ki zaten '
            'kurulmuş) ve üstüne ölçüm ekliyor. Tembel yükleme sağlamaz.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Alanı geç başlatılan olarak işaretlemek',
        code: r'''
class Rapor {
  Rapor(this._yol);
  final String _yol;

  late final EkDosya ekDosya = DiskEkDosya(_yol);
}
''',
        feedback:
            'Dart\'ın `late final` özelliği bu tek sınıfta işi görür ve '
            'basit olduğu için çoğu zaman doğru tercihtir. Ama desen '
            'değil: `EkDosya` yerine geçen bir nesne yok, dolayısıyla '
            'aynı tembelliği başka yerde yeniden kullanamazsın.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_idempotency_odeme',
    patternId: 'idempotency',
    patternName: 'Idempotency Key',
    speakerId: 'elif',
    difficulty: ReviewDifficulty.hard,
    minWeek: 15,
    scenario:
        'Mobil uygulama zayıf şebekede ödeme isteğini iki kez gönderiyor. '
        'Müşteriden iki kez para çekiliyor.',
    question: 'Idempotency Key desenine uyan hangisi?',
    explanation:
        'Idempotency key, istemcinin ürettiği benzersiz bir anahtarı '
        'isteğe iliştirmesidir. Sunucu bu anahtarı kaydeder; aynı anahtar '
        'tekrar gelirse işlemi **yeniden yapmaz**, ilk sonucu döner. '
        'Böylece aynı istek kaç kez gelirse gelsin etki bir kez oluşur.',
    options: [
      CodeOption(
        id: 'a',
        summary:
            'İstemcinin ürettiği anahtarla sonucu saklayıp tekrarı '
            'aynı sonuçla cevaplamak',
        isCorrect: true,
        code: r'''
Future<OdemeSonucu> tahsilEt(String islemAnahtari, int kurus) async {
  final onceki = await _anahtarDeposu.bul(islemAnahtari);
  if (onceki != null) return onceki.sonuc;

  final sonuc = await _saglayici.cek(kurus);
  await _anahtarDeposu.kaydet(islemAnahtari, sonuc);
  return sonuc;
}
''',
        feedback:
            'Doğru. İkinci istek aynı anahtarla gelince sağlayıcıya hiç '
            'gidilmiyor, ilk sonuç dönüyor. İstemci rahatça tekrar '
            'deneyebilir.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Aynı tutarda yakın zamanlı ödemeyi engellemek',
        code: r'''
Future<OdemeSonucu> tahsilEt(String musteriId, int kurus) async {
  final son = await _deponun.sonOdeme(musteriId);
  if (son != null &&
      son.kurus == kurus &&
      DateTime.now().difference(son.an) < const Duration(seconds: 30)) {
    throw MukerrerOdeme();
  }
  return _saglayici.cek(kurus);
}
''',
        feedback:
            'Bu sezgisel bir tekrar yakalama. Hem yanlış pozitif verir '
            '(müşteri gerçekten iki kez aynı tutarı ödemek isteyebilir) hem '
            'yanlış negatif (31. saniyede gelen tekrar geçer).',
      ),
      CodeOption(
        id: 'c',
        summary: 'Ödeme sırasında müşteriyi kilitlemek',
        code: r'''
Future<OdemeSonucu> tahsilEt(String musteriId, int kurus) async {
  await _kilit.al('odeme:$musteriId');
  try {
    return await _saglayici.cek(kurus);
  } finally {
    await _kilit.birak('odeme:$musteriId');
  }
}
''',
        feedback:
            'Kilit eşzamanlı iki isteği sıraya sokar ama tekrarı '
            'engellemez: ilki bitip kilit bırakılınca ikinci istek sırayla '
            'çalışır ve ikinci kez para çeker.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_acl_eski_erp',
    patternId: 'anti_corruption_layer',
    patternName: 'Anti-Corruption Layer',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 16,
    scenario:
        'Eski ERP\'nin kavramları bizimkine hiç uymuyor: orada "CARI_KOD", '
        '"HAR_TIP" gibi alanlar var. Bu kavramlar yeni koda sızmaya '
        'başladı.',
    question: 'Anti-Corruption Layer desenine uyan hangisi?',
    explanation:
        'Anti-Corruption Layer, yabancı bir sistemin **kavram modelini** '
        'kendi modelimizden ayıran koruyucu katmandır. Adapter tek bir '
        'arayüzü çevirir; ACL ise bir sınır çizer ve o sınırda yabancı '
        'kavramları kendi dilimize tercüme eder, böylece dışarının modeli '
        'içeri sızmaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Sınırda yabancı kavramları kendi modeline çeviren katman',
        isCorrect: true,
        code: r'''
/// Kendi modelimiz — ERP'nin hiçbir kavramını tanımaz.
class Cari {
  Cari({required this.id, required this.unvan, required this.bakiye});
  final String id;
  final String unvan;
  final int bakiye;
}

/// Sınır: ERP'nin dili burada bitiyor.
class ErpCariKatmani {
  ErpCariKatmani(this._erp);
  final EskiErpApi _erp;

  Future<Cari> getir(String id) async {
    final kayit = await _erp.cariOku(CARI_KOD: id);
    return Cari(
      id: kayit['CARI_KOD'] as String,
      unvan: kayit['CARI_UNVAN'] as String,
      bakiye: _kurusaCevir(kayit['BAKIYE_TL']),
    );
  }
}
''',
        feedback:
            'Doğru. `Cari` ERP\'den habersiz; çeviri tek bir sınırda '
            'yapılıyor. ERP değişirse yalnızca bu katman değişir.',
      ),
      CodeOption(
        id: 'b',
        summary:
            'ERP kaydını olduğu gibi taşıyıp alan adlarını '
            'yeniden adlandırmak',
        code: r'''
class Cari {
  Cari.fromErp(Map<String, Object?> kayit)
      : cariKod = kayit['CARI_KOD'] as String,
        cariUnvan = kayit['CARI_UNVAN'] as String,
        harTip = kayit['HAR_TIP'] as int;

  final String cariKod;
  final String cariUnvan;
  final int harTip;
}
''',
        feedback:
            'Kavramlar sızmış durumda: `harTip` ne demek olduğunu yalnızca '
            'ERP biliyor ve bu alan artık bütün koduna yayılacak. ACL\'nin '
            'engellediği tam olarak bu.',
      ),
      CodeOption(
        id: 'c',
        summary: 'ERP çağrısını kendi arayüzümüze uyduran sarmalayıcı',
        code: r'''
class ErpAdaptoru implements CariServisi {
  ErpAdaptoru(this._erp);
  final EskiErpApi _erp;

  @override
  Future<Map<String, Object?>> getir(String id) =>
      _erp.cariOku(CARI_KOD: id);
}
''',
        feedback:
            'Bu Adapter: imzayı çeviriyor ama **modeli** çevirmiyor — geri '
            'dönen hâlâ ERP\'nin ham kaydı. ACL ile Adapter arasındaki '
            'fark burada.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_visitor_rapor',
    patternId: 'visitor',
    patternName: 'Visitor',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.hard,
    minWeek: 16,
    scenario:
        'Belge ağacında paragraf, tablo ve görsel düğümleri var. Her yeni '
        'işlem (HTML üret, kelime say, PDF\'e bas) için düğüm sınıflarını '
        'yeniden açıyoruz.',
    question: 'Visitor desenine uyan hangisi?',
    explanation:
        'Visitor, veri yapısı ile üzerinde çalışan işlemleri ayırır. '
        'Düğüm sınıfları sabit kalır; her yeni işlem yeni bir ziyaretçi '
        'sınıfı olur. Takas şu: işlem eklemek bedavadır, ama yeni bir '
        'düğüm türü eklemek bütün ziyaretçileri açtırır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'İşlemi ayrı bir ziyaretçi sınıfına almak',
        isCorrect: true,
        code: r'''
abstract interface class Ziyaretci<T> {
  T paragraf(Paragraf dugum);
  T tablo(Tablo dugum);
}

abstract class Dugum {
  T kabulEt<T>(Ziyaretci<T> ziyaretci);
}

class Paragraf extends Dugum {
  @override
  T kabulEt<T>(Ziyaretci<T> z) => z.paragraf(this);
}

class KelimeSayaci implements Ziyaretci<int> {
  @override
  int paragraf(Paragraf d) => d.metin.split(' ').length;

  @override
  int tablo(Tablo d) => 0;
}
''',
        feedback:
            'Doğru. Yeni işlem = yeni ziyaretçi sınıfı. `Paragraf` ve '
            '`Tablo` bir daha açılmıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Her düğüme işlemi yapan metot eklemek',
        code: r'''
class Paragraf extends Dugum {
  String htmlUret() => '<p>$metin</p>';
  int kelimeSay() => metin.split(' ').length;
  void pdfeBas(PdfTuval tuval) => tuval.yaz(metin);
}
''',
        feedback:
            'Her yeni işlem bütün düğüm sınıflarını açtırıyor — şikâyet '
            'ettiğin durum. Ayrıca PDF kütüphanesi belge modeline sızmış '
            'oluyor.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Düğüm tipine göre switch yazmak',
        code: r'''
int kelimeSay(Dugum dugum) => switch (dugum) {
  Paragraf(:final metin) => metin.split(' ').length,
  Tablo(:final hucreler) => hucreler.length,
  _ => 0,
};
''',
        feedback:
            'Dart\'ın sealed sınıf + switch birleşimi burada gerçekten iyi '
            'bir seçenek: derleyici eksik dalı yakalar. Ama klasik Visitor '
            'değil — ve `_ => 0` dalı yüzünden bu hâliyle derleyici '
            'korumasını da kaybetmişsin.',
      ),
    ],
  ),
];
