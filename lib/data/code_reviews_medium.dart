import '../models/code_review_card.dart';

/// Dağıtık sistem ve veri desenleri — orta kademe.
///
/// Burada desen tek bakışta tanınmıyor; ayrıntıya bakmak gerekiyor.
/// Soranlar Zeynep (mimari) ve Elif (dayanıklılık, operasyon).
const List<CodeReviewCard> kCodeReviewsMedium = [
  CodeReviewCard(
    id: 'review_saga_siparis',
    patternId: 'saga',
    patternName: 'Saga',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 6,
    scenario:
        'Sipariş, ödeme ve stok ayrı servislerde, ayrı veritabanlarında. '
        'Ödeme tutarsa stok rezervasyonu asılı kalıyor.',
    question: 'Saga desenine uyan hangisi?',
    explanation:
        'Saga, birden çok servise yayılan bir işi tek büyük işlem yerine '
        'sıralı yerel adımlara böler. Adımlardan biri başarısız olursa '
        'geri alma (rollback) yapılamaz — çünkü önceki adımlar çoktan '
        'kalıcı oldu — bunun yerine her adımın bir **telafi işlemi** '
        '(compensating action) çalıştırılır. Dağıtık işlemde tutarlılık '
        'böyle sağlanır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Her adımın telafi işlemiyle birlikte yürütülmesi',
        isCorrect: true,
        // Doğru cevap bedelsiz değil: bu seçim 7 hafta sonra
        // takip sorusunu doğuruyor (bkz. code_reviews_chain.dart).
        followUpId: 'review_zincir_saga_telafi',
        followUpDelayWeeks: 7,
        code: r'''
Future<void> siparisSagasi(Siparis siparis) async {
  final yapilanlar = <Future<void> Function()>[];
  try {
    await stok.rezerveEt(siparis);
    yapilanlar.add(() => stok.rezervasyonuBirak(siparis));

    await odeme.tahsilEt(siparis.tutar);
    yapilanlar.add(() => odeme.iadeEt(siparis.tutar));

    await kargo.olustur(siparis);
  } catch (_) {
    for (final telafi in yapilanlar.reversed) {
      await telafi();
    }
    rethrow;
  }
}
''',
        feedback:
            'Doğru. Her başarılı adım kendi telafisini kaydediyor; bir adım '
            'patlayınca tamamlananlar ters sırada geri alınıyor. Saga\'nın '
            'özü bu.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Üç servisi tek veritabanı işlemine almak',
        code: r'''
Future<void> siparisVer(Siparis siparis) async {
  await baglanti.transaction((islem) async {
    await stok.rezerveEt(siparis, islem);
    await odeme.tahsilEt(siparis.tutar, islem);
    await kargo.olustur(siparis, islem);
  });
}
''',
        feedback:
            'Servisler ayrı veritabanlarında olduğu için tek bir işlem '
            'onları kapsayamaz. Saga zaten "dağıtık işlem yapamıyoruz" '
            'gerçeğinden doğdu.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Başarısız adımı yeniden denemek',
        code: r'''
Future<void> siparisVer(Siparis siparis) async {
  await stok.rezerveEt(siparis);
  for (var deneme = 0; deneme < 3; deneme++) {
    try {
      await odeme.tahsilEt(siparis.tutar);
      break;
    } catch (_) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }
  await kargo.olustur(siparis);
}
''',
        feedback:
            'Bu Retry. Geçici hatalarda işe yarar ama ödeme kalıcı olarak '
            'reddedilirse stok rezervasyonu yine asılı kalır — üstelik '
            'kargo yine de oluşturuluyor.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_cqrs_panel',
    patternId: 'cqrs',
    patternName: 'CQRS',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 7,
    scenario:
        'Yönetim paneli ağır raporlar çekiyor ve aynı modeli sipariş '
        'yazarken de kullanıyoruz. Okuma yükü yazmayı yavaşlatıyor.',
    question: 'CQRS desenine uyan hangisi?',
    explanation:
        'CQRS (Command Query Responsibility Segregation) okuma ile yazmayı '
        'ayrı modellere böler. Yazma tarafı kuralları ve tutarlılığı '
        'korur; okuma tarafı ekranın ihtiyacına göre şekillenmiş, '
        'genellikle düzleştirilmiş veriyi verir. İkisi ayrı '
        'ölçeklenebilir.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Komut ve sorgu için ayrı modeller ve ayrı yollar',
        isCorrect: true,
        code: r'''
class SiparisOlusturKomutu {
  SiparisOlusturKomutu(this.musteriId, this.satirlar);
  final String musteriId;
  final List<SepetSatiri> satirlar;
}

class SiparisKomutIsleyici {
  Future<void> calistir(SiparisOlusturKomutu komut) async {
    final siparis = Siparis.olustur(komut.musteriId, komut.satirlar);
    await _yazmaDeposu.kaydet(siparis);
  }
}

class SiparisOzetiSorgusu {
  Future<List<SiparisOzeti>> calistir(DateTime gun) =>
      _okumaDeposu.gunlukOzet(gun);
}
''',
        feedback:
            'Doğru. Yazma tarafı iş kurallarını taşıyan `Siparis` nesnesiyle, '
            'okuma tarafı ekrana göre düzleştirilmiş `SiparisOzeti` ile '
            'çalışıyor. Yollar tamamen ayrı.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Tek deponun hem yazıp hem rapor üretmesi',
        code: r'''
class SiparisDeposu {
  Future<void> kaydet(Siparis siparis) => _db.ekle(siparis);

  Future<List<Siparis>> gunlukRapor(DateTime gun) async {
    final hepsi = await _db.tumSiparisler();
    return hepsi.where((s) => s.tarih.day == gun.day).toList();
  }
}
''',
        feedback:
            'Tek model iki işi de görüyor; rapor bütün siparişleri belleğe '
            'çekiyor. CQRS\'in ayırdığı tam olarak bu iki sorumluluk.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Rapor sonucunu önbelleğe almak',
        code: r'''
class SiparisDeposu {
  final Map<DateTime, List<Siparis>> _onbellek = {};

  Future<List<Siparis>> gunlukRapor(DateTime gun) async {
    return _onbellek[gun] ??= await _db.gunlukSorgu(gun);
  }
}
''',
        feedback:
            'Önbellek yükü azaltır ama model hâlâ tek. Yazma ve okuma '
            'ihtiyaçları ayrışmadığı için rapor şekli değiştiğinde yazma '
            'modeli de değişmek zorunda kalır.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_circuit_breaker_odeme',
    patternId: 'circuit_breaker',
    patternName: 'Circuit Breaker',
    speakerId: 'elif',
    difficulty: ReviewDifficulty.medium,
    minWeek: 7,
    scenario:
        'Ödeme sağlayıcısı çökünce her istek 30 saniye bekleyip hata '
        'veriyor. Bütün havuz tükeniyor ve site komple yatıyor.',
    question: 'Circuit Breaker desenine uyan hangisi?',
    explanation:
        'Circuit Breaker, arka arkaya hata alınan bir bağımlılığa giden '
        'çağrıları bir süreliğine hiç denemeden keser. Sigorta atar: '
        'çağrılar anında başarısız olur, bekleyen istek birikmez, servis '
        'toparlanınca tek bir deneme ile devre yeniden kapanır.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Üst üste hatada devreyi açıp çağrıyı hiç denememek',
        isCorrect: true,
        // Doğru cevap bedelsiz değil: bu seçim 8 hafta sonra
        // takip sorusunu doğuruyor (bkz. code_reviews_chain.dart).
        followUpId: 'review_zincir_sigorta_firtina',
        followUpDelayWeeks: 8,
        code: r'''
class Sigorta {
  int _ardArdaHata = 0;
  DateTime? _acildi;

  Future<T> calistir<T>(Future<T> Function() islem) async {
    final acildi = _acildi;
    if (acildi != null) {
      if (DateTime.now().difference(acildi) < const Duration(seconds: 30)) {
        throw SigortaAcikHatasi();
      }
      _acildi = null;
    }
    try {
      final sonuc = await islem();
      _ardArdaHata = 0;
      return sonuc;
    } catch (_) {
      if (++_ardArdaHata >= 5) _acildi = DateTime.now();
      rethrow;
    }
  }
}
''',
        feedback:
            'Doğru. Beş hatadan sonra devre açılıyor; otuz saniye boyunca '
            'çağrılar sağlayıcıya hiç gitmeden anında hata veriyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Hata alınca birkaç kez yeniden denemek',
        code: r'''
Future<bool> tahsilEt(int kurus) async {
  for (var deneme = 0; deneme < 3; deneme++) {
    try {
      return await saglayici.tahsilEt(kurus);
    } catch (_) {
      await Future<void>.delayed(Duration(seconds: 1 << deneme));
    }
  }
  throw OdemeHatasi();
}
''',
        feedback:
            'Bu Retry ve burada durumu kötüleştirir: sağlayıcı çökmüşken '
            'her istek otuz saniye yerine doksan saniye tutuyor. Sigorta '
            'tam tersini yapar — denemeyi keser.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Çağrıya zaman aşımı koymak',
        code: r'''
Future<bool> tahsilEt(int kurus) {
  return saglayici
      .tahsilEt(kurus)
      .timeout(const Duration(seconds: 3), onTimeout: () => false);
}
''',
        feedback:
            'Zaman aşımı gerekli ve faydalı ama tek başına yetmez: istekler '
            'sağlayıcıya gitmeye devam eder. Üç saniye × binlerce istek '
            'yine havuzu doldurur.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_command_geri_al',
    patternId: 'command',
    patternName: 'Command',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 8,
    scenario:
        'Editörde geri al / ileri al istiyoruz. Şu an her işlem doğrudan '
        'belgeyi değiştiriyor.',
    question: 'Command desenine uyan hangisi?',
    explanation:
        'Command, bir isteği nesneye dönüştürür. İşlem nesneleştiği için '
        'saklanabilir, sıraya konabilir, kaydedilebilir ve — en önemlisi — '
        'tersi tanımlanabilir. Geri al, yığındaki komutun `geriAl()` '
        'metodunu çağırmaktan ibaret olur.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Her işlemi uygula/geri al çifti taşıyan nesne yapmak',
        isCorrect: true,
        code: r'''
abstract interface class Komut {
  void uygula(Belge belge);
  void geriAl(Belge belge);
}

class MetinEkle implements Komut {
  MetinEkle(this.konum, this.metin);
  final int konum;
  final String metin;

  @override
  void uygula(Belge belge) => belge.ekle(konum, metin);

  @override
  void geriAl(Belge belge) => belge.sil(konum, metin.length);
}
''',
        feedback:
            'Doğru. Uygulanan komutlar bir yığına atılır; geri al, yığından '
            'çekip `geriAl()` çağırır.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Her değişiklikten önce belgenin kopyasını almak',
        code: r'''
class Editor {
  final List<Belge> _gecmis = [];

  void metinEkle(int konum, String metin) {
    _gecmis.add(belge.kopyala());
    belge.ekle(konum, metin);
  }

  void geriAl() => belge = _gecmis.removeLast();
}
''',
        feedback:
            'Bu Memento\'ya yakın ve çalışır, ama her adımda belgenin tamamı '
            'kopyalanır. Büyük belgede bellek tüketir ve "ne yapıldığını" '
            'bilmediğin için işlemi kaydedip tekrar oynatamazsın.',
      ),
      CodeOption(
        id: 'c',
        summary: 'İşlem tipini enum ile tutup switch ile uygulamak',
        code: r'''
enum IslemTipi { ekle, sil, bicimlendir }

void uygula(IslemTipi tip, Belge belge, int konum, String metin) {
  switch (tip) {
    case IslemTipi.ekle:
      belge.ekle(konum, metin);
    case IslemTipi.sil:
      belge.sil(konum, metin.length);
    case IslemTipi.bicimlendir:
      belge.bicimlendir(konum);
  }
}
''',
        feedback:
            'İşlem nesneleşmedi: tersini almak için ikinci bir switch '
            'yazman gerekir ve ikisini senkron tutmak zorundasın. Command '
            'uygula ile geri alı aynı nesnede tutar.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_template_method_disaaktarim',
    patternId: 'template_method',
    patternName: 'Template Method',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 8,
    scenario:
        'CSV, Excel ve PDF dışa aktarımı aynı sırayı izliyor: veri çek, '
        'biçimlendir, dosyaya yaz, logla. Sadece biçimlendirme değişiyor.',
    question: 'Template Method desenine uyan hangisi?',
    explanation:
        'Template Method, bir algoritmanın iskeletini üst sınıfta sabitler '
        've değişen adımları alt sınıflara bırakır. Sıra üst sınıfta tek '
        'yerde durur; alt sınıf yalnızca kendi adımını doldurur.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Sırayı üst sınıfta sabitleyip adımı alt sınıfa bırakmak',
        isCorrect: true,
        code: r'''
abstract class DisaAktarim {
  Future<void> calistir(Sorgu sorgu) async {
    final veri = await _cek(sorgu);
    final icerik = bicimlendir(veri);
    await _yaz(icerik);
    _logla(veri.length);
  }

  /// Alt sınıfın dolduracağı tek adım.
  List<int> bicimlendir(List<Satir> veri);
}

class CsvAktarim extends DisaAktarim {
  @override
  List<int> bicimlendir(List<Satir> veri) => utf8.encode(
    veri.map((s) => s.alanlar.join(',')).join('\n'),
  );
}
''',
        feedback:
            'Doğru. İskelet `calistir()` içinde; alt sınıflar yalnızca '
            '`bicimlendir` yazıyor. Sıraya yeni bir adım eklemek tek '
            'dosyada oluyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Biçimlendiriciyi dışarıdan nesne olarak vermek',
        code: r'''
class DisaAktarim {
  DisaAktarim(this._bicimlendirici);
  final Bicimlendirici _bicimlendirici;

  Future<void> calistir(Sorgu sorgu) async {
    final veri = await _cek(sorgu);
    await _yaz(_bicimlendirici.bicimlendir(veri));
  }
}
''',
        feedback:
            'Bu Strategy — iyi bir çözüm, hatta çoğu zaman daha esnek. Ama '
            'soru Template Method\'u soruyor: orada değişen adım kalıtımla, '
            'burada bileşimle veriliyor.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Sırayı her alt sınıfın kendi içinde tekrar yazması',
        code: r'''
class CsvAktarim {
  Future<void> calistir(Sorgu sorgu) async {
    final veri = await _cek(sorgu);
    await _yaz(utf8.encode(veri.map((s) => s.alanlar.join(',')).join('\n')));
    _logla(veri.length);
  }
}

class PdfAktarim {
  Future<void> calistir(Sorgu sorgu) async {
    final veri = await _cek(sorgu);
    await _yaz(PdfYazici().uret(veri));
    _logla(veri.length);
  }
}
''',
        feedback:
            'Sıra üç sınıfa kopyalanmış. Loglamaya bir alan eklemek '
            'gerektiğinde üçünü de açman gerekir — ve birini unutursun.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_state_siparis_durumu',
    patternId: 'state',
    patternName: 'State',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 9,
    scenario:
        'Siparişin altı durumu var ve her metot "hangi durumdayım" diye '
        'baştan kontrol ediyor. İptal kuralları her yere dağılmış.',
    question: 'State desenine uyan hangisi?',
    explanation:
        'State deseni, nesnenin durumunu ayrı sınıflara çıkarır ve '
        'davranışı o sınıflara devreder. "Bu durumda ne yapılabilir" '
        'sorusunun cevabı tek yerde — durumun kendi sınıfında — durur; '
        'dev if zincirleri kaybolur.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Her durumu kendi davranışını bilen sınıfa çıkarmak',
        isCorrect: true,
        code: r'''
abstract interface class SiparisDurumu {
  SiparisDurumu iptalEt();
  SiparisDurumu kargoyaVer();
}

class OdemeBekliyor implements SiparisDurumu {
  @override
  SiparisDurumu iptalEt() => const Iptal();

  @override
  SiparisDurumu kargoyaVer() =>
      throw StateError('Ödeme alınmadan kargoya verilemez');
}

class Hazirlaniyor implements SiparisDurumu {
  @override
  SiparisDurumu iptalEt() => const IadeBekliyor();

  @override
  SiparisDurumu kargoyaVer() => const Yolda();
}
''',
        feedback:
            'Doğru. Her durum kendi geçişlerini biliyor. Yeni durum eklemek '
            'yeni bir sınıf; mevcut durumlara dokunulmuyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Durumu enum tutup her metotta kontrol etmek',
        code: r'''
enum Durum { odemeBekliyor, hazirlaniyor, yolda, teslim, iptal, iade }

class Siparis {
  Durum durum = Durum.odemeBekliyor;

  void iptalEt() {
    if (durum == Durum.odemeBekliyor) {
      durum = Durum.iptal;
    } else if (durum == Durum.hazirlaniyor) {
      durum = Durum.iade;
    } else if (durum == Durum.yolda) {
      throw StateError('Yoldaki sipariş iptal edilemez');
    }
  }
}
''',
        feedback:
            'Sorunun kendisi bu. Her yeni metot aynı altı dallı zinciri '
            'tekrar yazar ve bir dalı unutmak sessiz hataya yol açar.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Geçişleri bir eşlemede tutmak',
        code: r'''
const gecisler = <Durum, Set<Durum>>{
  Durum.odemeBekliyor: {Durum.hazirlaniyor, Durum.iptal},
  Durum.hazirlaniyor: {Durum.yolda, Durum.iade},
};

bool gecebilirMi(Durum su, Durum hedef) =>
    gecisler[su]?.contains(hedef) ?? false;
''',
        feedback:
            'Hangi geçişin yasal olduğunu düzgün tutuyor ama davranışı '
            'taşımıyor: "iptal edilince para iadesi başlat" gibi işler yine '
            'dışarıda bir if zincirinde kalır.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_unit_of_work_fatura',
    patternId: 'unit_of_work',
    patternName: 'Unit of Work',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 9,
    scenario:
        'Fatura kesilirken üç tablo güncelleniyor. İkincisi patlayınca '
        'birincisi kaydedilmiş kalıyor ve veri tutarsız oluyor.',
    question: 'Unit of Work desenine uyan hangisi?',
    explanation:
        'Unit of Work, bir iş boyunca yapılan bütün değişiklikleri biriktirir '
        've sonunda hepsini tek bir işlemde yazar. Ya hepsi kaydedilir ya '
        'hiçbiri; aradaki yarım durum oluşmaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Değişiklikleri biriktirip sonda tek işlemde yazmak',
        isCorrect: true,
        code: r'''
class IsBirimi {
  IsBirimi(this._baglanti);
  final Baglanti _baglanti;
  final List<void Function(Islem)> _bekleyenler = [];

  void kaydet(void Function(Islem) degisiklik) =>
      _bekleyenler.add(degisiklik);

  Future<void> tamamla() async {
    await _baglanti.transaction((islem) async {
      for (final degisiklik in _bekleyenler) {
        degisiklik(islem);
      }
    });
    _bekleyenler.clear();
  }
}
''',
        feedback:
            'Doğru. Değişiklikler `tamamla()` çağrılana kadar yazılmıyor; '
            'tek işlem içinde ya hepsi geçiyor ya hiçbiri.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Her deponun kendi yazısını hemen yapması',
        code: r'''
Future<void> faturaKes(Fatura fatura) async {
  await faturaDeposu.kaydet(fatura);
  await stokDeposu.dus(fatura.satirlar);
  await muhasebeDeposu.isle(fatura);
}
''',
        feedback:
            'Üç ayrı yazma, üç ayrı işlem. İkincisi patlarsa birincisi '
            'kalıcı olmuş olur — anlattığın sorunun aynısı.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Hata olursa elle geri almak',
        code: r'''
Future<void> faturaKes(Fatura fatura) async {
  await faturaDeposu.kaydet(fatura);
  try {
    await stokDeposu.dus(fatura.satirlar);
  } catch (_) {
    await faturaDeposu.sil(fatura.id);
    rethrow;
  }
}
''',
        feedback:
            'Bu telafi mantığı (Saga\'ya yakın) ve aynı veritabanındayken '
            'gereksiz: silme işlemi de patlayabilir. Tek veritabanında '
            'doğru araç işlemdir.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_outbox_olay',
    patternId: 'outbox',
    patternName: 'Transactional Outbox',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 10,
    scenario:
        'Sipariş kaydedildikten sonra kuyruğa olay basıyoruz. Kuyruk '
        'erişilemezken sipariş kaydediliyor ama olay kayboluyor.',
    question: 'Transactional Outbox desenine uyan hangisi?',
    explanation:
        'Outbox, yayınlanacak olayı iş verisiyle **aynı veritabanı '
        'işleminde** bir tabloya yazar. Böylece "kayıt oldu ama olay '
        'gitmedi" durumu imkânsızlaşır. Ayrı bir süreç bu tabloyu okuyup '
        'kuyruğa basar ve başarılı olanı işaretler.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Olayı iş verisiyle aynı işlemde tabloya yazmak',
        isCorrect: true,
        code: r'''
Future<void> siparisKaydet(Siparis siparis) async {
  await baglanti.transaction((islem) async {
    await islem.ekle('siparis', siparis.toMap());
    await islem.ekle('giden_kutusu', {
      'tip': 'SiparisOlusturuldu',
      'govde': jsonEncode(siparis.toMap()),
      'gonderildi': false,
    });
  });
}

/// Ayrı süreç: gönderilmemiş satırları kuyruğa basar.
Future<void> gidenKutusunuBosalt() async {
  for (final satir in await baglanti.sorgu(
      'select * from giden_kutusu where gonderildi = false')) {
    await kuyruk.bas(satir['tip'], satir['govde']);
    await baglanti.guncelle('giden_kutusu', satir['id'], {'gonderildi': true});
  }
}
''',
        feedback:
            'Doğru. Sipariş ve olay aynı işlemde yazılıyor; kuyruk o an '
            'kapalı olsa bile olay tabloda duruyor ve sonra gönderiliyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Kayıttan hemen sonra kuyruğa basmak',
        code: r'''
Future<void> siparisKaydet(Siparis siparis) async {
  await baglanti.ekle('siparis', siparis.toMap());
  await kuyruk.bas('SiparisOlusturuldu', jsonEncode(siparis.toMap()));
}
''',
        feedback:
            'Mevcut durumun bu. İki satır arasında kuyruk düşerse sipariş '
            'kaydedilmiş, olay kaybolmuş olur. "İki ayrı sistem, tek '
            'işlem" imkânsızlığı.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Kuyruğa basmayı yeniden denemek',
        code: r'''
Future<void> siparisKaydet(Siparis siparis) async {
  await baglanti.ekle('siparis', siparis.toMap());
  for (var deneme = 0; deneme < 5; deneme++) {
    try {
      await kuyruk.bas('SiparisOlusturuldu', jsonEncode(siparis.toMap()));
      return;
    } catch (_) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }
}
''',
        feedback:
            'Retry olasılığı azaltır ama kaldırmaz: süreç yeniden '
            'başlatılırsa bellekteki deneme de gider. Outbox olayı kalıcı '
            'bir yere yazdığı için bunu tamamen çözer.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_retry_backoff_api',
    patternId: 'retry_backoff',
    patternName: 'Retry with Exponential Backoff',
    speakerId: 'elif',
    difficulty: ReviewDifficulty.medium,
    minWeek: 10,
    scenario:
        'Kargo API\'si ara sıra 503 dönüyor. Hemen tekrar deneyince aynı '
        'anda yüzlerce istek gidiyor ve servisi büsbütün devirmiş oluyoruz.',
    question: 'Üstel geri çekilmeli yeniden deneme hangisi?',
    explanation:
        'Üstel geri çekilme, her denemede bekleme süresini katlayarak '
        'artırır ve üstüne rastgele bir sapma (jitter) ekler. Katlama '
        'yükü azaltır; jitter ise bütün istemcilerin aynı anda tekrar '
        'denemesini — sürü etkisini — engeller.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Her denemede katlanan bekleme ve rastgele sapma',
        isCorrect: true,
        code: r'''
Future<T> yenidenDene<T>(Future<T> Function() islem, {int enFazla = 5}) async {
  final rastgele = Random();
  for (var deneme = 0; ; deneme++) {
    try {
      return await islem();
    } catch (_) {
      if (deneme >= enFazla - 1) rethrow;
      final taban = 200 * (1 << deneme);
      final sapma = rastgele.nextInt(taban ~/ 2);
      await Future<void>.delayed(Duration(milliseconds: taban + sapma));
    }
  }
}
''',
        feedback:
            'Doğru. Bekleme 200, 400, 800... diye katlanıyor ve jitter '
            'sayesinde istemciler aynı milisaniyede uyanmıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Sabit aralıkla yeniden denemek',
        code: r'''
Future<T> yenidenDene<T>(Future<T> Function() islem) async {
  for (var deneme = 0; deneme < 5; deneme++) {
    try {
      return await islem();
    } catch (_) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  }
  throw Exception('Başarısız');
}
''',
        feedback:
            'Sabit aralık sürü etkisini çözmez: bütün istemciler tam '
            '500 ms sonra birlikte tekrar vurur. Anlattığın sorun aynen '
            'devam eder.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Beklemeden döngüde denemek',
        code: r'''
Future<T> yenidenDene<T>(Future<T> Function() islem) async {
  while (true) {
    try {
      return await islem();
    } catch (_) {
      continue;
    }
  }
}
''',
        feedback:
            'Bu sıkı döngü: beklemesiz, sınırsız. Hem karşı servisi hem '
            'kendi işlemcini doyurur ve hata kalıcıysa asla çıkmaz.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_null_object_indirim',
    patternId: 'null_object',
    patternName: 'Null Object',
    speakerId: 'zeynep',
    difficulty: ReviewDifficulty.medium,
    minWeek: 11,
    scenario:
        'İndirim kuralı olmayan siparişlerde her yerde null kontrolü '
        'yapıyoruz. Bir yerde unutulmuş, üretimde patladı.',
    question: 'Null Object desenine uyan hangisi?',
    explanation:
        'Null Object, "yokluk" durumunu temsil eden ama arayüzü eksiksiz '
        'uygulayan, zararsız davranan bir nesne koyar. Çağıran taraf '
        'null kontrolü yapmaz çünkü hiçbir zaman null görmez.',
    options: [
      CodeOption(
        id: 'a',
        summary: 'Yokluğu temsil eden, hiçbir şey yapmayan uygulama',
        isCorrect: true,
        code: r'''
abstract interface class Indirim {
  int uygula(int tutar);
}

class YuzdeIndirim implements Indirim {
  YuzdeIndirim(this.oran);
  final int oran;

  @override
  int uygula(int tutar) => tutar - (tutar * oran ~/ 100);
}

class IndirimYok implements Indirim {
  const IndirimYok();

  @override
  int uygula(int tutar) => tutar;
}
''',
        feedback:
            'Doğru. `indirim ??= const IndirimYok()` dedikten sonra çağıran '
            'taraf hep `indirim.uygula(tutar)` yazar; kontrol kalmaz.',
      ),
      CodeOption(
        id: 'b',
        summary: 'Her çağrı yerinde null kontrolü',
        code: r'''
int odenecek(int tutar, Indirim? indirim) {
  if (indirim == null) return tutar;
  return indirim.uygula(tutar);
}
''',
        feedback:
            'Kontrolü bir yerde yapıyor ama desen değil: aynı kontrol '
            'sepet, fatura ve rapor kodunda da tekrarlanacak. Biri '
            'unutulduğunda hata yine çıkar.',
      ),
      CodeOption(
        id: 'c',
        summary: 'Null gelirse istisna fırlatmak',
        code: r'''
int odenecek(int tutar, Indirim? indirim) {
  if (indirim == null) {
    throw ArgumentError('İndirim kuralı zorunlu');
  }
  return indirim.uygula(tutar);
}
''',
        feedback:
            'Bu, geçerli bir durumu (indirim yok) hataya çeviriyor. '
            'Çağıran taraf şimdi her yerde sahte bir indirim uydurmak '
            'zorunda kalır.',
      ),
    ],
  ),
];
